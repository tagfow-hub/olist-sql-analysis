/*
Purpose: Monthly analysis of revenue, unique orders, unique customers, and average revenue.
*/

WITH TotalTable AS
(
	SELECT
		 YEAR(o.order_purchase_timestamp) as order_year
		,MONTH(o.order_purchase_timestamp) as order_month
		,SUM(oi.price) as total_revenue
		,COUNT(distinct o.order_id) as total_unique_orders
		,COUNT(distinct c.customer_unique_id) as total_unique_customers
	FROM orders o
		LEFT JOIN order_items oi
			ON o.order_id = oi.order_id
		LEFT JOIN customers c
			ON c.customer_id = o.customer_id
	GROUP BY
		 YEAR(o.order_purchase_timestamp)
		,MONTH(o.order_purchase_timestamp)
)
SELECT
	 tt.order_year
	,tt.order_month
	,tt.total_revenue
	,tt.total_unique_customers
	,tt.total_unique_orders
	,ROUND((tt.total_revenue / NULLIF(tt.total_unique_orders, 0)), 2) as average_revenue_per_order
	,ROUND((tt.total_revenue / NULLIF(tt.total_unique_customers, 0)), 2) as average_revenue_per_customer
FROM TotalTable tt
ORDER BY
	 order_year asc
	,tt.order_month asc;
