SELECT
    user_id,
    checkout_id,
    session_id,
    payment_activation_screen_id,
    payment_activation_screen_name,
    activation_source,
    product_id,
    product_name,
    COALESCE(MIN(CASE WHEN event_id = '400' THEN event_date END), MIN(event_date)) AS event_date,
    MIN(event_timestamp) AS first_payment_event,
    MAX(event_timestamp) AS last_payment_event,
    MAX(CASE WHEN event_id = '400' THEN 1 ELSE 0 END) AS payment_started,
    MAX(CASE WHEN event_id = '404' THEN 1 ELSE 0 END) AS payment_abandoned,
    MAX(CASE WHEN event_id = '402' THEN 1 ELSE 0 END) AS payment_failed,
    MAX(CASE WHEN event_id = '401' THEN 1 ELSE 0 END) AS payment_successful
FROM {{ ref('fct_events') }}
WHERE checkout_id IS NOT NULL
AND event_id IN ('400', '401', '402', '404')
GROUP BY
    user_id,
    checkout_id,
    session_id,
    payment_activation_screen_id,
    payment_activation_screen_name,
    activation_source,
    product_id,
    product_name

    