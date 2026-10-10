/*
Purpose: Monthly analysis of on-time, late, undelivered, and unclassified delivered orders.
*/

SELECT
	 YEAR(o.order_purchase_timestamp) as order_year
	,MONTH(o.order_purchase_timestamp) as order_month
	,COUNT(*) as total_orders
	,SUM(
	CASE
		WHEN o.order_delivered_customer_date IS NOT NULL
			AND o.order_delivered_customer_date <= o.order_estimated_delivery_date
		THEN 1 ELSE 0 END) as delivered_on_time
	,SUM(
	CASE
		WHEN o.order_delivered_customer_date IS NOT NULL
			AND o.order_delivered_customer_date > o.order_estimated_delivery_date
		THEN 1 ELSE 0 END) as delivered_late
	,SUM(
	CASE
		WHEN o.order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) as not_delivered
	,SUM(
	CASE
		WHEN o.order_delivered_customer_date IS NOT NULL
			AND o.order_estimated_delivery_date IS NULL
		THEN 1 ELSE 0 END) as delivered_missing_estimated_date
FROM orders o
GROUP BY
	 YEAR(o.order_purchase_timestamp)
	,MONTH(o.order_purchase_timestamp)
ORDER BY
	 YEAR(o.order_purchase_timestamp) ASC
	,MONTH(o.order_purchase_timestamp) ASC;
