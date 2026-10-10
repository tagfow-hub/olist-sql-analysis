/*
Purpose: Presentation of order counts by delivery status.
*/

SELECT
	CASE
		WHEN o.order_delivered_customer_date IS NOT NULL THEN 'delivered'
		ELSE 'not delivered'
	END delivery_status,
	COUNT(*) total_orders
FROM orders o
GROUP BY
	CASE
		WHEN o.order_delivered_customer_date IS NOT NULL THEN 'delivered'
		ELSE 'not delivered'
	END;
