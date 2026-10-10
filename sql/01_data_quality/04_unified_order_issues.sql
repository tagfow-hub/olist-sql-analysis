/*
Purpose: Unified presentation of missing approval dates and late delivery issues.
*/

SELECT
	 o.order_id
	,'missing approval date' as issue_type
	,YEAR(o.order_purchase_timestamp) as purchase_year
	,MONTH(o.order_purchase_timestamp) as purchase_month
FROM orders o
WHERE o.order_approved_at IS NULL
	UNION ALL
SELECT
	 o.order_id
	,'orders delivered late' as issue_type
	,YEAR(o.order_purchase_timestamp) as purchase_year
	,MONTH(o.order_purchase_timestamp) as purchase_month
FROM orders o
WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date
ORDER BY
    purchase_year,
    purchase_month,
    order_id,
    issue_type;
