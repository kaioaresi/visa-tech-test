# Fluxos de Acesso

## Login humano no Trino

1. Usuario acessa:

```text
https://localhost:8443/ui/
```

2. Trino responde `303` para:

```text
http://keycloak.localhost:8081/realms/master/protocol/openid-connect/auth
```

3. Usuario autentica no Keycloak:

```text
username: trino-user
password: trino123
```

4. Keycloak retorna para:

```text
https://localhost:8443/oauth2/callback
```

5. Trino abre a Web UI autenticada.

## Login no Metabase

1. Usuario acessa:

```text
http://localhost:3000
```

2. Login local:

```text
email: admin@example.com
password: metabase1
```

3. Metabase usa a conexao `Trino Federation` para executar queries no Trino.

## Query Metabase para Trino

```text
Metabase
  -> HTTPS trino:8443
  -> user metabase/password auth
  -> catalog postgres/mysql
```

Query de exemplo:

```sql
SELECT
  w.brand_name,
  w.model_name,
  w.price_usd,
  w.origin_country,
  r.region_name
FROM postgres.public.watch_models w
JOIN mysql.lab1visa.regions r
  ON w.origin_country = r.country
```

Resultado esperado:

```text
Patek Philippe | Calatrava 6119R | 31610.00 | Switzerland | Europe
Audemars Piguet | Royal Oak Selfwinding | 28500.00 | Switzerland | Europe
```

## Reset completo

```bash
docker compose down -v
docker compose up -d
```

O ambiente recria:

```text
dados PostgreSQL
dados MySQL
catalogos Trino
client Keycloak
usuario Keycloak
admin Metabase
conexao Metabase -> Trino
```
