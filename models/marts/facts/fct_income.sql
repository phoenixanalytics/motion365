SELECT
    I.income_id,
    I.user_id,
    I.product_id,
    P.product_name,
    I.income_created_timestamp,
    CONVERT_TIMEZONE('UTC', 'Europe/London', I.income_created_timestamp)::DATE AS income_created_date,
    I.income_service_start_date,
    I.income_service_end_date,
    I.income_net_gbp_amount,
    I.income_service,
    I.income_service_duration,
    I.subscription_id,
    I.is_auto_renew,
    I.auto_renew_cancelled_timestamp,
    I.income_status,
    CASE WHEN I.income_status = 'successful' THEN 1 ELSE 0 END AS successful_transaction_flag,
    CASE WHEN I.income_status = 'successful' 
        AND I.income_transaction_type IN ('purchase', 'renewal') THEN 1 ELSE 0 END AS successful_payment_flag,
    I.income_transaction_type,
    CASE WHEN I.income_transaction_type = 'refund' THEN 1 ELSE 0 END AS refund_flag,
    CASE WHEN I.income_transaction_type = 'renewal' THEN 1 ELSE 0 END AS renewal_flag,
    CASE WHEN I.subscription_id IS NOT NULL
        AND I.income_status = 'successful'
        AND I.income_transaction_type IN ('purchase', 'renewal')
    THEN SUM(
        CASE WHEN I.income_transaction_type = 'renewal'
            AND I.income_status = 'successful'
            THEN 1
            ELSE 0
        END
    ) OVER (
        PARTITION BY I.subscription_id
        ORDER BY I.income_created_timestamp, I.income_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )
END AS renewal_count,
    I.original_income_id 
FROM {{ref ('stg_motion365_income') }} I
LEFT JOIN {{ ref('dim_products') }} P
ON I.product_id = P.product_id






