{{ config(materialized='view') }}

WITH source_data AS (

    SELECT *
    FROM {{ source('olist', 'olist_customers_dataset') }}

),

renamed AS (

    SELECT
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix AS zip_code_prefix,
        LOWER(TRIM(customer_city)) AS customer_city,
        UPPER(TRIM(customer_state)) AS customer_state

    FROM source_data

)

SELECT *
FROM renamed