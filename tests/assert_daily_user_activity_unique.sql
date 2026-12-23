SELECT
    user_id,
    activity_date
FROM {{ ref('fct_daily_user_activity') }}
GROUP BY
    user_id,
    activity_date
HAVING COUNT(*) > 1