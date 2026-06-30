SELECT
  origin_country,
  count(*) AS total_models,
  round(avg(price_usd), 2) AS avg_price_usd,
  max(price_usd) AS highest_price_usd
FROM postgres.public.watch_models
GROUP BY origin_country
ORDER BY total_models DESC, avg_price_usd DESC
