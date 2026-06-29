# MySQL

## Problema resolvido

MySQL representa uma segunda fonte relacional independente. Ele permite validar
o valor do Trino como engine federado, juntando dados entre bancos diferentes.

## Papel na arquitetura

```text
Trino -> catalog mysql -> MySQL -> tabela customers
```

## Configuracao no Compose

```text
image: mysql:8.0
container_name: mysql_server
MYSQL_USER: trino
MYSQL_PASSWORD: visa@123
MYSQL_ROOT_PASSWORD: admin123
MYSQL_DATABASE: lab1visa
port: 3306
volume: mysql_data
```

## Inicializacao automatica

O servico `mysql-init` executa:

```text
scripts/init-mysql.sh
```

Ele espera o banco responder e aplica:

```sql
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(100),
  country VARCHAR(50)
);

INSERT INTO customers VALUES
(101, 'ACME Logistics', 'US'),
(102, 'North Supply', 'CA');
```

## Validacao direta

```bash
docker exec -it mysql_server mysql -u trino -p'visa@123' lab1visa
```

```sql
SELECT * FROM customers;
```

## Validacao via Trino

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT * FROM mysql.lab1visa.customers"
```
