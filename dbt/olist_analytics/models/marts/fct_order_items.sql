{{ config(materialized='table') }}

WITH order_items AS (

    SELECT
        order_id,
        order_item_id,
        product_id,
        seller_id,
        shipping_limit_at,
        item_price,
        freight_value

    FROM {{ ref('stg_order_items') }}

)

SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_at,
    item_price,
    freight_value,

    item_price + freight_value AS item_total_value

FROM order_items