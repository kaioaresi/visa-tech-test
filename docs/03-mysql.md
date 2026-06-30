# MySQL

## Problema resolvido

MySQL representa uma segunda fonte relacional independente. No lab, ele fornece
dimensoes geograficas e uma base tematica de animes para enriquecer os modelos
de relogios armazenados no PostgreSQL.

## Papel na arquitetura

```text
Trino -> catalog mysql -> MySQL -> tabelas regions, animes e watch_anime_collections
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

Ele espera o banco responder e aplica as tabelas dimensionais:

```sql
CREATE TABLE regions (
  region_id INT PRIMARY KEY,
  country VARCHAR(80),
  region_name VARCHAR(80)
);

CREATE TABLE animes (
  anime_id INT PRIMARY KEY,
  anime_name VARCHAR(160) NOT NULL,
  studio_id INT NOT NULL,
  genre_id INT NOT NULL,
  release_year INT NOT NULL,
  popularity_score DECIMAL(4, 2) NOT NULL,
  age_rating VARCHAR(20) NOT NULL
);

CREATE TABLE watch_anime_collections (
  collection_id INT PRIMARY KEY,
  watch_id INT NOT NULL,
  anime_id INT NOT NULL,
  collection_name VARCHAR(160) NOT NULL
);
```

## Validacao direta

```bash
docker exec -it mysql_server mysql -u trino -p'visa@123' lab1visa
```

```sql
SELECT * FROM regions;
SELECT * FROM animes;
SELECT * FROM watch_anime_collections;
```

## Validacao via Trino

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT * FROM mysql.lab1visa.animes"
```
