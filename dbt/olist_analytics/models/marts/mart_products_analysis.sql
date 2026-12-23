{{ config(materialized='table') }}

WITH order_items AS (

    SELECT
        order_id,
        order_item_id,
        product_id,
        seller_id,
        item_price,
        freight_value,
        item_total_value

    FROM {{ ref('fct_order_items') }}

),

products AS (

    SELECT
        product_id,
        category_name

    FROM {{ ref('dim_products') }}

),

orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        purchased_at

    FROM {{ ref('fct_orders') }}

),

customers AS (

    SELECT
        customer_id,
        customer_state,
        customer_city

    FROM {{ ref('dim_customers') }}

)

SELECT
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,

    COALESCE(
        p.category_name,
        'sem_categoria'
    ) AS category_name,

    o.order_status,

    DATE_TRUNC(
        'month',
        o.purchased_at
    ) AS order_month,

    c.customer_state,
    c.customer_city,

    i.item_price,
    i.freight_value,
    i.item_total_value

FROM order_items i

LEFT JOIN products p
    ON i.product_id = p.product_id

LEFT JOIN orders o
    ON i.order_id = o.order_id

LEFT JOIN customers c
    ON o.customer_id = c.customer_id