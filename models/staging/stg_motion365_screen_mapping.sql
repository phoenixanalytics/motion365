SELECT 
    screen_id,
    screen_name,
    screen_category
FROM {{ source('motion365', 'screen_mapping') }}