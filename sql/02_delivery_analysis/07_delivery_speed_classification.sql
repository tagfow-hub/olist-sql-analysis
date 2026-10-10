/*
Purpose: Classification of delivered orders by delivery speed.
*/

SELECT
    o.order_id,
    DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS days_until_delivered,
    CASE
		WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) < 0 THEN 'invalid'
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) <= 7 THEN 'fast'
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 8 AND 14 THEN 'normal'
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) BETWEEN 15 AND 30 THEN 'slow'
        ELSE 'very slow'
    END AS delivery_speed
FROM orders o
WHERE o.order_delivered_customer_date IS NOT NULL
	AND o.order_purchase_timestamp IS NOT NULL
ORDER BY
    days_until_delivered ASC;
