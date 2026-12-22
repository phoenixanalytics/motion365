SELECT 
    trainer_id,
    trainer_name,
    trainer_city,
    trainer_speciality,
    trainer_start_date,
    trainer_end_date
FROM {{ source('motion365', 'trainers') }}