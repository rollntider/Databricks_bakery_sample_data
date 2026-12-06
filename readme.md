# Bakery Stats — Chart Reference

Dashboard: **Bakery Stats** (draft). Two pages of charts over the `my_bakehouse` Unity Catalog data.

## Data sources

* `my_bakehouse.gold.fct_transactions` — sales transactions (`franchise_id`, `totalPrice`, ...)
* `my_bakehouse.gold.dim_franchises` — franchise reference (`franchise_id`, `franchise_name`, ...)
* `my_bakehouse.silver.customer_reviews` — raw customer reviews (`review`, `franchiseID`)

Join note: `customer_reviews.franchiseID` is numeric while `dim_franchises.franchise_id` is text — cast when joining: `CAST(t.franchiseID AS STRING) = f.franchise_id`.

## Page 1 — Total sales of franchises

### 1. Total sales of franchises
* Horizontal bar chart: SUM of `total_sales` per `franchise_name`, all franchises (46).
* Sorted largest first. Sorting is set on the Franchises axis in the chart config (sort by Total sales, descending) — the dataset SQL's ORDER BY is ignored by charts.
* Dataset: **TotalsalesPrice** (local metric view) — joins `fct_transactions` to `dim_franchises` on `franchise_id` and sums `totalPrice` per franchise. Column names in the gold tables are `franchise_id` / `franchise_name` (snake_case), not `franchiseID` / `name`.

### 2. Bar 1 (Top 10)
* Same view limited to the 10 highest-selling franchises (`ORDER BY total_sales DESC LIMIT 10` in the dataset).
* Dataset: **top 10 total sales** (SQL dataset).

## Page 2 — Reviews

### 1. Positive
* Bar chart: positive review counts per franchise, sorted descending (top 10).
* Dataset: **Review sentiment positive** — classifies each review once with `ai_analyze_sentiment(review)` in a CTE, filters to `sentiment = 'positive'`, and aggregates to `COUNT(*) AS positive_review_count` grouped by `franchise_name` (top 10). The chart binds `SUM(positive_review_count)` — verified working.

### 2. Negative
* Bar chart: non-positive review counts per franchise (top 10).
* Dataset: **Negative Sentiment Analysis of Franchise Reviews** — same classification, keeps everything except `positive`.

## Maintenance notes

* AI sentiment output is sampled: classify each review once per query (CTE) and filter the stored value, never call the function twice on the same input.
* Table alias qualification on functions is invalid SQL: `ai_analyze_sentiment(review)`, not `t.ai_analyze_sentiment(review)`.
* Chart sorting lives in the widget's axis settings, not the dataset SQL.