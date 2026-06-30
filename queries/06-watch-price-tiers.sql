SELECT
  CASE
    WHEN price_usd < 500 THEN 'entry'
    WHEN price_usd < 5000 THEN 'collector'
    ELSE 'luxury'
  END AS price_tier,
  count(*) AS total_models,
  round(avg(price_usd), 2) AS avg_price_usd
FROM postgres.public.watch_models
GROUP BY
  CASE
    WHEN price_usd < 500 THEN 'entry'
    WHEN price_usd < 5000 THEN 'collector'
    ELSE 'luxury'
  END
ORDER BY avg_price_usd DESC
