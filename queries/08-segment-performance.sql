SELECT
  cs.segment_name,
  cs.sla_tier,
  count(*) AS total_shipments,
  count_if(s.status = 'DELIVERED') AS delivered_shipments,
  count_if(s.status = 'DELAYED') AS delayed_shipments,
  sum(s.shipment_value) AS total_value
FROM postgres.public.shipments s
JOIN mysql.lab1visa.customers c
  ON s.customer_id = c.customer_id
JOIN mysql.lab1visa.customer_segments cs
  ON c.segment_id = cs.segment_id
GROUP BY cs.segment_name, cs.sla_tier
ORDER BY total_value DESC
