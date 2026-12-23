SELECT
    order_id,
    order_item_id,
    COUNT(*) AS quantidade

FROM {{ ref('mart_products_analysis') }}

GROUP BY
    order_id,
    order_item_id

HAVING COUNT(*) > 1