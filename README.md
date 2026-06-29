# Visa Tech Test Lab

## Docs

A documentacao detalhada do lab esta no diretorio [docs](./docs/README.md).
Use o README principal como atalho rapido e os documentos abaixo para detalhes
operacionais.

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

# validando
SELECT * FROM shipments;

```

## Mysql cli

```bash
docker exec -it mysql_server mysql -u trino -p'visa@123' lab1visa

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(100),
  country VARCHAR(50)
);

INSERT INTO customers VALUES
(101, 'ACME Logistics', 'US'),
(102, 'North Supply', 'CA');

SELECT * FROM customers;
```

## Trino

```bash
docker exec -it trino trino

SHOW CATALOGS;

## Validations
SHOW SCHEMAS FROM postgres;
SHOW TABLES FROM postgres.public;
SELECT * FROM postgres.public.shipments;

## Check federation
SELECT
  s.shipment_id,
  s.status,
  s.origin,
  s.destination,
  c.customer_name,
  c.country
FROM postgres.public.shipments s
JOIN mysql.lab1visa.customers c
  ON s.customer_id = c.customer_id;
```

## Metabase

Ao rodar SQL nativo no Metabase contra o Trino, não coloque `;` no fim da query.
O Metabase envia a consulta via JDBC e o Trino pode retornar erro de sintaxe como
`mismatched input ';'`.

Use assim:

```sql
SELECT
  s.shipment_id,
  s.status,
  s.origin,
  s.destination,
  c.customer_name,
  c.country
FROM postgres.public.shipments s
JOIN mysql.lab1visa.customers c
  ON s.customer_id = c.customer_id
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

Conexao criada:

```text
name: Trino Federation
engine: starburst
host: trino
port: 8443
catalog: postgres
schema: public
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
