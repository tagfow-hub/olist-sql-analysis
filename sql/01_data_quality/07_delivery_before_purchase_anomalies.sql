/*
Purpose: Identification of orders whose delivery date precedes the purchase timestamp.
*/

SELECT
	o.order_id,
	o.order_purchase_timestamp,
	o.order_delivered_customer_date
FROM orders o
WHERE o.order_purchase_timestamp > o.order_delivered_customer_date
	AND o.order_delivered_customer_date IS NOT NULL;
