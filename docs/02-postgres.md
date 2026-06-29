# PostgreSQL

## Problema resolvido

PostgreSQL representa uma fonte transacional relacional. No lab, ele fornece a
tabela de embarques usada em consultas federadas pelo Trino.

## Papel na arquitetura

```text
Trino -> catalog postgres -> PostgreSQL -> tabela shipments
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

Ele espera o banco responder e aplica:

```sql
DROP TABLE IF EXISTS shipments;

CREATE TABLE shipments (
  shipment_id INT PRIMARY KEY,
  customer_id INT,
  status TEXT,
  origin TEXT,
  destination TEXT
);

INSERT INTO shipments VALUES
(1, 101, 'IN_TRANSIT', 'BR', 'US'),
(2, 102, 'DELIVERED', 'BR', 'CA');
```

## Validacao direta

```bash
docker exec -it postgres_db psql -U trino -d lab1visa
```

```sql
SELECT * FROM shipments;
```

## Validacao via Trino

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT * FROM postgres.public.shipments"
```
