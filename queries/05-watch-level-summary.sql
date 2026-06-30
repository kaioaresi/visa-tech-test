SELECT
  horology_level,
  count(*) AS total_models,
  round(avg(price_usd), 2) AS avg_price_usd,
  min(price_usd) AS lowest_price_usd,
  max(price_usd) AS highest_price_usd
FROM postgres.public.watch_models
GROUP BY horology_level
ORDER BY avg_price_usd DESC
