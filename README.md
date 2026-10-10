# Olist Seller and Delivery Performance Analysis

## Project Background

Olist is a Brazilian e-commerce marketplace that connects customers with multiple sellers. This project analyzes the Brazilian E-Commerce Public Dataset by Olist with MySQL, with a primary focus on seller performance, delivery reliability and the data-quality conditions that affect those conclusions.

The source contains approximately 100,000 orders and related item, seller, customer, payment, product, review and geolocation records. The raw CSV files are not committed to this repository. They can be downloaded from the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/olistbr/brazilian-ecommerce/home/).

## Business Objective

The analysis is organized around three questions:

1. How reliably were orders delivered within the promised timeframe?
2. Which sellers repeatedly appear at the top of revenue or late-delivery rankings?
3. Which data-quality issues and analytical assumptions materially affect the interpretation?

The project also includes supporting revenue, customer, payment and product queries to demonstrate a broader range of SQL techniques.

## Data Structure

The MySQL schema contains nine tables connected primarily through `order_id`, `customer_id`, `seller_id` and `product_id`.

![Olist entity relationship diagram](images/olist_erd.png)

The full schema is available in [`schema/olist_mysql_schema.sql`](schema/olist_mysql_schema.sql), and the table grains and key fields are described in [`schema/data_dictionary.md`](schema/data_dictionary.md).

## Executive Summary

Across the complete source, 96,476 orders have a recorded customer delivery date. Of those, 7,827 were delivered after the estimated date, producing an overall late-delivery rate of **8.11%**. Late orders arrived an average of **8.87 days** after the estimated delivery date.

Monthly performance was not stable. Within the comparable January 2017–August 2018 period, the late-delivery rate reached **14.31% in November 2017**, **16.00% in February 2018** and **21.36% in March 2018**. These peaks identify periods for further operational investigation, but the available data does not establish whether sellers, carriers, demand spikes or other factors caused the deterioration.

Delivery was also relatively long for a large share of completed orders: **68.19%** of delivered orders took at least eight calendar days from purchase to delivery. The project therefore treats delivery reliability and delivery speed as related but distinct measures.

## Key Findings

### Delivery reliability changed materially over time

![Monthly late delivery rate](images/charts/monthly_late_delivery_rate.png)

- The weighted late-delivery rate from January 2017 through August 2018 was **8.13%**.
- March 2018 had the highest monthly rate in this period: **1,496 of 7,003 delivered orders were late**.
- The sharp increases in November 2017 and February–March 2018 should be investigated by seller, geography, product category and logistics stage before drawing causal conclusions.

### Most completed deliveries took more than one week

![Delivered orders by delivery time](images/charts/delivery_time_buckets.png)

| Purchase-to-delivery time | Delivered orders | Share |
|---|---:|---:|
| 0–3 days | 6,952 | 7.21% |
| 4–7 days | 23,744 | 24.61% |
| 8–14 days | 37,980 | 39.37% |
| 15+ days | 27,800 | 28.82% |

The bucket distribution measures delivery speed, not whether the marketplace met its promise. An order can take many days and still be on time if the estimated date was later.

### Revenue grew while delivery performance remained volatile

![Monthly gross product revenue](images/charts/monthly_gross_product_revenue.png)

Gross product revenue totaled **R$13.59 million** across the complete source and exceeded **R$1.0 million in November 2017**, the highest month in the comparable chart period. Revenue growth and delivery quality should be reviewed together, but this project does not claim that higher revenue caused the late-delivery spikes.

### Monthly seller leadership was distributed

The monthly top-five revenue output contains **45 different sellers**. The most frequently appearing seller was `4869f7a5dfa277a7dca6462dcf3b52b2`, which appeared in the monthly top five ten times. This suggests that seller monitoring should combine sustained performance with monthly exceptions rather than rely on a single all-time ranking.

Seller late-rate rankings use minimum delivered-order thresholds to reduce noise. High rates can still be based on modest monthly volumes, so the rate and denominator must always be read together.

### Representative query output

![Monthly late delivery rate query and selected result rows](images/screenshots/monthly_late_delivery_rate_query_result.png)

This result preview pairs the core query logic with selected rows from the validated output. The complete query is available in [`04_monthly_late_delivery_rate.sql`](sql/02_delivery_analysis/04_monthly_late_delivery_rate.sql), and the full result set is stored in [`03_monthly_late_delivery_rate.csv`](results/query_outputs/03_monthly_late_delivery_rate.csv).

