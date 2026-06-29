SELECT
  s.origin,
  s.destination,
  count(*) AS total_shipments,
  count_if(s.actual_delivery_date IS NOT NULL AND s.actual_delivery_date <= s.planned_delivery_date) AS on_time_shipments,
  count_if(s.actual_delivery_date IS NOT NULL AND s.actual_delivery_date > s.planned_delivery_date) AS late_delivered_shipments,
  count_if(s.status = 'DELAYED') AS currently_delayed_shipments
FROM postgres.public.shipments s
JOIN postgres.public.delivery_sla sla
  ON s.origin = sla.lane_origin
 AND s.destination = sla.lane_destination
GROUP BY s.origin, s.destination
ORDER BY currently_delayed_shipments DESC, late_delivered_shipments DESC, total_shipments DESC
