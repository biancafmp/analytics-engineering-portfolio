SELECT
    COUNT(*) AS quantidade_linhas

FROM {{ ref('mart_orders_kpis') }}

HAVING COUNT(*) <> 1