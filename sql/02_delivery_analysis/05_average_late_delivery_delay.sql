/*
Purpose: Analysis of the average delay in days for late deliveries.
*/

SELECT
	 COUNT(*) AS total_delayed_orders
	,ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date)), 2) AS avg_delay
FROM orders o
WHERE
		o.order_estimated_delivery_date < o.order_delivered_customer_date;
