# Visa Tech Test Lab

## Docs

A documentacao detalhada do lab esta no diretorio [docs](./docs/README.md).
Use o README principal como atalho rapido e os documentos abaixo para detalhes
operacionais.

![alt Arquitetura](./img/arc.png)

### Arquitetura e componentes

- [Indice da documentacao](./docs/README.md)
- [Visao geral da arquitetura](./docs/00-visao-geral-arquitetura.md)
- [Docker Compose](./docs/01-docker-compose.md)
- [PostgreSQL](./docs/02-postgres.md)
- [MySQL](./docs/03-mysql.md)
- [Trino](./docs/04-trino.md)
- [Keycloak](./docs/05-keycloak.md)
- [Metabase](./docs/06-metabase.md)
- [Testes e validacoes da solucao](./docs/12-testes-e-validacoes.md)

### Operacao

- [Inicializacao automatica](./docs/07-inicializacao-automatica.md)
- [Seguranca e autenticacao](./docs/08-seguranca-e-autenticacao.md)
- [Fluxos de acesso](./docs/09-fluxos-de-acesso.md)
- [Operacao e troubleshooting](./docs/10-operacao-e-troubleshooting.md)
- [Implementacao comando a comando](./docs/11-implementacao-comando-a-comando.md)

### Comandos

- [Comandos Docker Compose](./docs/comandos/docker-compose.md)
- [Validacoes](./docs/comandos/validacoes.md)
- [Testes](./docs/comandos/testes.md)
- [Reset do ambiente](./docs/comandos/reset-ambiente.md)

## Install CLI tools

| Aviso: essa config pode varia conforme seu SO, no meu caso estava executando no `ubuntu`

```bash
sudo apt update
sudo apt install mysql-client postgresql-client -y
```

## Postgress config

### Check connection
```bash
psql -h localhost -p 5432 -d lab1visa -U lab1
\l
```

### Create table

```bash
docker exec -it postgres_db psql -U trino -d lab1visa

# Dentro do container
CREATE TABLE watch_models (
  watch_id INT PRIMARY KEY,
  brand_name TEXT NOT NULL,
  model_name TEXT NOT NULL,
  horology_level TEXT NOT NULL,
  price_usd NUMERIC(12, 2) NOT NULL,
  origin_country TEXT NOT NULL
);

INSERT INTO watch_models VALUES
(1, 'Casio', 'F-91W', 'simple', 22.00, 'Japan'),
(2, 'Omega', 'Speedmaster Moonwatch Professional', 'haute_horlogerie', 8000.00, 'Switzerland');

# validando
SELECT * FROM watch_models;

```

## Mysql cli

```bash
docker exec -it mysql_server mysql -u trino -p'visa@123' lab1visa

CREATE TABLE regions (
  region_id INT PRIMARY KEY,
  country VARCHAR(80),
  region_name VARCHAR(80)
);

INSERT INTO regions VALUES
(1, 'Japan', 'Asia'),
(2, 'Switzerland', 'Europe');

SELECT * FROM regions;
```

## Trino

```bash
docker exec -it trino trino

SHOW CATALOGS;

## Validations
SHOW SCHEMAS FROM postgres;
SHOW TABLES FROM postgres.public;
SELECT * FROM postgres.public.watch_models;

## Check federation
SELECT
  w.brand_name,
  w.model_name,
  w.horology_level,
  w.price_usd,
  w.origin_country,
  r.region_name
FROM postgres.public.watch_models w
JOIN mysql.lab1visa.regions r
  ON w.origin_country = r.country;
```

## Metabase

Ao rodar SQL nativo no Metabase contra o Trino, não coloque `;` no fim da query.
O Metabase envia a consulta via JDBC e o Trino pode retornar erro de sintaxe como
`mismatched input ';'`.

Para a demo, execute manualmente esta query no Metabase usando a conexao
`Trino Federation`. Ela valida PostgreSQL, MySQL e o join federado em uma unica
saida com status `PASS` ou `FAIL`:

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

Se quiser mostrar as linhas enriquecidas do join federado com animes, execute
tambem:

```sql
SELECT
  w.brand_name,
  w.model_name,
  w.horology_level,
  w.price_usd,
  a.anime_name,
  g.genre_name,
  s.studio_name,
  c.collection_name
FROM postgres.public.watch_models w
JOIN mysql.lab1visa.watch_anime_collections c
  ON w.watch_id = c.watch_id
JOIN mysql.lab1visa.animes a
  ON c.anime_id = a.anime_id
JOIN mysql.lab1visa.anime_genres g
  ON a.genre_id = g.genre_id
JOIN mysql.lab1visa.anime_studios s
  ON a.studio_id = s.studio_id
ORDER BY w.price_usd DESC
```


## Up stack

```bash
docker compose up -d
```

O Compose executa automaticamente os servicos one-shot de inicializacao:

```text
trino-catalog-init: cria os catalogos postgres e mysql do Trino
postgres-init: cria/popula tabelas operacionais no PostgreSQL
mysql-init: cria/popula tabelas dimensionais no MySQL
metabase-init: cria o admin e cadastra a conexao Trino Federation
metabase-content-init: cria collection, cards e dashboard de validacao
keycloak-init: cria/atualiza o client OIDC trino e o usuario de teste
```

Esses servicos deixam o ambiente pronto para a apresentacao. Os testes de
validacao da demo ficam para execucao manual no Trino ou no Metabase, conforme
as queries acima, para demonstrar o funcionamento da federacao em tempo real.

Para reaplicar manualmente:

```bash
docker compose up --force-recreate trino-catalog-init postgres-init mysql-init metabase-init metabase-content-init keycloak-init
docker compose restart trino
```

## Metabase setup

O Metabase e configurado automaticamente pelo servico one-shot
`metabase-init`.

Credenciais locais:

```text
email: admin@example.com
password: metabase1
```

Conexoes criadas:

```text
name: Trino Federation
engine: starburst
host: trino
port: 8443
catalog: postgres
schema: public
user: metabase
ssl: true

name: Trino Anime Catalog
engine: starburst
host: trino
port: 8443
catalog: mysql
schema: lab1visa
user: metabase
ssl: true
```

## Trino SSO

O Trino usa OAuth2/OIDC nativo com Keycloak. O `oauth2-proxy` foi removido.

Acesse:

```text
https://localhost:8443/ui/
```

Como o certificado TLS e autoassinado para o lab, o navegador vai exibir um
aviso de seguranca na primeira visita.

Usuario de teste criado no Keycloak:

```text
username: trino-user
password: trino123
```

Client OIDC criado:

```text
client_id: trino
redirect_uri: https://localhost:8443/oauth2/callback
web_origin: https://localhost:8443
issuer: http://keycloak.localhost:8081/realms/master
```

O acesso HTTP do Trino em `http://localhost:8080` nao autentica usuarios; use
HTTPS na porta `8443`.

Para conexoes tecnicas, como o Metabase, o Trino tambem aceita password auth
sobre HTTPS:

```text
username: metabase
password: metabase1
```

## Metabase Auth

Esta imagem `metabase/metabase:latest` esta sem os recursos `sso_oidc` e
`sso_saml` habilitados. Por isso, Keycloak direto como SSO do Metabase nao e
suportado neste setup OSS atual.

O Metabase segue com login local criado pelo `metabase-init`, mas a conexao
dele com o Trino usa HTTPS e o service user `metabase`.

```text
email: admin@example.com
password: metabase1
```

Para aplicar a configuracao manualmente depois que o Keycloak estiver de pe:

```bash
docker compose up --force-recreate keycloak-init
```

## Clean up

```bash
docker compose down -v
```
