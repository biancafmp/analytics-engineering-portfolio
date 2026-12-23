SELECT
    order_month,
    order_status,
    COUNT(*) AS quantidade

FROM {{ ref('mart_orders_monthly') }}

GROUP BY
    order_month,
    order_status

HAVING COUNT(*) > 1