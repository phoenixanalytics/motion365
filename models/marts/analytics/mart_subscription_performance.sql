WITH eligible_users AS (
    SELECT user_id
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

subscription_products AS (
    SELECT
        product_id,
        product_name
    FROM {{ ref('dim_products') }}
    WHERE product_family = 'Video'
),

reporting_periods AS (
    SELECT
        period_grain,
        period_start,
        MAX(dt) AS period_end
    FROM {{ ref('int_reporting_dates') }}
    GROUP BY
        period_grain,
        period_start
),

reporting_grid AS (
    SELECT
        D.period_grain,
        D.period_start,
        D.period_end,
        P.product_id,
        P.product_name
    FROM reporting_periods D
    CROSS JOIN subscription_products P
),

subscription_activity AS (
    SELECT
        S.income_id,
        S.subscription_id,
        S.user_id,
        S.product_id,
        S.subscription_start_date,
        S.subscription_end_date,
        S.renewal_count,
        S.renewal_flag
    FROM {{ ref('fct_subscription_terms') }} S
    INNER JOIN eligible_users U
        ON S.user_id = U.user_id
),

active_subscription_metrics AS (
    SELECT
        D.period_grain,
        D.period_start,
        A.product_id,
        COUNT(DISTINCT A.user_id) AS active_subscribers,
        COUNT(DISTINCT A.subscription_id) AS active_subscriptions
    FROM reporting_periods D
    INNER JOIN subscription_activity A
        ON A.subscription_start_date <= D.period_end
        AND A.subscription_end_date > D.period_end
    GROUP BY
        D.period_grain,
        D.period_start,
        A.product_id
),

subscription_purchase_metrics AS (
    SELECT
        D.period_grain,
        D.period_start,
        A.product_id,
        SUM(CASE WHEN A.renewal_count = 0 THEN 1 ELSE 0 END) AS new_subscriptions,
        SUM(CASE WHEN A.renewal_flag = 1 THEN 1 ELSE 0 END) AS renewed_subscriptions
    FROM {{ ref('int_reporting_dates') }} D
    INNER JOIN subscription_activity A
        ON D.dt = A.subscription_start_date
    GROUP BY
        D.period_grain,
        D.period_start,
        A.product_id
),

subscription_lapses AS (
    SELECT 
        A.income_id,
        A.subscription_id,
        A.user_id,
        A.product_id,
        A.subscription_start_date,
        A.subscription_end_date,
        A.renewal_count,
        A.renewal_flag
    FROM subscription_activity A
    WHERE NOT EXISTS (
        SELECT 1
        FROM subscription_activity B
        WHERE A.subscription_id = B.subscription_id
        AND B.subscription_start_date <= A.subscription_end_date
        AND B.subscription_end_date > A.subscription_end_date
    )
),

churn_metrics AS (
    SELECT
        D.period_grain,
        D.period_start,
        A.product_id,
        COUNT(DISTINCT A.subscription_id) AS churned_subscriptions,
        COUNT(DISTINCT A.user_id) AS users_with_lapsed_subscription
    FROM {{ ref('int_reporting_dates') }} D
    INNER JOIN subscription_lapses A
        ON D.dt = A.subscription_end_date
    GROUP BY
        D.period_grain,
        D.period_start,
        A.product_id
)

SELECT
    G.period_grain,
    G.period_start,
    G.period_end,
    G.product_id,
    G.product_name,
    COALESCE(A.active_subscribers, 0) AS active_subscribers,
    COALESCE(A.active_subscriptions, 0) AS active_subscriptions,
    COALESCE(P.new_subscriptions, 0) AS new_subscriptions,
    COALESCE(P.renewed_subscriptions, 0) AS renewed_subscriptions,
    COALESCE(C.churned_subscriptions, 0) AS churned_subscriptions,
    COALESCE(C.users_with_lapsed_subscription, 0) AS users_with_lapsed_subscription
FROM reporting_grid G
LEFT JOIN active_subscription_metrics A
    ON G.period_grain = A.period_grain
    AND G.period_start = A.period_start
    AND G.product_id = A.product_id
LEFT JOIN subscription_purchase_metrics P
    ON G.period_grain = P.period_grain
    AND G.period_start = P.period_start
    AND G.product_id = P.product_id
LEFT JOIN churn_metrics C
    ON G.period_grain = C.period_grain
    AND G.period_start = C.period_start
    AND G.product_id = C.product_id