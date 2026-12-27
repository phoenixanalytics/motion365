WITH observation_window AS (
    SELECT
        MIN(dt) AS observation_start_date,
        CONVERT_TIMEZONE('Europe/London', 'UTC', DATEADD(DAY, 1, MAX(dt))::TIMESTAMP_NTZ) AS observation_end_utc
    FROM {{ ref('dim_date') }}
),

reporting_periods AS (
    SELECT DISTINCT
        period_grain,
        period_start
    FROM {{ ref('int_reporting_dates') }}
    WHERE period_grain IN ('month', 'quarter')
),

period_anchors AS (
    SELECT
        P.period_grain,
        P.period_start,
        DATEADD(DAY, -30, P.period_start) AS lookback_start,
        CONVERT_TIMEZONE('Europe/London', 'UTC', P.period_start::TIMESTAMP_NTZ) AS anchor_timestamp,
        O.observation_end_utc
    FROM reporting_periods P
    CROSS JOIN observation_window O
    WHERE DATEADD(DAY, -30, P.period_start) >= O.observation_start_date
),

eligible_users AS (
    SELECT user_id
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

cohort_users AS (
    SELECT DISTINCT
        P.period_grain,
        P.period_start,
        P.anchor_timestamp,
        P.observation_end_utc,
        A.user_id
    FROM period_anchors P
    INNER JOIN {{ ref('fct_daily_user_activity') }} A
        ON A.activity_date >= P.lookback_start
        AND A.activity_date < P.period_start
    INNER JOIN eligible_users U
        ON A.user_id = U.user_id
    WHERE A.returning_activity_flag = 1
),

user_retention AS (
    SELECT
        C.period_grain,
        C.period_start,
        C.user_id,

        MAX(CASE WHEN DATEADD(HOUR, 24, C.anchor_timestamp) <= C.observation_end_utc
                AND S.first_event < DATEADD(HOUR, 24, C.anchor_timestamp) THEN 1 ELSE 0 END) AS day_1_retained,

        MAX(CASE WHEN DATEADD(HOUR, 168, C.anchor_timestamp) <= C.observation_end_utc
            AND S.first_event >= DATEADD(HOUR, 24, C.anchor_timestamp) AND S.first_event < DATEADD(HOUR, 168, C.anchor_timestamp)
            THEN 1 ELSE 0 END) AS day_7_retained,

        MAX(CASE WHEN DATEADD(HOUR, 720, C.anchor_timestamp) <= C.observation_end_utc
            AND S.first_event >= DATEADD(HOUR, 552, C.anchor_timestamp) AND S.first_event < DATEADD(HOUR, 720, C.anchor_timestamp)
            THEN 1 ELSE 0
        END) AS day_30_retained

    FROM cohort_users C
    LEFT JOIN {{ ref('fct_sessions') }} S
        ON C.user_id = S.user_id
        AND S.registration_session_flag = 0
        AND S.qualifying_session_flag = 1
        AND S.first_event >= C.anchor_timestamp
        AND S.first_event < DATEADD(HOUR, 720, C.anchor_timestamp)
        AND S.first_event < C.observation_end_utc
    GROUP BY
        C.period_grain,
        C.period_start,
        C.user_id
),

retention_metrics AS (
    SELECT
        P.period_grain,
        P.period_start,
        COUNT(U.user_id) AS cohort_users,

        CASE WHEN DATEADD(HOUR, 24, P.anchor_timestamp) <= P.observation_end_utc THEN COUNT(U.user_id)
            ELSE 0 END AS day_1_eligible,

        CASE WHEN DATEADD(HOUR, 168, P.anchor_timestamp) <= P.observation_end_utc THEN COUNT(U.user_id)
            ELSE 0 END AS day_7_eligible,

        CASE WHEN DATEADD(HOUR, 720, P.anchor_timestamp) <= P.observation_end_utc THEN COUNT(U.user_id)
            ELSE 0 END AS day_30_eligible,

        COALESCE(SUM(U.day_1_retained), 0) AS day_1_retained,
        COALESCE(SUM(U.day_7_retained), 0) AS day_7_retained,
        COALESCE(SUM(U.day_30_retained), 0) AS day_30_retained

    FROM period_anchors P
    LEFT JOIN user_retention U
        ON P.period_grain = U.period_grain
        AND P.period_start = U.period_start
    GROUP BY
        P.period_grain,
        P.period_start,
        P.anchor_timestamp,
        P.observation_end_utc
)

SELECT
    period_grain,
    period_start,
    cohort_users,
    day_1_eligible,
    day_7_eligible,
    day_30_eligible,
    day_1_retained,
    day_7_retained,
    day_30_retained,
    ROUND(day_1_retained / NULLIF(day_1_eligible, 0) * 100, 2) AS app_retention_day_1,
    ROUND(day_7_retained / NULLIF(day_7_eligible, 0) * 100, 2) AS app_retention_day_7,
    ROUND(day_30_retained / NULLIF(day_30_eligible, 0) * 100, 2) AS app_retention_day_30
FROM retention_metrics