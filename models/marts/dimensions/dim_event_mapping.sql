SELECT 
    event_id,
    event_name,
    event_category
FROM {{ref ('stg_motion365_event_mapping') }}
