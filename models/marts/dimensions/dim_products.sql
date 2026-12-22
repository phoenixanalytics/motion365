SELECT 
    product_id,
    product_name,
    product_category,
    CASE WHEN UPPER(product_category) LIKE '%VIDEO%' THEN 'Video'
         WHEN UPPER(product_category) LIKE '%PT%' THEN 'Personal Training'
         END AS product_family,
    price,
    duration_months,
    is_auto_renew,
    session_entitlement,
    launch_date
FROM {{ ref('stg_motion365_products') }}