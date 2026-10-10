# Query Results

This directory contains selected portfolio outputs rather than an export of every SQL query.

The nine CSV files in `query_outputs/` support the findings and charts presented in the main project README:

| Output | Related SQL analysis |
|---|---|
| `01_missing_dates_summary.csv` | Critical date completeness |
| `02_monthly_delivery_performance.csv` | Monthly delivery outcome breakdown |
| `03_monthly_late_delivery_rate.csv` | Late deliveries among delivered orders |
| `04_average_late_delivery_delay.csv` | Average delay among late orders |
| `05_monthly_estimated_vs_actual_delivery_gap.csv` | Actual delivery compared with the estimate |
| `06_delivery_time_buckets.csv` | Distribution of purchase-to-delivery duration |
| `07_monthly_revenue_running_total_and_rolling_average.csv` | Gross product revenue trend |
| `08_top_5_sellers_by_monthly_revenue.csv` | Monthly seller revenue ranking |
| `09_top_3_monthly_sellers_by_late_delivery_rate.csv` | Monthly seller late-rate ranking with a minimum-volume condition |

The results were calculated from the same local Olist CSV files loaded into MySQL. Counts, grouping rules, date differences, ranking logic and rounding were aligned with their corresponding SQL files.

The complete execution check for all SQL files is recorded in [`validation_report.md`](validation_report.md).
