{{ config(materialized='view') }}

WITH payments AS (

    SELECT
        order_id,
        payment_sequential,
        payment_type,
        payment_installments,
        payment_value

    FROM {{ ref('stg_payments') }}

),

aggregated AS (

    SELECT
        order_id,

        SUM(payment_value) AS total_payment_value,

        COUNT(*) AS payment_count,

        MAX(payment_installments) AS max_installments

    FROM payments

    GROUP BY order_id

)

SELECT *
FROM aggregated