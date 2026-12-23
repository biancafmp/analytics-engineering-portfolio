{{ config(materialized='table') }}

WITH orders AS (

    SELECT
        order_id,
        order_status,
        DATE_TRUNC('month', purchased_at) AS order_month,
        total_payment_value

    FROM {{ ref('fct_orders') }}

    WHERE purchased_at IS NOT NULL

),

items_by_order AS (

    SELECT
        order_id,
        SUM(item_price) AS product_value,
        SUM(freight_value) AS freight_value,
        SUM(item_total_value) AS items_total_value

    FROM {{ ref('fct_order_items') }}

    GROUP BY order_id

),

orders_enriched AS (

    SELECT
        o.order_id,
        o.order_month,
        o.order_status,
        o.total_payment_value,

        i.product_value,
        i.freight_value,
        i.items_total_value

    FROM orders o

    LEFT JOIN items_by_order i
        ON o.order_id = i.order_id

)

SELECT
    order_month,
    order_status,

    COUNT(*) AS total_orders,

    COUNT(total_payment_value) AS orders_with_payment,

    SUM(total_payment_value) AS total_payments,

    SUM(product_value) AS total_products,

    SUM(freight_value) AS total_freight,

    SUM(items_total_value) AS total_items_with_freight

FROM orders_enriched

GROUP BY
    order_month,
    order_status