SELECT
    income_id,
    user_id,
    product_id,
    income_created_timestamp,
    income_service_start_date,
    income_service_end_date,
    income_net_gbp_amount,
    income_service,
    income_service_duration,
    subscription_id,
    is_auto_renew,
    auto_renew_cancelled_timestamp,
    income_status,
    income_transaction_type,
    original_income_id 
FROM {{ source('motion365', 'income') }}