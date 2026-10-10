/*
Purpose: Monthly analysis of the late delivery rate among delivered orders.
*/

SELECT
	t.purchase_year,
	t.purchase_month,
	t.total_orders,
	t.total_delivered_orders,
	t.total_late_delivered_orders,
	ROUND(((t.total_late_delivered_orders / NULLIF(t.total_delivered_orders, 0)) * 100.0), 2) as late_delivered_orders_rate
FROM
	(
	SELECT
		YEAR(o.order_purchase_timestamp) as purchase_year,
		MONTH(o.order_purchase_timestamp) as purchase_month,
		COUNT(DISTINCT o.order_id) as total_orders,
		SUM(CASE WHEN o.order_delivered_customer_date IS NOT NULL THEN 1 ELSE 0 END) as total_delivered_orders,
		SUM(CASE
			WHEN o.order_delivered_customer_date IS NOT NULL
				AND o.order_delivered_customer_date > o.order_estimated_delivery_date
			THEN 1
			ELSE 0
		END) as total_late_delivered_orders
	FROM orders o
	GROUP BY
		YEAR(o.order_purchase_timestamp),
		MONTH(o.order_purchase_timestamp)
	) t
ORDER BY
		t.purchase_year ASC,
		t.purchase_month ASC;
