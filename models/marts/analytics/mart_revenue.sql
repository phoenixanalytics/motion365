WITH eligible_users AS (
    SELECT
        user_id
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

income_activity AS (
    SELECT
        I.user_id,
        I.income_created_date,
        I.income_net_gbp_amount,
        I.successful_payment_flag,
        I.refund_flag
    FROM {{ ref('fct_income') }} I
    INNER JOIN eligible_users U
        ON I.user_id = U.user_id
    WHERE I.successful_transaction_flag = 1
),

revenue_metrics AS (
    SELECT
        D.period_grain,
        D.period_start,
        COUNT(DISTINCT CASE WHEN I.successful_payment_flag = 1 THEN I.user_id END) AS paying_users,
        COALESCE(SUM(CASE WHEN I.successful_payment_flag = 1 THEN I.income_net_gbp_amount ELSE 0 END), 0) AS revenue_before_refunds,
        COALESCE(SUM(CASE WHEN I.refund_flag = 1 THEN -I.income_net_gbp_amount ELSE 0 END), 0) AS refund_amount,
        COALESCE(SUM(I.income_net_gbp_amount), 0) AS net_revenue
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN income_activity I
        ON D.dt = I.income_created_date
    GROUP BY
        D.period_grain,
        D.period_start
)

SELECT
    R.period_grain,
    R.period_start,
    A.active_users,
    R.paying_users,
    R.revenue_before_refunds,
    R.refund_amount,
    R.net_revenue,
    ROUND(R.net_revenue / NULLIF(A.active_users, 0), 2) AS arpu,
    ROUND(R.net_revenue / NULLIF(R.paying_users, 0), 2) AS arppu
FROM revenue_metrics R
INNER JOIN {{ ref('mart_acquisition_activity') }} A
    ON R.period_grain = A.period_grain
    AND R.period_start = A.period_start