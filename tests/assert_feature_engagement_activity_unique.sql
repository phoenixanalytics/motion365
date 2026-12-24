SELECT
    user_id,
    session_id,
    event_date
FROM {{ ref('fct_feature_engagement') }}
GROUP BY
    user_id,
    session_id,
    event_date
HAVING COUNT(*) > 1