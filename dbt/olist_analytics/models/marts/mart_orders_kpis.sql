{{ config(materialized='table') }}

WITH monthly AS (

    SELECT *
    FROM {{ ref('mart_orders_monthly') }}

)

SELECT
    SUM(total_orders) AS total_orders,

    SUM(total_orders) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,

    SUM(total_orders) FILTER (
        WHERE order_status = 'canceled'
    ) AS canceled_orders,

    ROUND(
        100.0 *
        SUM(total_orders) FILTER (
            WHERE order_status = 'delivered'
        ) / NULLIF(SUM(total_orders), 0),
        2
    ) AS delivery_rate,

    ROUND(
        100.0 *
        SUM(total_orders) FILTER (
            WHERE order_status = 'canceled'
        ) / NULLIF(SUM(total_orders), 0),
        2
    ) AS cancellation_rate,

    SUM(total_payments) AS recorded_payments,

    ROUND(
        SUM(total_payments)
        / NULLIF(SUM(orders_with_payment), 0),
        2
    ) AS average_payment_per_order

FROM monthly