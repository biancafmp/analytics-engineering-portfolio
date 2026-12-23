{{ config(materialized='table') }}

WITH orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        purchased_at,
        approved_at,
        delivered_to_carrier_at,
        delivered_to_customer_at,
        estimated_delivery_at

    FROM {{ ref('stg_orders') }}

),

payments AS (

    SELECT
        order_id,
        total_payment_value,
        payment_count,
        max_installments

    FROM {{ ref('int_payments_by_order') }}

),

final AS (

    SELECT
        o.order_id,
        o.customer_id,
        o.order_status,

        o.purchased_at,
        o.approved_at,
        o.delivered_to_carrier_at,
        o.delivered_to_customer_at,
        o.estimated_delivery_at,

        p.total_payment_value,
        p.payment_count,
        p.max_installments

    FROM orders o

    LEFT JOIN payments p
        ON o.order_id = p.order_id

)

SELECT *
FROM final