SELECT
    period_grain,
    period_start
FROM {{ ref('mart_acquisition_activity') }}
GROUP BY
    period_grain,
    period_start
HAVING COUNT(*) > 1