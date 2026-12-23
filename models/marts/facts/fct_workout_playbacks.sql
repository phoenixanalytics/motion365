SELECT
    user_id,
    playback_id,
    session_id,
    video_id,
    video_name,
    COALESCE(MIN(CASE WHEN event_id = '300' THEN event_date END), MIN(event_date)) AS event_date,
    MIN(event_timestamp) AS first_playback_event,
    MAX(event_timestamp) AS last_playback_event,
    MAX(CASE WHEN event_id = '300' THEN 1 ELSE 0 END) AS workout_started,
    MAX(CASE WHEN event_id = '301' THEN 1 ELSE 0 END) AS workout_paused,
    MAX(CASE WHEN event_id = '302' THEN 1 ELSE 0 END) AS workout_resumed,
    MAX(CASE WHEN event_id = '304' THEN 1 ELSE 0 END) AS workout_abandoned,
    MAX(CASE WHEN event_id = '303' THEN 1 ELSE 0 END) AS workout_completed,
    MAX(playback_position_seconds) AS playback_position_seconds
FROM {{ ref('fct_events') }}
WHERE playback_id IS NOT NULL
AND event_id IN ('300', '301', '302', '303', '304')
GROUP BY
    user_id,
    playback_id,
    session_id,
    video_id,
    video_name