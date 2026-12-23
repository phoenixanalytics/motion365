WITH RECURSIVE dates (dt) AS (
    SELECT DATE '2025-01-01'

    UNION ALL

    SELECT DATEADD(DAY, 1, dt)
    FROM dates
    WHERE dt < DATE '2026-12-31'
)

SELECT dt
FROM dates