WITH eligible_users AS (
    SELECT
        user_id
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

income_activity AS (
    SELECT
        I.user_id,
        I.income_id,
        I.income_created_date,
        I.product_id,
        I.product_name,
        I.income_service,
        I.income_net_gbp_amount,
        I.successful_payment_flag
    FROM {{ ref('fct_income') }} I
    INNER JOIN eligible_users U
        ON I.user_id = U.user_id
    WHERE I.successful_transaction_flag = 1
),

revenue_metrics AS (
    SELECT
        D.period_grain,
        D.period_start,
        I.product_id,
        I.product_name,
        I.income_service,
        COUNT(DISTINCT CASE WHEN I.successful_payment_flag = 1 THEN I.user_id END) AS paying_users,
        SUM(I.income_net_gbp_amount) AS net_revenue
    FROM {{ ref('int_reporting_dates') }} D
    INNER JOIN income_activity I
        ON D.dt = I.income_created_date
    GROUP BY
        D.period_grain,
        D.period_start,
        I.product_id,
        I.product_name,
        I.income_service
)

SELECT
    period_grain,
    period_start,
    product_id,
    product_name,
    income_service,
    paying_users,
    net_revenue,
    ROUND(net_revenue / NULLIF(paying_users, 0), 2) AS arppu
FROM revenue_metrics