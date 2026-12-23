SELECT
    order_id,
    purchased_at,
    delivered_to_customer_at,
    delivery_days

FROM {{ ref('mart_delivery_analysis') }}

WHERE delivery_days < 0