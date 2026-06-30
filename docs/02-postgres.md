# PostgreSQL

## Problema resolvido

PostgreSQL representa a fonte operacional principal. No lab, ele armazena os
modelos de relogios usados nas consultas federadas pelo Trino.

## Papel na arquitetura

```text
Trino -> catalog postgres -> PostgreSQL -> tabela watch_models
```

## Configuracao no Compose

```text
image: postgres:17-alpine
container_name: postgres_db
POSTGRES_USER: trino
POSTGRES_PASSWORD: visa@123
POSTGRES_DB: lab1visa
port: 5432
volume: postgres_data
```

## Inicializacao automatica

O servico `postgres-init` usa a imagem `postgres:17-alpine` e executa:

```text
scripts/init-postgres.sh
```

Ele espera o banco responder e aplica a tabela principal:

```sql
CREATE TABLE watch_models (
  watch_id INT PRIMARY KEY,
  brand_name TEXT NOT NULL,
  model_name TEXT NOT NULL,
  horology_level TEXT NOT NULL,
  price_usd NUMERIC(12, 2) NOT NULL,
  origin_country TEXT NOT NULL
);
```

A massa de dados contem 19 modelos, cobrindo relogios simples, media relojoaria
e alta relojoaria.

## Validacao direta

```bash
docker exec -it postgres_db psql -U trino -d lab1visa
```

```sql
SELECT * FROM watch_models;
```

## Validacao via Trino

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT * FROM postgres.public.watch_models"
```
