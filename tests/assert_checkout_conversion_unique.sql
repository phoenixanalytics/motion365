SELECT
    period_grain,
    period_start,
    payment_activation_screen_name,
    activation_source
FROM {{ ref('mart_checkout_conversion') }}
GROUP BY
    period_grain,
    period_start,
    payment_activation_screen_name,
    activation_source
HAVING COUNT(*) > 1