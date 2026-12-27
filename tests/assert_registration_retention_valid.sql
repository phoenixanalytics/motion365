SELECT *
FROM {{ ref('mart_registration_retention') }}
WHERE day_1_retained > day_1_eligible
    OR day_7_retained > day_7_eligible
    OR day_30_retained > day_30_eligible
    OR day_1_eligible > registered_users
    OR day_7_eligible > day_1_eligible
    OR day_30_eligible > day_7_eligible