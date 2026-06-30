# Comandos de Teste

Use estes comandos para preparar o ambiente. Durante a apresentacao, a validacao
principal pode ser executada manualmente no Metabase para demonstrar o fluxo
Metabase -> Trino -> PostgreSQL/MySQL.

## Recriar massa de dados

```bash
docker compose up --force-recreate postgres-init mysql-init
```

## Executar suite Trino

```bash
./scripts/validate-trino.sh
```

## Provisionar conteudo do Metabase

```bash
docker compose up --force-recreate metabase-content-init
```

## Validar manualmente no Metabase

No Metabase, acesse a conexao `Trino Federation`, crie uma pergunta de SQL
nativo e execute a query abaixo sem `;` no final:

```sql
WITH validation_checks AS (
  SELECT
    'postgres_watch_models_loaded' AS check_name,
    count(*) AS actual_value,
    19 AS expected_value
  FROM postgres.public.watch_models

  UNION ALL

  SELECT
    'mysql_origin_regions_loaded' AS check_name,
    count(*) AS actual_value,
    4 AS expected_value
  FROM mysql.lab1visa.regions

  UNION ALL

  SELECT
    'mysql_animes_loaded' AS check_name,
    count(*) AS actual_value,
    10 AS expected_value
  FROM mysql.lab1visa.animes

  UNION ALL

  SELECT
    'federated_watch_region_join' AS check_name,
    count(*) AS actual_value,
    19 AS expected_value
  FROM postgres.public.watch_models w
  JOIN mysql.lab1visa.regions r
    ON w.origin_country = r.country

  UNION ALL

  SELECT
    'federated_watch_anime_join' AS check_name,
    count(*) AS actual_value,
    10 AS expected_value
  FROM postgres.public.watch_models w
  JOIN mysql.lab1visa.watch_anime_collections c
    ON w.watch_id = c.watch_id
  JOIN mysql.lab1visa.animes a
    ON c.anime_id = a.anime_id
)
SELECT
  check_name,
  actual_value,
  expected_value,
  CASE
    WHEN actual_value = expected_value THEN 'PASS'
    ELSE 'FAIL'
  END AS status
FROM validation_checks
ORDER BY check_name
```

Resultado esperado:

```text
federated_watch_anime_join      10  10  PASS
federated_watch_region_join     19  19  PASS
mysql_animes_loaded             10  10  PASS
mysql_origin_regions_loaded      4   4  PASS
postgres_watch_models_loaded    19  19  PASS
```

## Validar Metabase pela API

Use a API apenas como validacao tecnica complementar, se necessario.

```bash
SESSION_ID="$(curl --connect-timeout 2 -fsSL \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"username":"admin@example.com","password":"metabase1"}' \
  http://localhost:3000/api/session | jq -r .id)"

curl --connect-timeout 2 -fsSL \
  -H 'Content-Type: application/json' \
  -H "X-Metabase-Session: ${SESSION_ID}" \
  -X POST \
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total_watch_models FROM postgres.public.watch_models"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Resultado esperado:

```json
[[19]]
```

## Validar dashboard criado

```bash
curl --connect-timeout 2 -fsSL \
  -H "X-Metabase-Session: ${SESSION_ID}" \
  http://localhost:3000/api/dashboard/1 | jq '.dashcards | length'
```

Resultado esperado:

```text
8
```
