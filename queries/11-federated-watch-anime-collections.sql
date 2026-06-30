SELECT
  w.brand_name,
  w.model_name,
  w.horology_level,
  w.price_usd,
  a.anime_name,
  g.genre_name,
  s.studio_name,
  c.collection_name
FROM postgres.public.watch_models w
JOIN mysql.lab1visa.watch_anime_collections c
  ON w.watch_id = c.watch_id
JOIN mysql.lab1visa.animes a
  ON c.anime_id = a.anime_id
JOIN mysql.lab1visa.anime_genres g
  ON a.genre_id = g.genre_id
JOIN mysql.lab1visa.anime_studios s
  ON a.studio_id = s.studio_id
ORDER BY w.price_usd DESC
