SELECT 
    D.period_grain,
    D.period_start,
    U.age_generation,
    U.registration_platform,
    U.fitness_level,
    U.fitness_goal,
    U.preferred_workout_type,
    COUNT(U.user_id) AS user_count
FROM {{ ref('dim_users') }} U
INNER JOIN {{ ref('int_reporting_dates') }} D
ON U.registration_date = D.dt
WHERE account_status != 'spam'
GROUP BY 
    D.period_grain,
    D.period_start,
    U.age_generation,
    U.registration_platform,
    U.fitness_level,
    U.fitness_goal,
    U.preferred_workout_type