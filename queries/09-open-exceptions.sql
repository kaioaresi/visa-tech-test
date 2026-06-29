SELECT
  s.shipment_id,
  c.customer_name,
  cs.segment_name,
  s.status,
  s.origin,
  s.destination,
  s.planned_delivery_date,
  max(e.event_type) AS latest_exception_type
FROM postgres.public.shipments s
JOIN mysql.lab1visa.customers c
  ON s.customer_id = c.customer_id
JOIN mysql.lab1visa.customer_segments cs
  ON c.segment_id = cs.segment_id
LEFT JOIN postgres.public.shipment_events e
  ON s.shipment_id = e.shipment_id
 AND e.event_type IN ('CUSTOMS_HOLD')
WHERE s.status IN ('DELAYED', 'IN_TRANSIT')
GROUP BY
  s.shipment_id,
  c.customer_name,
  cs.segment_name,
  s.status,
  s.origin,
  s.destination,
  s.planned_delivery_date
ORDER BY s.planned_delivery_date, s.shipment_id
