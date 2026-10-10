/*
Purpose: Comparison of delivery-date calculations under different NULL-handling approaches.
*/

SELECT
	ROUND(AVG(DATEDIFF(
		o.order_delivered_customer_date,
		o.order_purchase_timestamp
	)), 2) as avg_observed_delivery_days,
	ROUND(AVG(DATEDIFF(
		COALESCE(o.order_delivered_customer_date, o.order_estimated_delivery_date),
		o.order_purchase_timestamp
	)), 2) as avg_delivery_days_with_estimated_fallback
FROM orders o
WHERE o.order_purchase_timestamp IS NOT NULL;
