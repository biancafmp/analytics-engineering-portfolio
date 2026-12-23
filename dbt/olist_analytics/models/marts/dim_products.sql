{{ config(materialized='table') }}

WITH products AS (

    SELECT *
    FROM {{ ref('stg_products') }}

)

SELECT *
FROM products