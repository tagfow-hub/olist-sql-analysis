/*
Purpose: Comparison of late orders and orders with missing approval dates using set operations.
*/

SELECT
    o.order_id
FROM orders o
WHERE
    o.order_delivered_customer_date > o.order_estimated_delivery_date

INTERSECT

SELECT
    o.order_id
FROM orders o
WHERE
    o.order_approved_at IS NULL;


SELECT
    o.order_id
FROM orders o
WHERE
    o.order_delivered_customer_date > o.order_estimated_delivery_date

EXCEPT

SELECT
    o.order_id
FROM orders o
WHERE
    o.order_approved_at IS NULL;
