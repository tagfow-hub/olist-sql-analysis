/*
Purpose: Monthly revenue analysis with a running total and three-month rolling average.
*/

WITH MonthlyInfo AS
(
    SELECT
         YEAR(o.order_purchase_timestamp) AS purchase_year,
         MONTH(o.order_purchase_timestamp) AS purchase_month,
         ROUND(SUM(oi.price), 2) AS monthly_revenue
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
         YEAR(o.order_purchase_timestamp),
         MONTH(o.order_purchase_timestamp)
)
SELECT
     mi.purchase_year,
     mi.purchase_month,
     mi.monthly_revenue,
     ROUND(
        SUM(mi.monthly_revenue) OVER
        (
            ORDER BY mi.purchase_year, mi.purchase_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
     ) AS running_total_revenue,
     ROUND(
        AVG(mi.monthly_revenue) OVER
        (
            ORDER BY mi.purchase_year, mi.purchase_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
     ) AS three_month_rolling_avg_revenue
FROM MonthlyInfo mi
ORDER BY
     mi.purchase_year ASC,
     mi.purchase_month ASC;
