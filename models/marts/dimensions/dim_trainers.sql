SELECT 
    trainer_id,
    trainer_name,
    trainer_city,
    trainer_speciality,
    trainer_start_date,
    trainer_end_date
FROM {{ ref('stg_motion365_trainers') }}


