WITH observation_window AS (
    SELECT
        CONVERT_TIMEZONE('Europe/London', 'UTC', DATEADD(DAY, 1, MAX(dt))::TIMESTAMP_NTZ) AS observation_end_utc
    FROM {{ ref('dim_date') }}
),

eligible_users AS (
    SELECT
        U.user_id,
        U.registration_date,
        U.registration_timestamp,
        DATEADD(HOUR, 24, U.registration_timestamp) AS day_1_end,
        DATEADD(HOUR, 168, U.registration_timestamp) AS day_7_end,
        DATEADD(HOUR, 552, U.registration_timestamp) AS day_30_start,
        DATEADD(HOUR, 720, U.registration_timestamp) AS day_30_end,
        O.observation_end_utc
    FROM {{ ref('dim_users') }} U
    CROSS JOIN observation_window O
    WHERE U.account_status != 'spam'
),

user_retention AS (
    SELECT
        U.user_id,
        U.registration_date,

        -- Fully observable retention windows
        CASE WHEN U.day_1_end <= U.observation_end_utc THEN 1 ELSE 0 END AS day_1_eligible,
        CASE WHEN U.day_7_end <= U.observation_end_utc THEN 1 ELSE 0 END AS day_7_eligible,
        CASE WHEN U.day_30_end <= U.observation_end_utc THEN 1 ELSE 0 END AS day_30_eligible,

        -- D1: first 24 hours
        MAX(CASE WHEN U.day_1_end <= U.observation_end_utc 
            AND S.first_event < U.day_1_end THEN 1 ELSE 0 END) AS day_1_retained,

        -- D7: days 2-7
        MAX(CASE WHEN U.day_7_end <= U.observation_end_utc 
            AND S.first_event >= U.day_1_end AND S.first_event < U.day_7_end THEN 1 ELSE 0 END) AS day_7_retained,

        -- D30: days 24-30
        MAX(CASE WHEN U.day_30_end <= U.observation_end_utc
                AND S.first_event >= U.day_30_start AND S.first_event < U.day_30_end THEN 1 ELSE 0 END) AS day_30_retained
    FROM eligible_users U
    LEFT JOIN {{ ref('fct_sessions') }} S
        ON U.user_id = S.user_id
        AND S.registration_session_flag = 0
        AND S.qualifying_session_flag = 1
        AND S.first_event > U.registration_timestamp
        AND S.first_event < U.day_30_end
        AND S.first_event < U.observation_end_utc
    GROUP BY
        U.user_id,
        U.registration_date,
        U.day_1_end,
        U.day_7_end,
        U.day_30_start,
        U.day_30_end,
        U.observation_end_utc
),

retention_metrics AS (
    SELECT
        D.period_grain,
        D.period_start,
        COUNT(U.user_id) AS registered_users,
        COALESCE(SUM(U.day_1_eligible), 0) AS day_1_eligible,
        COALESCE(SUM(U.day_7_eligible), 0) AS day_7_eligible,
        COALESCE(SUM(U.day_30_eligible), 0) AS day_30_eligible,
        COALESCE(SUM(U.day_1_retained), 0) AS day_1_retained,
        COALESCE(SUM(U.day_7_retained), 0) AS day_7_retained,
        COALESCE(SUM(U.day_30_retained), 0) AS day_30_retained
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN user_retention U
        ON D.dt = U.registration_date
    WHERE D.period_grain IN ('month', 'quarter')
    GROUP BY
        D.period_grain,
        D.period_start
)

SELECT
    period_grain,
    period_start,
    registered_users,
    day_1_eligible,
    day_7_eligible,
    day_30_eligible,
    day_1_retained,
    day_7_retained,
    day_30_retained,
    ROUND(day_1_retained / NULLIF(day_1_eligible, 0) * 100, 2) AS registration_retention_day_1,
    ROUND(day_7_retained / NULLIF(day_7_eligible, 0) * 100, 2) AS registration_retention_day_7,
    ROUND(day_30_retained / NULLIF(day_30_eligible, 0) * 100, 2) AS registration_retention_day_30
FROM retention_metrics