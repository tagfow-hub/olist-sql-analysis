/*
Purpose: Monthly seller analysis of unique delivered orders and late delivery rate.
*/

WITH DeliveredOrders AS
(
SELECT
	 YEAR(o.order_purchase_timestamp) as purchase_year
	,MONTH(o.order_purchase_timestamp) as purchase_month
	,oi.seller_id
	,COUNT(DISTINCT
		CASE
			WHEN o.order_delivered_customer_date IS NOT NULL
			THEN o.order_id
		END ) as unique_delivered_orders
	,COUNT(DISTINCT
		CASE
			WHEN o.order_delivered_customer_date IS NOT NULL
			AND o.order_delivered_customer_date > o.order_estimated_delivery_date
			THEN o.order_id
		END ) as unique_late_delivered_orders
FROM orders o
INNER JOIN order_items oi
	ON o.order_id = oi.order_id
GROUP BY
	 YEAR(o.order_purchase_timestamp)
	,MONTH(o.order_purchase_timestamp)
	,oi.seller_id
)
SELECT
	dor.purchase_year
	,dor.purchase_month
	,dor.seller_id
	,dor.unique_delivered_orders
	,dor.unique_late_delivered_orders
	,ROUND((dor.unique_late_delivered_orders / NULLIF(dor.unique_delivered_orders, 0)) * 100.0, 2) as late_delivery_rate
FROM DeliveredOrders dor
WHERE dor.unique_delivered_orders >= 10
ORDER BY
	dor.purchase_year
	,dor.purchase_month
	,late_delivery_rate DESC;
