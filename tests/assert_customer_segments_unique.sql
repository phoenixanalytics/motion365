SELECT
    period_grain,
    period_start,
    age_generation,
    registration_platform,
    fitness_level,
    fitness_goal,
    preferred_workout_type
FROM {{ ref('mart_customer_segments') }}
GROUP BY
    period_grain,
    period_start,
    age_generation,
    registration_platform,
    fitness_level,
    fitness_goal,
    preferred_workout_type
HAVING COUNT(*) > 1