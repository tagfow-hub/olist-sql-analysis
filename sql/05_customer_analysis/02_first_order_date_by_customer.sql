/*
Purpose: Presentation of the first chronological order date for each customer.
*/

SELECT
	c.customer_unique_id,
	MIN(o.order_purchase_timestamp) as first_order
FROM orders o
INNER JOIN customers c
	ON c.customer_id = o.customer_id
GROUP BY
	c.customer_unique_id
ORDER BY
	first_order ASC;
