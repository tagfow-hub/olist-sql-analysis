/*
Purpose: Identification of late-delivered orders with a recorded approval date.
*/

SELECT
	 o.order_id
	,o.order_delivered_customer_date as delivered_date
	,o.order_approved_at as approved_date
FROM orders o
WHERE
	o.order_delivered_customer_date > o.order_estimated_delivery_date
AND
	o.order_approved_at IS NOT NULL;
