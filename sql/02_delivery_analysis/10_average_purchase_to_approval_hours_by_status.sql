/*
Purpose: Analysis of average purchase-to-approval time by order status.
*/

SELECT
	o.order_status,
	ROUND(AVG(TIMESTAMPDIFF(
		HOUR,
		o.order_purchase_timestamp,
		o.order_approved_at
	)), 2) as avg_purchase_to_approval_hours
FROM orders o
WHERE o.order_purchase_timestamp IS NOT NULL
	AND o.order_approved_at IS NOT NULL
GROUP BY
	o.order_status
ORDER BY
	o.order_status;
