SELECT 
    product_id,
    product_name,
    product_category,
    price,
    duration_months,
    auto_renew AS is_auto_renew,
    session_entitlement,
    launch_date
FROM {{ source('motion365', 'products') }}