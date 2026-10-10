/*
Purpose: Monthly presentation of total, delivered, and undelivered order counts.
*/

SELECT
	 YEAR(o.order_purchase_timestamp) purchase_year
	,MONTH(o.order_purchase_timestamp) purchase_month
	,COUNT(*) total_orders
	,SUM(CASE
		WHEN o.order_delivered_customer_date IS NOT NULL THEN 1
		ELSE 0
	END) delivered_orders
	,SUM(CASE
		WHEN o.order_delivered_customer_date IS NULL THEN 1
		ELSE 0
	END) undelivered_orders
FROM orders o
GROUP BY
	YEAR(o.order_purchase_timestamp)
	   ,MONTH(o.order_purchase_timestamp)
ORDER BY
	purchase_year
	   ,purchase_month;
