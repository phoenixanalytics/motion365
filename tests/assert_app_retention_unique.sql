SELECT
    period_grain,
    period_start
FROM {{ ref('mart_app_retention') }}
GROUP BY
    period_grain,
    period_start
HAVING COUNT(*) > 1