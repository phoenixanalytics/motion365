SELECT
    pt_session_id,
    income_id,
    user_id,
    trainer_id,
    session_type,
    booking_timestamp,
    scheduled_start_timestamp,
    scheduled_end_timestamp,
    actual_start_timestamp,
    actual_end_timestamp,
    session_status,
    cancelled_timestamp,
    cancelled_by
FROM {{ source('motion365', 'pt_sessions') }}