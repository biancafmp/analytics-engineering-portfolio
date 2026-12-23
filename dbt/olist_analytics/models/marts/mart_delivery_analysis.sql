{{ config(materialized='table') }}

WITH orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        purchased_at,
        delivered_to_carrier_at,
        delivered_to_customer_at,
        estimated_delivery_at

    FROM {{ ref('fct_orders') }}

),

customers AS (

    SELECT
        customer_id,
        customer_city,
        customer_state

    FROM {{ ref('dim_customers') }}

),

deliveries AS (

    SELECT
        o.order_id,
        o.customer_id,
        c.customer_city,
        c.customer_state AS destination_state,

        o.order_status,
        o.purchased_at,
        o.delivered_to_carrier_at,
        o.delivered_to_customer_at,
        o.estimated_delivery_at,

        DATE_TRUNC(
            'month',
            o.purchased_at
        ) AS order_month,

        CASE
            WHEN o.order_status = 'delivered'
                AND o.delivered_to_customer_at IS NOT NULL
                AND o.purchased_at IS NOT NULL
            THEN DATE_DIFF(
                'day',
                o.purchased_at,
                o.delivered_to_customer_at
            )
        END AS delivery_days,

        CASE
            WHEN o.order_status = 'delivered'
                AND o.delivered_to_customer_at IS NOT NULL
                AND o.estimated_delivery_at IS NOT NULL
            THEN
                CAST(o.delivered_to_customer_at AS DATE)
                > CAST(o.estimated_delivery_at AS DATE)
        END AS is_late_delivery

    FROM orders o

    LEFT JOIN customers c
        ON o.customer_id = c.customer_id

)

SELECT *
FROM deliveries