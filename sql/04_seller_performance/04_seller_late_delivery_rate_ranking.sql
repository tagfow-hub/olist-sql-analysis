/*
Purpose: Ranking of sellers by late delivery rate subject to a minimum delivery volume.
*/

WITH SellerOrders AS
(
	SELECT
		 YEAR(o.order_purchase_timestamp) as purchase_year
		,MONTH(o.order_purchase_timestamp) as purchase_month
		,oi.seller_id as seller
		,o.order_id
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
SellersInfo AS
(
	SELECT
		 so.purchase_year
		,so.purchase_month
		,so.seller
		,SUM(so.delivered_order) as total_delivered_orders
		,SUM(so.late_delivered_order) as total_late_delivered_orders
	FROM SellerOrders so
	GROUP BY
		 so.purchase_year
		,so.purchase_month
		,so.seller
	HAVING SUM(so.delivered_order) >= 10
),
sellersLateRate AS
(
	SELECT
		 si.purchase_year
		,si.purchase_month
		,si.seller
		,si.total_delivered_orders
		,si.total_late_delivered_orders
		,ROUND((si.total_late_delivered_orders / NULLIF(si.total_delivered_orders, 0)) * 100.0, 2) as late_delivery_rate
	FROM SellersInfo si
),
SellerRank AS
(
	SELECT
		 slr.purchase_year
		,slr.purchase_month
		,slr.seller
		,slr.total_delivered_orders
		,slr.total_late_delivered_orders
		,slr.late_delivery_rate
		,ROW_NUMBER() OVER (
			PARTITION BY slr.purchase_year, slr.purchase_month
			ORDER BY slr.late_delivery_rate DESC, slr.seller
		) as late_delivery_rank
	FROM sellersLateRate slr
)
SELECT
	sr.purchase_year
	,sr.purchase_month
	,sr.seller
	,sr.total_delivered_orders
	,sr.total_late_delivered_orders
	,sr.late_delivery_rate
	,sr.late_delivery_rank
FROM SellerRank sr
WHERE sr.late_delivery_rank <= 3
ORDER BY
	sr.purchase_year
	,sr.purchase_month
	,sr.late_delivery_rank;
