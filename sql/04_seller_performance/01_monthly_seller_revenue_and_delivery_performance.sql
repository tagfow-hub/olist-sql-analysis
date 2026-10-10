/*
Purpose: Monthly seller analysis of revenue, delivered orders, and late delivery rate.
*/

	WITH seller_order_month AS
(
  SELECT
        oi.seller_id,
        o.order_id,
        YEAR(o.order_purchase_timestamp) AS purchase_year,
        MONTH(o.order_purchase_timestamp) AS purchase_month,
        SUM(oi.price) AS order_revenue,
        CASE
            WHEN o.order_delivered_customer_date IS NOT NULL
            THEN 1
            ELSE 0
        END AS delivered_order,
        CASE
            WHEN o.order_delivered_customer_date IS NOT NULL
                 AND o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END AS late_delivered_order
  FROM order_items oi
    INNER JOIN orders o
        ON oi.order_id = o.order_id
  GROUP BY
        oi.seller_id,
        o.order_id,
        YEAR(o.order_purchase_timestamp),
        MONTH(o.order_purchase_timestamp),
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
)
SELECT
    som.seller_id,
    som.purchase_year,
    som.purchase_month,
    ROUND(SUM(som.order_revenue), 2) AS total_revenue,
    SUM(som.delivered_order) AS total_delivered_orders,
    SUM(som.late_delivered_order) AS total_late_delivered_orders,
    ROUND(
        SUM(som.late_delivered_order) * 100.0
        / SUM(som.delivered_order),
        2
    ) AS late_delivery_rate
FROM seller_order_month som
GROUP BY
    som.seller_id,
    som.purchase_year,
    som.purchase_month
HAVING
    SUM(som.delivered_order) >= 20
ORDER BY
    som.purchase_year ASC,
    som.purchase_month ASC,
    total_revenue DESC;
