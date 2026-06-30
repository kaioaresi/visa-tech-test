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
  --execute "SELECT w.brand_name, w.model_name, w.price_usd, w.origin_country, r.region_name FROM postgres.public.watch_models w JOIN mysql.lab1visa.regions r ON w.origin_country = r.country ORDER BY w.price_usd DESC"
```
