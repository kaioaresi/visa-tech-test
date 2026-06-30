SELECT
  w.watch_id,
  w.brand_name,
  w.model_name,
  w.horology_level,
  w.price_usd,
  w.origin_country,
  r.region_name
FROM postgres.public.watch_models w
JOIN mysql.lab1visa.regions r
  ON w.origin_country = r.country
ORDER BY w.price_usd DESC
