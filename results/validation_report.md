# SQL Validation Report

**Validation date:** 2026-10-10  
**Database:** `olist`  
**Engine:** MySQL 9.7.0  
**Execution environment:** DBeaver 26.0.4

## Summary

All 33 SQL files were executed successfully against the loaded Olist database.

- SQL files validated: 33
- SQL statements executed: 34
- Successful statements: 34
- Failed statements: 0

The statement count is higher than the file count because `01_data_quality/06_late_orders_set_operations.sql` contains two independent set-operation queries.

## Files by analysis area

| Analysis area | Files validated |
|---|---:|
| Data quality | 8 |
| Delivery analysis | 11 |
| Revenue analysis | 3 |
| Seller performance | 7 |
| Customer analysis | 2 |
| Payment analysis | 1 |
| Product analysis | 1 |
| **Total** | **33** |

## Validation scope

This execution confirms that the queries:

- are accepted by the configured MySQL engine;
- reference tables and columns that exist in the loaded schema;
- complete without runtime SQL errors;
- return result sets against the Olist data.

Execution success does not, by itself, prove that every business definition is the only possible interpretation. Revenue scope, canceled orders, multi-seller attribution, and other analytical assumptions will be documented in the project README.

## Portfolio-output checks

- Selected outputs: 9 CSV files
- Visualizations: 3 PNG charts
- Orders in the source: 99,441
- Delivered orders: 96,476
- Delivery-bucket reconciliation: 96,476 orders
- Late delivered orders: 7,827
- Gross product revenue reconciliation: R$13,591,643.70

The portfolio outputs were independently reproduced from the local source CSV files using the same business rules as the SQL queries. This provided a second check on row counts, date logic, grouping, ranking and revenue totals.

## Known limitations

- DBeaver export was not used for the final CSV files because the same outputs could be reproduced directly from the source files without using stored database credentials.
- The source contains partial boundary months. The CSV files retain all periods, while the trend charts use January 2017 through August 2018 for a more comparable monthly view.
