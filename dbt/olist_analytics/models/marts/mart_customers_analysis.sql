{{ config(materialized='table') }}

WITH orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        purchased_at,
        total_payment_value

    FROM {{ ref('fct_orders') }}

),

customers AS (

    SELECT
        customer_id,
        customer_unique_id,
        customer_city,
        customer_state

    FROM {{ ref('dim_customers') }}

)

SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,

    c.customer_city,
    c.customer_state,

    DATE_TRUNC(
        'month',
        o.purchased_at
    ) AS order_month,

    o.order_status,
    o.total_payment_value

FROM orders o

LEFT JOIN customers c
    ON o.customer_id = c.customer_id