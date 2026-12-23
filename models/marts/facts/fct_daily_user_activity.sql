SELECT
    event_date AS activity_date,
    user_id,
    1 AS user_is_active,
    COUNT(*) AS qualifying_session_count,
    MAX(registration_session_flag) AS registration_session_flag,
    MAX(CASE WHEN registration_session_flag = 0 THEN 1 ELSE 0 END) AS returning_activity_flag
FROM {{ ref('fct_sessions') }}
WHERE qualifying_session_flag = 1
GROUP BY
    event_date,
    user_id