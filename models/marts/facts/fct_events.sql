SELECT 
    E.event_record_id,
    E.user_id,
    E.event_id,
    M.event_name,
    E.event_timestamp,
    CONVERT_TIMEZONE('UTC', 'Europe/London', E.event_timestamp)::DATE AS event_date,
    E.screen_id,
    S.screen_name,
    E.session_id,
    E.activation_source,
    E.payment_activation_screen AS payment_activation_screen_id,
    C.screen_name AS payment_activation_screen_name,
    E.checkout_id,
    E.product_id,
    P.product_name,
    E.payment_amount,
    E.video_id,
    V.video_name,
    E.playback_id,
    E.playback_position_seconds,
    E.trainer_id,
    E.notification_id,
    E.notification_type,
    E.device_type,
    E.operating_system,
    E.platform,
    E.app_version,
    E.session_duration_seconds
FROM {{ ref('stg_motion365_events') }} E
LEFT JOIN {{ ref('dim_event_mapping') }} M
ON E.event_id = M.event_id
LEFT JOIN {{ ref('dim_screen_mapping') }} S
ON E.screen_id = S.screen_id
LEFT JOIN {{ ref('dim_screen_mapping') }} C
ON E.payment_activation_screen = C.screen_id
LEFT JOIN {{ ref('dim_products') }} P
ON E.product_id = P.product_id
LEFT JOIN {{ ref('dim_videos') }} V
ON E.video_id = V.video_id






