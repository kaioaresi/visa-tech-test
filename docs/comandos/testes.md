# Comandos de Teste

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

## Validar Metabase pela API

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
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total_shipments FROM postgres.public.shipments"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Resultado esperado:

```json
[[20]]
```

## Validar dashboard criado

```bash
curl --connect-timeout 2 -fsSL \
  -H "X-Metabase-Session: ${SESSION_ID}" \
  http://localhost:3000/api/dashboard/1 | jq '.dashcards | length'
```

Resultado esperado:

```text
6
```
