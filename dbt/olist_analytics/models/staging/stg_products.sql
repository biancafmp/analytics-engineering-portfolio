{{ config(materialized='view') }}

WITH source_data AS (

    SELECT *
    FROM {{ source('olist', 'olist_products_dataset') }}

),

renamed AS (

    SELECT
        product_id,
        product_category_name AS category_name,

        TRY_CAST(
            product_name_lenght AS INTEGER
        ) AS product_name_length,

        TRY_CAST(
            product_description_lenght AS INTEGER
        ) AS product_description_length,

        TRY_CAST(
            product_photos_qty AS INTEGER
        ) AS photos_quantity,

        TRY_CAST(
            product_weight_g AS DOUBLE
        ) AS weight_g,

        TRY_CAST(
            product_length_cm AS DOUBLE
        ) AS length_cm,

        TRY_CAST(
            product_height_cm AS DOUBLE
        ) AS height_cm,

        TRY_CAST(
            product_width_cm AS DOUBLE
        ) AS width_cm

    FROM source_data

)

SELECT *
FROM renamed