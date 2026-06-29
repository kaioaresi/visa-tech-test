# Reset do Ambiente

## Reset sem apagar dados

```bash
docker compose down
docker compose up -d
```

## Reset completo

```bash
docker compose down -v
docker compose up -d
```

Esse fluxo remove volumes e recria:

```text
PostgreSQL data
MySQL data
Metabase data
Keycloak client trino
Keycloak user trino-user
Trino catalogs
Metabase admin
Metabase database Trino Federation
```

## Revalidar depois do reset

```bash
docker compose ps
curl -k -I https://localhost:8443/ui/
```

Depois valide a query federada:

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT s.shipment_id, s.status, c.customer_name FROM postgres.public.shipments s JOIN mysql.lab1visa.customers c ON s.customer_id = c.customer_id"
```
