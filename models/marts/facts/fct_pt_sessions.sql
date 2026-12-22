SELECT
    P.pt_session_id,
    P.income_id,
    P.user_id,
    P.trainer_id,
    T.trainer_name,
    T.trainer_speciality,
    U.preferred_workout_type AS snapshot_preferred_workout_type,
    P.session_type,
    P.booking_timestamp,
    P.scheduled_start_timestamp,
    P.scheduled_end_timestamp,
    CONVERT_TIMEZONE('UTC', 'Europe/London', P.scheduled_start_timestamp)::DATE AS scheduled_start_date,
    P.actual_start_timestamp,
    P.actual_end_timestamp,
    CONVERT_TIMEZONE('UTC', 'Europe/London', P.actual_start_timestamp)::DATE AS actual_start_date,
    CONVERT_TIMEZONE('UTC', 'Europe/London', P.actual_end_timestamp)::DATE AS actual_end_date,
    P.session_status,
    CASE WHEN P.session_status = 'completed' THEN 1 ELSE 0 END AS completed_session_flag,
    P.cancelled_timestamp,
    CASE WHEN P.cancelled_timestamp IS NOT NULL THEN DATEDIFF(SECOND, P.cancelled_timestamp, P.scheduled_start_timestamp) / 3600.0
            END AS cancellation_notice_hours,
    P.cancelled_by,
    CASE WHEN P.session_status = 'no_show' THEN 1
        WHEN P.session_status = 'cancelled' AND P.cancelled_by = 'user' 
            AND P.cancelled_timestamp > DATEADD(HOUR, -24, P.scheduled_start_timestamp)
            AND P.cancelled_timestamp <= P.scheduled_start_timestamp
            THEN 1 ELSE 0 END AS forfeited_session_flag
FROM {{ ref('stg_motion365_pt_sessions') }} P
LEFT JOIN {{ ref('dim_trainers') }} T
ON P.trainer_id = T.trainer_id
LEFT JOIN {{ ref('dim_users') }} U
ON P.user_id = U.user_id





