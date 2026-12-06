WITH classified AS (
  SELECT
    f.franchise_name,
    ai_analyze_sentiment(t.review) AS sentiment
  FROM
    my_bakehouse.silver.customer_reviews t
      JOIN my_bakehouse.gold.dim_franchises f
        ON CAST(t.franchiseID AS STRING) = f.franchise_id
)
SELECT
  franchise_name,
  COUNT(*) AS non_positive_review_count
FROM
  classified
WHERE
  sentiment <> 'positive'
GROUP BY
  franchise_name
ORDER BY
  non_positive_review_count DESC
LIMIT 10