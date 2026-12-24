WITH eligible_users AS (
    SELECT
        user_id,
        registration_date
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

eligible_activity AS (
    SELECT 
        A.activity_date,
        A.user_id,
        A.user_is_active,
        A.qualifying_session_count,
        A.registration_session_flag,
        A.returning_activity_flag
    FROM {{ ref('fct_daily_user_activity') }} A
    INNER JOIN eligible_users U
        ON A.user_id = U.user_id
),

active_users AS (
    SELECT
        D.period_grain,
        D.period_start,
        COUNT(DISTINCT A.user_id) AS active_users,
        COALESCE(SUM(A.qualifying_session_count), 0) AS qualifying_sessions
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN eligible_activity A
        ON D.dt = A.activity_date
    GROUP BY
        D.period_grain,
        D.period_start
),

registrations AS (
    SELECT
        D.period_grain,
        D.period_start,
        COUNT(DISTINCT U.user_id) AS registrations
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN eligible_users U
        ON D.dt = U.registration_date
    GROUP BY
        D.period_grain,
        D.period_start
)

SELECT
    A.period_grain,
    A.period_start,
    A.active_users,
    A.qualifying_sessions,
    R.registrations
FROM active_users A
INNER JOIN registrations R
    ON A.period_grain = R.period_grain
    AND A.period_start = R.period_start