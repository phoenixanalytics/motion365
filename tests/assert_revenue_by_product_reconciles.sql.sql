WITH revenue_by_product AS (
    SELECT 
        period_grain,
        period_start,
        SUM(net_revenue) AS net_revenue_by_product
    FROM {{ ref('mart_revenue_by_product') }}
    GROUP BY 
        period_grain,
        period_start
),

net_revenue AS (
    SELECT 
        period_grain,
        period_start,
        net_revenue
    FROM {{ ref('mart_revenue') }}
)

SELECT 
    COALESCE(A.period_grain, B.period_grain) AS period_grain,
    COALESCE(A.period_start, B.period_start) AS period_start,
    COALESCE(A.net_revenue_by_product, 0) AS net_revenue_by_product,
    B.net_revenue
FROM revenue_by_product A
FULL OUTER JOIN net_revenue B
    ON A.period_grain = B.period_grain
    AND A.period_start = B.period_start
WHERE B.period_start IS NULL
    OR COALESCE(A.net_revenue_by_product, 0) != B.net_revenue