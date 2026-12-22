WITH all_events AS (
    SELECT 
        event_record_id,
        user_id,
        event_id,
        event_timestamp,
        screen_id,
        session_id,
        activation_source,
        payment_activation_screen,
        checkout_id,
        product_id,
        payment_amount,
        video_id,
        playback_id,
        playback_position_seconds,
        trainer_id,
        notification_id,
        notification_type,
        device_type,
        operating_system,
        platform,
        app_version,
        session_duration_seconds,
        ROW_NUMBER() OVER (PARTITION BY event_record_id ORDER BY event_timestamp) AS row_num
FROM {{ source('motion365', 'events') }}
)

SELECT 
    event_record_id,
        user_id,
        event_id,
        event_timestamp,
        screen_id,
        session_id,
        activation_source,
        payment_activation_screen,
        checkout_id,
        product_id,
        payment_amount,
        video_id,
        playback_id,
        playback_position_seconds,
        trainer_id,
        notification_id,
        notification_type,
        device_type,
        operating_system,
        platform,
        app_version,
        session_duration_seconds
FROM all_events
WHERE row_num = 1
