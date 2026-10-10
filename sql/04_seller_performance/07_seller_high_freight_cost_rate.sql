/*
Purpose: Seller-level analysis of order items whose freight cost exceeds the product price.
*/

SELECT
	oi.seller_id,
	COUNT(*) AS total_order_items,
	SUM(CASE WHEN oi.freight_value > oi.price THEN 1 ELSE 0 END) AS high_freight_cost_items,
	ROUND((SUM(CASE WHEN oi.freight_value > oi.price THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)) * 100, 2) AS high_freight_cost_item_rate
FROM order_items oi
GROUP BY
	oi.seller_id
ORDER BY
	high_freight_cost_item_rate DESC;
