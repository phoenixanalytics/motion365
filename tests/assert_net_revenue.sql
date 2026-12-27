SELECT *
FROM {{ ref('mart_revenue') }}
WHERE net_revenue != revenue_before_refunds - refund_amount