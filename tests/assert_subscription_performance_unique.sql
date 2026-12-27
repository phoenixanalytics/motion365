SELECT
    period_grain,
    period_start,
    product_id
FROM {{ ref('mart_subscription_performance') }}
GROUP BY
    period_grain,
    period_start,
    product_id
HAVING COUNT(*) > 1