SELECT
    period_grain,
    period_start
FROM {{ ref('mart_product_engagement') }}
GROUP BY
    period_grain,
    period_start
HAVING COUNT(*) > 1