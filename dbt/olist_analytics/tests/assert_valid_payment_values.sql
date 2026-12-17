SELECT
    order_id,
    payment_sequential,
    payment_value

FROM {{ ref('stg_payments') }}

WHERE
    payment_value IS NULL
    OR payment_value < 0