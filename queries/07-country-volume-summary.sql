SELECT
  c.country,
  r.region_name,
  count(*) AS total_shipments,
  sum(s.shipment_value) AS total_value
FROM postgres.public.shipments s
JOIN mysql.lab1visa.customers c
  ON s.customer_id = c.customer_id
JOIN mysql.lab1visa.regions r
  ON c.region_id = r.region_id
GROUP BY c.country, r.region_name
ORDER BY total_shipments DESC, total_value DESC
