# E-commerce Sales & Customer Analysis with BigQuery

SQL analysis of the public `thelook_ecommerce` dataset (synthetic data) in Google BigQuery.
The goal is to answer business questions about customers, products, orders and revenue.

## Status
Work in progress.
- [x] 01 Customer analysis
- [ ] 02 Product analysis
- [ ] 03 Order analysis
- [ ] 04 Revenue analysis

## Key findings so far (customer analysis)
- Customers are spread evenly across ages 12-70 and split almost 50/50 by gender.
- Three countries (China, United States, Brazil) account for about 71% of all users.
- Search brings in about 70% of users, so growth depends heavily on one channel.
- The share of young users (18-30) is about 22% in every large country, so country size, not age, explains the differences.

## Skills practiced
Aggregate functions, GROUP BY, WHERE vs HAVING, CASE WHEN, COUNTIF, UNION ALL

## Structure
- `queries/` SQL files with business question, approach and insight
- `results/` CSV exports of query results (data as of 9 Dec 2026)

## Data notes
- The `country` column contains duplicate labels in local languages: "España" (2 users) next to "Spain" (4,107),
  and "Deutschland" (1 user) next to "Germany" (4,212). Impact on results is negligible, so the data was not modified.
- Results reflect the dataset as of 9 Dec 2026. The dataset may be refreshed, so numbers can differ slightly when queries are re-run.

## Limitations
- Analysis uses single-table queries only; cross-table analysis (JOIN) is planned.
- The dataset is synthetic, so the findings illustrate method, not real market behavior.
