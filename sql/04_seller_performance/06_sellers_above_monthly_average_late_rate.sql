/*
Purpose: Identification of sellers whose late delivery rate exceeds the monthly average.
*/

WITH SellerOrders AS
(
	SELECT
		 YEAR(o.order_purchase_timestamp) as purchase_year
		,MONTH(o.order_purchase_timestamp) as purchase_month
		,oi.seller_id as seller
		,o.order_id
		,SUM(oi.price) as order_revenue
		,CASE
			WHEN o.order_delivered_customer_date IS NOT NULL THEN 1
			ELSE 0
		END as delivered_order
		,CASE
			WHEN o.order_delivered_customer_date IS NOT NULL
				AND o.order_delivered_customer_date > o.order_estimated_delivery_date
			THEN 1
			ELSE 0
		END as late_delivered_order
	FROM orders o
	INNER JOIN order_items oi
		ON o.order_id = oi.order_id
	GROUP BY
		YEAR(o.order_purchase_timestamp)
		,MONTH(o.order_purchase_timestamp)
		,oi.seller_id
		,o.order_id
		,o.order_delivered_customer_date
		,o.order_estimated_delivery_date
),
OrdersMetric AS
(
	SELECT
		 so.purchase_year
		,so.purchase_month
		,so.seller
		,SUM(so.order_revenue) as total_revenue
		,SUM(so.delivered_order) as total_delivered_orders
		,SUM(so.late_delivered_order) as total_late_delivered_orders
	FROM SellerOrders so
	GROUP BY
		 so.purchase_year
		,so.purchase_month
		,so.seller
	HAVING SUM(so.delivered_order) >= 15
),
RateMetric AS
(
	SELECT
		 om.purchase_year
		,om.purchase_month
		,om.seller
		,om.total_revenue
		,om.total_delivered_orders
		,om.total_late_delivered_orders
		,om.total_late_delivered_orders * 100.0
			/ NULLIF(om.total_delivered_orders, 0) as late_delivery_rate
	FROM OrdersMetric om
),
MonthlyComparison AS
(
	SELECT
		 rm.purchase_year
		,rm.purchase_month
		,rm.seller
		,rm.total_revenue
		,rm.total_delivered_orders
		,rm.total_late_delivered_orders
		,rm.late_delivery_rate
		,AVG(rm.late_delivery_rate) OVER (
			PARTITION BY rm.purchase_year, rm.purchase_month
		) as monthly_avg_late_delivery_rate
		,ROW_NUMBER() OVER (
			PARTITION BY rm.purchase_year, rm.purchase_month
			ORDER BY rm.late_delivery_rate DESC, rm.seller
		) as monthly_late_delivery_rank
	FROM RateMetric rm
)
SELECT
	 mc.purchase_year
	,mc.purchase_month
	,mc.seller
	,ROUND(mc.total_revenue, 2) as total_revenue
	,mc.total_delivered_orders
	,mc.total_late_delivered_orders
	,ROUND(mc.late_delivery_rate, 2) as late_delivery_rate
	,ROUND(mc.monthly_avg_late_delivery_rate, 2) as monthly_avg_late_delivery_rate
	,mc.monthly_late_delivery_rank
FROM MonthlyComparison mc
WHERE mc.late_delivery_rate > mc.monthly_avg_late_delivery_rate
ORDER BY
	mc.purchase_year
	,mc.purchase_month
	,mc.monthly_late_delivery_rank;
