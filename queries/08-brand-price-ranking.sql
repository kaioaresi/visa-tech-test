SELECT
  brand_name,
  model_name,
  horology_level,
  origin_country,
  price_usd
FROM postgres.public.watch_models
ORDER BY price_usd DESC
