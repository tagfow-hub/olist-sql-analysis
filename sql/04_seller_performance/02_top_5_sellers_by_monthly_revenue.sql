/*
Purpose: Monthly ranking of the top five sellers by revenue.
*/

WITH SellersMonthRevenue AS
(
    SELECT
         YEAR(o.order_purchase_timestamp) AS purchase_year,
         MONTH(o.order_purchase_timestamp) AS purchase_month,
         oi.seller_id,
         ROUND(SUM(oi.price), 2) AS total_revenue
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
         YEAR(o.order_purchase_timestamp),
         MONTH(o.order_purchase_timestamp),
         oi.seller_id
),
SellersRankMonth AS
(
    SELECT
         smr.purchase_year,
         smr.purchase_month,
         smr.seller_id,
         smr.total_revenue,
         ROW_NUMBER() OVER (
             PARTITION BY smr.purchase_year, smr.purchase_month
             ORDER BY smr.total_revenue DESC, smr.seller_id
         ) AS sellers_rank
    FROM SellersMonthRevenue smr
)
SELECT
    purchase_year,
    purchase_month,
    seller_id,
    total_revenue,
    sellers_rank
FROM SellersRankMonth
WHERE sellers_rank <= 5
ORDER BY
    purchase_year ASC,
    purchase_month ASC,
	sellers_rank ASC;
