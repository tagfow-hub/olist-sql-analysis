/*
Purpose: Identification of orders with one or more missing critical dates.
*/

SELECT
	o.order_id,
	o.order_status,
	CASE WHEN o.order_purchase_timestamp IS NULL THEN 1 ELSE 0 END as missing_purchase_timestamp,
	CASE
		WHEN o.order_status NOT IN ('canceled', 'unavailable')
			AND o.order_approved_at IS NULL THEN 1
		ELSE 0
	END as missing_approval_date,
	CASE
		WHEN o.order_status IN ('shipped', 'delivered')
			AND o.order_delivered_carrier_date IS NULL THEN 1
		ELSE 0
	END as missing_carrier_delivery_date,
	CASE
		WHEN o.order_status = 'delivered'
			AND o.order_delivered_customer_date IS NULL THEN 1
		ELSE 0
	END as missing_customer_delivery_date,
	CASE WHEN o.order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END as missing_estimated_delivery_date
FROM orders o
WHERE
	o.order_purchase_timestamp IS NULL
	OR (o.order_status NOT IN ('canceled', 'unavailable')
		AND o.order_approved_at IS NULL)
	OR (o.order_status IN ('shipped', 'delivered')
		AND o.order_delivered_carrier_date IS NULL)
	OR (o.order_status = 'delivered'
		AND o.order_delivered_customer_date IS NULL)
	OR o.order_estimated_delivery_date IS NULL
	ORDER BY
		o.order_id;
