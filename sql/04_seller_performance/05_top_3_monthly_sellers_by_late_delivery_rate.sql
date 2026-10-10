/*
Purpose: Monthly presentation of the top three sellers by late delivery rate.
*/

WITH SellersTotals AS
(
	SELECT
		 YEAR(o.order_purchase_timestamp) as purchase_year
		,MONTH(o.order_purchase_timestamp) as purchase_month
		,oi.seller_id as seller
		,COUNT(DISTINCT CASE
			WHEN o.order_delivered_customer_date IS NOT NULL
			  THEN o.order_id
		 END
		) as total_deliveries
		,COUNT(DISTINCT CASE
			WHEN o.order_delivered_customer_date IS NOT NULL
			  AND o.order_delivered_customer_date > o.order_estimated_delivery_date
			    THEN o.order_id
		 END
		) as total_late_deliveries
	FROM orders o
	INNER JOIN order_items oi
		ON o.order_id = oi.order_id
	GROUP BY
		 YEAR(o.order_purchase_timestamp)
		,MONTH(o.order_purchase_timestamp)
		,oi.seller_id
	HAVING
		total_deliveries >= 10
),
SellersRate AS
(
		SELECT
			 st.purchase_year
			,st.purchase_month
			,st.seller
			,st.total_deliveries
			,st.total_late_deliveries
			,ROUND((st.total_late_deliveries / st.total_deliveries) * 100.0 , 2 ) as late_deliveries_rate
			,ROW_NUMBER() OVER
					(PARTITION BY st.purchase_year, st.purchase_month
						ORDER BY
							ROUND((st.total_late_deliveries / st.total_deliveries) * 100.0 , 2 )
								DESC,
							st.seller) as late_sellers_rank
		FROM SellersTotals st
)
SELECT
	sr.purchase_year
	,sr.purchase_month
	,sr.seller
	,sr.total_deliveries
	,sr.total_late_deliveries
	,sr.late_deliveries_rate
	,sr.late_sellers_rank
FROM SellersRate sr
WHERE sr.late_sellers_rank <= 3
ORDER BY
	sr.purchase_year
	,sr.purchase_month
	,sr.late_sellers_rank;
