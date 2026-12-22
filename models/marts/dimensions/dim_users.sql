SELECT 
    user_id,
    first_name,
    last_name,
    user_address,
    city,
    postcode,
    country,
    dob,
    DATEDIFF('YEAR', dob, DATE '2026-12-31') AS age_at_snapshot,
    CASE WHEN dob BETWEEN '1928-01-01' AND '1945-12-31' THEN 'Silent Generation'
         WHEN dob BETWEEN '1946-01-01' AND '1964-12-31' THEN 'Baby Boomers'
         WHEN dob BETWEEN '1965-01-01' AND '1980-12-31' THEN 'Gen X'
         WHEN dob BETWEEN '1981-01-01' AND '1996-12-31' THEN 'Millennials'
         WHEN dob BETWEEN '1997-01-01' AND '2012-12-31' THEN 'Gen Z'
         WHEN dob BETWEEN '2013-01-01' AND '2024-12-31' THEN 'Gen Alpha'
         WHEN dob BETWEEN '2025-01-01' AND '2039-12-31' THEN 'Generation Beta'
         END AS age_generation,
    gender,
    email,
    registration_timestamp,
    CONVERT_TIMEZONE('UTC', 'Europe/London', registration_timestamp)::DATE AS registration_date,
    account_status,
    status_updated_timestamp,
    acquisition_channel,
    registration_platform,
    fitness_level,
    fitness_goal,
    preferred_workout_type,
    preferred_workout_duration,
    weekly_workout_target,
    push_notifications_enabled,
    marketing_consent,
    onboarding_completed
FROM {{ ref('stg_motion365_users') }}


