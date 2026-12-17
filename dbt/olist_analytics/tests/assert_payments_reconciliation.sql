WITH original_payments AS (

    SELECT
        SUM(payment_value) AS total_original
    FROM {{ ref('stg_payments') }}

),

aggregated_payments AS (

    SELECT
        SUM(total_payment_value) AS total_aggregated
    FROM {{ ref('int_payments_by_order') }}

)

SELECT
    o.total_original,
    a.total_aggregated,
    o.total_original - a.total_aggregated AS difference

FROM original_payments o
CROSS JOIN aggregated_payments a

WHERE o.total_original IS DISTINCT FROM a.total_aggregated