### Missing dates require business-context checks

| Field | Missing values |
|---|---:|
| Purchase timestamp | 0 |
| Approval timestamp | 160 |
| Carrier delivery date | 1,783 |
| Customer delivery date | 2,965 |
| Estimated delivery date | 0 |

Not every missing delivery timestamp is a data error. Canceled, unavailable, processing and shipped orders may legitimately lack a final delivery date. The detailed quality queries therefore evaluate missing fields together with order status.

## Recommendations

1. Review the November 2017 and February–March 2018 cohorts by seller, customer state and shipping stage to locate where the deterioration entered the order lifecycle.
2. Monitor seller late-delivery rates only beside delivered-order volume. Use a minimum-volume rule and retain the denominator in every report.
3. Separate delivery speed from promise reliability. A fast order can still be late, and a slow order can still meet its estimate.
4. Track missing approval and delivery dates by order status so expected operational nulls are not reported as data defects.
5. Use the seller rankings as an exception-monitoring tool, not as evidence that a seller caused an order-level delay.

## Metric Definitions and Assumptions

- **Gross product revenue** is `SUM(order_items.price)`. It excludes freight and does not net discounts, refunds or cancellations.
- **Late delivery** means `order_delivered_customer_date > order_estimated_delivery_date`.
- **Late-delivery rate** uses delivered orders as the denominator.
- **Delivery time** uses calendar-day differences between purchase and customer delivery dates.
- Revenue queries currently include order items regardless of order status. Cancellation treatment should be defined before using the metric for financial reporting.
- When an order contains multiple sellers, the order-level delivery outcome is associated with each seller present in that order. This supports portfolio analysis but does not assign operational causality.
- Rankings use `ROW_NUMBER()` with the seller identifier as a deterministic secondary sort key.
- Seller queries use minimum monthly delivery thresholds of 10, 15 or 20 orders depending on the analytical question.
- The first and final source months contain partial observations. The CSV outputs retain them, while the primary trend charts use January 2017 through August 2018.

## SQL Coverage

The project contains 33 SQL files organized by analytical topic:

| Folder | Files | Main techniques |
|---|---:|---|
| `01_data_quality` | 8 | Conditional aggregation, NULL handling, set operations and anomaly checks |
| `02_delivery_analysis` | 11 | Date calculations, monthly aggregation, rates and classification |
| `03_revenue_analysis` | 3 | Joins, running totals and rolling averages |
| `04_seller_performance` | 7 | Multi-stage CTEs, window functions and rankings |
| `05_customer_analysis` | 2 | Customer-level aggregation and date spans |
| `06_payment_analysis` | 1 | Conditional distinct counts |
| `07_product_analysis` | 1 | Product classification and translation joins |

All 34 statements across the 33 SQL files executed successfully in MySQL. See the [`validation report`](results/validation_report.md) for the execution and reconciliation checks.

## Repository Structure

```text
Olist-SQL-Project/
├── README.md
├── sql/
│   ├── 01_data_quality/
│   ├── 02_delivery_analysis/
│   ├── 03_revenue_analysis/
│   ├── 04_seller_performance/
│   ├── 05_customer_analysis/
│   ├── 06_payment_analysis/
│   └── 07_product_analysis/
├── results/
│   ├── query_outputs/
│   └── validation_report.md
├── images/
│   ├── charts/
│   ├── screenshots/
│   └── olist_erd.png
└── schema/
    ├── data_dictionary.md
    └── olist_mysql_schema.sql
```

## How to Reproduce

1. Download the nine source CSV files from the Olist dataset page on Kaggle.
2. Run [`schema/olist_mysql_schema.sql`](schema/olist_mysql_schema.sql). **Warning:** the script drops and recreates a database named `olist`.
3. Import the CSV files in the order documented at the top of the schema file.
4. Use UTF-8 encoding, comma delimiters, top-row headers and empty-string-to-NULL conversion.
5. Run the SQL files in their numbered folder order. Each file can also be executed independently after the schema and data are loaded.

## Tools

- MySQL 9.7.0
- DBeaver 26.0.4
- SQL concepts: joins, CTEs, window functions, conditional aggregation, set operations and date calculations

## Author

[tagfow-hub](https://github.com/tagfow-hub)
