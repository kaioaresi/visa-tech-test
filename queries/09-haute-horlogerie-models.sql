SELECT
  brand_name,
  model_name,
  price_usd,
  origin_country
FROM postgres.public.watch_models
WHERE horology_level = 'haute_horlogerie'
ORDER BY price_usd DESC
