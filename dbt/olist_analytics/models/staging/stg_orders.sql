{{ config(materialized='view') }}

WITH source_data AS (

    SELECT *
    FROM {{ source('olist', 'olist_orders_dataset') }}

),

renamed AS (

    SELECT
        order_id,
        customer_id,

        order_status,

        TRY_CAST(
            order_purchase_timestamp AS TIMESTAMP
        ) AS purchased_at,

        TRY_CAST(
            order_approved_at AS TIMESTAMP
        ) AS approved_at,

        TRY_CAST(
            order_delivered_carrier_date AS TIMESTAMP
        ) AS delivered_to_carrier_at,

        TRY_CAST(
            order_delivered_customer_date AS TIMESTAMP
        ) AS delivered_to_customer_at,

        TRY_CAST(
            order_estimated_delivery_date AS TIMESTAMP
        ) AS estimated_delivery_at

    FROM source_data

)

SELECT *
FROM renamed