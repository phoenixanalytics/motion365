SELECT
    income_id,
    user_id,
    subscription_id,
    product_id,
    product_name,
    income_service,
    income_service_duration,
    income_service_start_date AS subscription_start_date,
    income_service_end_date AS subscription_end_date,
    income_created_timestamp AS payment_timestamp,
    renewal_count,
    renewal_flag,
    is_auto_renew,
    auto_renew_cancelled_timestamp,
    income_net_gbp_amount AS subscription_payment_amount
FROM {{ ref('fct_income') }}
WHERE subscription_id IS NOT NULL
AND successful_payment_flag = 1