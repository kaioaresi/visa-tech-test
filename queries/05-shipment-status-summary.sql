SELECT
  status,
  count(*) AS total_shipments,
  sum(shipment_value) AS total_value
FROM postgres.public.shipments
GROUP BY status
ORDER BY total_shipments DESC, status
