WITH eligible_users AS (
    SELECT
        user_id
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

payment_activity AS (
    SELECT 
        C.event_date,
        C.user_id,
        C.payment_activation_screen_name,
        C.activation_source,
        C.payment_started,
        C.payment_abandoned,
        C.payment_failed,
        C.payment_successful
    FROM {{ ref('fct_checkouts') }} C
    INNER JOIN eligible_users U
        ON C.user_id = U.user_id
    WHERE C.payment_started = 1
),

payment_metrics AS (
    SELECT 
        D.period_grain,
        D.period_start,
        A.payment_activation_screen_name,
        A.activation_source,
        COALESCE(SUM(A.payment_started), 0) AS payments_started,
        COALESCE(SUM(A.payment_abandoned), 0) AS payments_abandoned,
        COALESCE(SUM(A.payment_failed), 0) AS payments_failed,
        COALESCE(SUM(A.payment_successful), 0) AS payments_successful
    FROM {{ ref('int_reporting_dates') }} D
    INNER JOIN payment_activity A
        ON D.dt = A.event_date
    GROUP BY
        D.period_grain,
        D.period_start,
        A.payment_activation_screen_name,
        A.activation_source
)

SELECT 
    period_grain,
    period_start,
    payment_activation_screen_name,
    activation_source,
    payments_started,
    payments_abandoned,
    payments_failed,
    payments_successful,
    ROUND(payments_successful / NULLIF(payments_started, 0) * 100, 2) AS conversion_rate,
    ROUND(payments_abandoned / NULLIF(payments_started, 0) * 100, 2) AS payment_abandonment_rate,
    ROUND(payments_failed / NULLIF(payments_started, 0) * 100, 2) AS payment_failure_rate
FROM payment_metrics
