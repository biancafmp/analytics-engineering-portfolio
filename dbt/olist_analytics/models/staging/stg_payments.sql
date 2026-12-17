{{ config(materialized='view') }}

WITH source_data AS (

    SELECT *
    FROM {{ source('olist', 'olist_order_payments_dataset') }}

),

renamed AS (

    SELECT
        order_id,

        TRY_CAST(
            payment_sequential AS INTEGER
        ) AS payment_sequential,

        LOWER(TRIM(payment_type)) AS payment_type,

        TRY_CAST(
            payment_installments AS INTEGER
        ) AS payment_installments,

        TRY_CAST(
            payment_value AS DECIMAL(18,2)
        ) AS payment_value

    FROM source_data

)

SELECT *
FROM renamed