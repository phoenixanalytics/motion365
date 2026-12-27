WITH unique_sessions AS 
(SELECT user_id,
        session_id,
        MIN(event_date) AS event_date,
        MIN(event_timestamp) AS first_event,
        MAX(event_timestamp) AS last_event,
        MAX(session_duration_seconds) AS session_duration_seconds,
        --user registered
        MAX(CASE WHEN event_id = '701' THEN 1 ELSE 0 END) AS registration_session_flag
FROM {{ ref('fct_events') }}
WHERE session_id IS NOT NULL
GROUP BY user_id,
         session_id),

session_duration_calc AS
(SELECT user_id,
        session_id,
        event_date,
        first_event,
        last_event,
        TIMESTAMPDIFF(SECOND, first_event, last_event) AS calculated_duration_seconds,
        session_duration_seconds,
        registration_session_flag
FROM unique_sessions),

session_length AS
(SELECT user_id,
        session_id,
        event_date,
        first_event,
        last_event,
        COALESCE(session_duration_seconds, calculated_duration_seconds) AS session_duration_seconds,
        CASE WHEN session_duration_seconds IS NOT NULL THEN 'reported' ELSE 'estimated' END AS duration_source,
        registration_session_flag
FROM session_duration_calc)

SELECT 
        user_id,
        session_id,
        event_date,
        first_event,
        last_event,
        session_duration_seconds,
        duration_source,
        registration_session_flag,
        CASE WHEN session_duration_seconds >= 15 THEN 1 ELSE 0 END AS qualifying_session_flag
FROM session_length


