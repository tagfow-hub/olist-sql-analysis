/*
Purpose: Distribution of delivered orders across delivery-time buckets.
*/

WITH delivery_buckets AS
(
    SELECT
        CASE
			WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) < 0 THEN 'invalid'
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 0 AND 3 THEN '0-3 days'
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 4 AND 7 THEN '4-7 days'
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 8 AND 14 THEN '8-14 days'
            ELSE '15+ days'
        END AS delivery_time_bucket,
        CASE
			WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) < 0 THEN 0
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 0 AND 3 THEN 1
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 4 AND 7 THEN 2
            WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 8 AND 14 THEN 3
            ELSE 4
        END AS bucket_order
    FROM orders o
    WHERE o.order_delivered_customer_date IS NOT NULL
		AND o.order_purchase_timestamp IS NOT NULL
)
SELECT
    delivery_time_bucket,
    COUNT(*) AS total_orders
FROM delivery_buckets
GROUP BY
    delivery_time_bucket,
    bucket_order
ORDER BY
    bucket_order;
