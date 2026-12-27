WITH segmented_registrations AS (
    SELECT
        period_grain,
        period_start,
        SUM(user_count) AS total_registrations
    FROM {{ ref('mart_customer_segments') }}
    GROUP BY
        period_grain,
        period_start
)

SELECT
    COALESCE(A.period_grain, S.period_grain) AS period_grain,
    COALESCE(A.period_start, S.period_start) AS period_start,
    A.registrations,
    COALESCE(S.total_registrations, 0) AS segmented_registrations
FROM {{ ref('mart_acquisition_activity') }} A
FULL OUTER JOIN segmented_registrations S
    ON A.period_grain = S.period_grain
    AND A.period_start = S.period_start
WHERE A.period_start IS NULL
    OR A.registrations != COALESCE(S.total_registrations, 0)