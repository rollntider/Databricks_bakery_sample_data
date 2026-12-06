SELECT
  t.franchise_id,
  f.franchise_name AS franchise_name,
  SUM(t.totalPrice) AS total_sales
FROM my_bakehouse.gold.fct_transactions t
JOIN my_bakehouse.gold.dim_franchises f
  ON t.franchise_id = f.franchise_id
GROUP BY t.franchise_id, f.franchise_name
ORDER BY total_sales DESC
limit 10