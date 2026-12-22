SELECT
    video_id,
    video_name,
    exercise_category,
    exercise_length_minutes,
    LOWER(difficulty_level) AS difficulty_level,
    LOWER(exercise_type) AS exercise_type,
    equipment_required,
    library_added_date,
    library_removed_date
FROM {{ source('motion365', 'videos') }}