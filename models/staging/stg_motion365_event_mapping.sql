SELECT 
    event_id,
    event_name,
    event_category
FROM {{ source('motion365', 'event_mapping') }}