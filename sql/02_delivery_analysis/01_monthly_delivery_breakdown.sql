/*
Purpose: Monthly breakdown of delivered and undelivered orders.
*/

SELECT
	 YEAR(o.order_purchase_timestamp) order_year
	,MONTH(o.order_purchase_timestamp) order_month
	,COUNT(*) total_orders
	,SUM(
	CASE
		WHEN o.order_delivered_customer_date IS NOT NULL THEN 1
		ELSE 0
	END) orders_delivered
	,SUM(
	CASE
		WHEN o.order_delivered_customer_date IS NULL THEN 1
		ELSE 0
	END) orders_undelivered
FROM orders o
GROUP BY
	YEAR(o.order_purchase_timestamp),
	MONTH(o.order_purchase_timestamp)
ORDER BY
	YEAR(o.order_purchase_timestamp) ASC,
	MONTH(o.order_purchase_timestamp) ASC;
