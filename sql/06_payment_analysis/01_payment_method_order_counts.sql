/*
Purpose: Presentation of total orders and orders paid by credit card or voucher.
*/

SELECT
	COUNT(DISTINCT o.order_id) as total_orders,
	COUNT(DISTINCT CASE
		WHEN op.payment_type = 'credit_card' THEN o.order_id
	END) as total_credit_card_orders,
	COUNT(DISTINCT CASE
		WHEN op.payment_type = 'voucher' THEN o.order_id
	END) as total_voucher_orders
FROM orders o
INNER JOIN order_payments op
		ON op.order_id = o.order_id;
