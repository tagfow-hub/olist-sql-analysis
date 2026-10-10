/*
Purpose: Monthly comparison of estimated and actual customer delivery dates.
*/

SELECT
    YEAR(o.order_purchase_timestamp) AS order_year,
    MONTH(o.order_purchase_timestamp) AS order_month,
    ROUND(
        AVG(DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date)),
        2
    ) AS avg_delivery_gap_days
FROM orders o
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY
    order_year ASC,
    order_month ASC;
