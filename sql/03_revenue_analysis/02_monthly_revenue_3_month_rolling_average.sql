/*
Purpose: Monthly revenue analysis with a three-month rolling average.
*/

WITH MonthRevenue AS
(
	SELECT
		 YEAR(o.order_purchase_timestamp) as purchase_year
		,MONTH(o.order_purchase_timestamp) as purchase_month
		,SUM(oi.price) as monthly_revenue
	FROM orders o
	INNER JOIN order_items oi
		ON o.order_id = oi.order_id
	GROUP BY
		YEAR(o.order_purchase_timestamp)
		,MONTH(o.order_purchase_timestamp)
)
SELECT
	 mr.purchase_year
	,mr.purchase_month
	,mr.monthly_revenue
	,ROUND(AVG(monthly_revenue) OVER
		(ORDER BY mr.purchase_year, mr.purchase_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2)
	as three_month_rolling_avg
FROM MonthRevenue mr
ORDER BY
     mr.purchase_year,
     mr.purchase_month;
