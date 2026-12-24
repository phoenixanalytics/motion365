SELECT
    dt,
    'day' AS period_grain,
    dt AS period_start
FROM {{ ref('dim_date') }}

UNION ALL

SELECT
    dt,
    'month' AS period_grain,
    DATE_TRUNC('MONTH', dt)::DATE AS period_start
FROM {{ ref('dim_date') }}

UNION ALL

SELECT
    dt,
    'quarter' AS period_grain,
    DATE_TRUNC('QUARTER', dt)::DATE AS period_start
FROM {{ ref('dim_date') }}