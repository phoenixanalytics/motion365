SELECT
    user_id,
    session_id,
    event_date,
    SUM(CASE WHEN event_id = '600' THEN 1 ELSE 0 END) AS video_favourited_count,
    SUM(CASE WHEN event_id = '601' THEN 1 ELSE 0 END) AS video_unfavourited_count,
    SUM(CASE WHEN event_id = '602' THEN 1 ELSE 0 END) AS collection_created_count,
    SUM(CASE WHEN event_id = '603' THEN 1 ELSE 0 END) AS video_added_to_collection_count,
    SUM(CASE WHEN event_id = '604' THEN 1 ELSE 0 END) AS goal_created_count,
    SUM(CASE WHEN event_id = '605' THEN 1 ELSE 0 END) AS progress_dashboard_viewed_count,
    SUM(CASE WHEN event_id = '606' THEN 1 ELSE 0 END) AS recommendation_clicked_count
FROM {{ ref('fct_events') }}
WHERE event_id IN ('600', '601', '602', '603', '604', '605', '606')
GROUP BY
    user_id,
    session_id,
    event_date