/*
Purpose: Summary of missing values across the critical order date fields.
*/

SELECT
    SUM(CASE
            WHEN o.order_purchase_timestamp IS NULL THEN 1
            ELSE 0
        END) AS missing_purchase_timestamp,
    SUM(CASE
            WHEN o.order_approved_at IS NULL THEN 1
            ELSE 0
        END) AS missing_approved_at,
    SUM(CASE
            WHEN o.order_delivered_carrier_date IS NULL THEN 1
            ELSE 0
        END) AS missing_delivered_carrier_date,
    SUM(CASE
            WHEN o.order_delivered_customer_date IS NULL THEN 1
            ELSE 0
        END) AS missing_delivered_customer_date,
    SUM(CASE
            WHEN o.order_estimated_delivery_date IS NULL THEN 1
            ELSE 0
        END) AS missing_estimated_delivery_date
FROM orders o;
