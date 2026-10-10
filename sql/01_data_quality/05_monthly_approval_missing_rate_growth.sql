/*
Purpose: Analysis of months in which the missing approval-date rate increased.
*/

WITH MonthMetric AS
(
	SELECT
		 YEAR(o.order_purchase_timestamp) as purchase_year
		,MONTH(o.order_purchase_timestamp) as purchase_month
		,COUNT(o.order_id) as total_orders
		,SUM(CASE
				WHEN o.order_approved_at IS NULL
					THEN 1
						ELSE 0
		END) as missing_approval_date
		,SUM(CASE
				WHEN o.order_approved_at IS NULL THEN 1 ELSE 0
			END) * 100.0 / NULLIF(COUNT(o.order_id), 0)
		as approval_missing_rate
	FROM orders o
	GROUP BY
		YEAR(o.order_purchase_timestamp)
		,MONTH(o.order_purchase_timestamp)
),
MonthRateChanges AS
(
		SELECT
			 mm.purchase_year
			,mm.purchase_month
			,mm.total_orders
			,mm.missing_approval_date
			,mm.approval_missing_rate
			,LAG(mm.approval_missing_rate, 1) OVER
				(ORDER BY mm.purchase_year, mm.purchase_month)
			as previous_month_approval_missing_rate
		FROM MonthMetric mm
)
SELECT
	 mrc.purchase_year
	,mrc.purchase_month
	,mrc.total_orders
	,mrc.missing_approval_date
	,ROUND(mrc.approval_missing_rate, 2) as approval_missing_rate
	,ROUND(mrc.previous_month_approval_missing_rate, 2) as previous_month_approval_missing_rate
FROM MonthRateChanges mrc
WHERE
	mrc.approval_missing_rate > mrc.previous_month_approval_missing_rate
ORDER BY
	 mrc.purchase_year
	,mrc.purchase_month;
