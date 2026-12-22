SELECT 
    screen_id,
    screen_name,
    screen_category
FROM {{ref ('stg_motion365_screen_mapping') }}