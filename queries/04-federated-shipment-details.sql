SELECT
  s.shipment_id,
  s.status,
  s.origin,
  s.destination,
  c.customer_name,
  c.country,
  cs.segment_name,
  r.region_name,
  s.shipment_value
FROM postgres.public.shipments s
JOIN mysql.lab1visa.customers c
  ON s.customer_id = c.customer_id
JOIN mysql.lab1visa.customer_segments cs
  ON c.segment_id = cs.segment_id
JOIN mysql.lab1visa.regions r
  ON c.region_id = r.region_id
ORDER BY s.shipment_id
