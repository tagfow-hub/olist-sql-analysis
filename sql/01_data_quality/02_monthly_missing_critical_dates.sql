/*
Purpose: Monthly analysis of orders with missing approval or customer delivery dates.
*/

	SELECT
		 YEAR(o.order_purchase_timestamp) as purchase_year
		,MONTH(o.order_purchase_timestamp) as purchase_month
		,COUNT(o.order_id) as total_orders
		,SUM(CASE
			WHEN o.order_status NOT IN ('canceled', 'unavailable')
				AND o.order_approved_at IS NULL
			   THEN 1
			      ELSE 0
		  	   END
		) as total_missing_approval_date
		,SUM(CASE
			WHEN o.order_status = 'delivered'
				AND o.order_delivered_customer_date IS NULL
			   THEN 1
			      ELSE 0
			   END
		) 	as total_missing_delivered_customer_date
		,ROUND(SUM(CASE
			WHEN (o.order_status = 'delivered'
					AND o.order_delivered_customer_date IS NULL)
				OR (o.order_status NOT IN ('canceled', 'unavailable')
					AND o.order_approved_at IS NULL)
			   THEN 1
			      ELSE 0
				END) * 100.0 / NULLIF(COUNT(o.order_id), 0), 2) as missing_critical_date_rate
	FROM orders o
	GROUP BY
		 YEAR(o.order_purchase_timestamp)
		,MONTH(o.order_purchase_timestamp)
	ORDER BY
		 purchase_year
		,purchase_month;
