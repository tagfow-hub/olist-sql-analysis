/*
Purpose: Analysis of order frequency and order-date span for repeat customers.
*/

SELECT
   c.customer_unique_id,
   COUNT(o.order_id) as total_orders,
   MIN(date(o.order_purchase_timestamp)) as first_order_date,
   MAX(DATE(o.order_purchase_timestamp)) as last_order_date,
	   DATEDIFF(
		   MAX(DATE(o.order_purchase_timestamp)),
		   MIN(DATE(o.order_purchase_timestamp))
	   ) as days_between_first_and_last_order
FROM orders o
INNER JOIN customers c
  ON c.customer_id = o.customer_id
GROUP BY
   c.customer_unique_id
HAVING
	   COUNT(o.order_id) >= 2
ORDER BY
   total_orders DESC,
	   c.customer_unique_id ASC;
