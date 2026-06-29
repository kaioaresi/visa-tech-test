# Docker Compose

## Papel na arquitetura

Docker Compose orquestra a stack local. Ele define containers persistentes,
containers one-shot de inicializacao, volumes e dependencias entre servicos.

## Servicos persistentes

```text
postgres:
  Banco PostgreSQL 17 Alpine.

mysql_db:
  Banco MySQL 8.0.

trino:
  Coordinator Trino 482 em modo single-node.

keycloak:
  Keycloak 26.6 em modo start-dev.

metabase:
  Metabase latest com banco local em volume Docker.
```

## Servicos one-shot

```text
postgres-init:
  Cria/popula a tabela shipments.

mysql-init:
  Cria/popula a tabela customers.

trino-catalog-init:
  Gera os arquivos de catalogo do Trino.

keycloak-init:
  Cria/atualiza client OIDC trino e usuario trino-user.

metabase-init:
  Executa setup inicial do Metabase e cadastra conexao Trino Federation.
```

## Volumes

```text
postgres_data:
  Dados persistentes do PostgreSQL.

mysql_data:
  Dados persistentes do MySQL.

metabase_data:
  Banco local do Metabase.
```

## Dependencias principais

```text
postgres-init depende de postgres healthy.
mysql-init depende de mysql_db healthy.
trino depende de keycloak-init, trino-catalog-init, postgres-init e mysql-init.
metabase depende de trino iniciado.
metabase-init depende de metabase e trino iniciados.
```

## Subir ambiente

```bash
docker compose up -d
```

## Reaplicar init scripts

```bash
docker compose up --force-recreate trino-catalog-init postgres-init mysql-init keycloak-init metabase-init
```

## Remover tudo

```bash
docker compose down -v
```

Esse comando remove os containers e volumes. Ao subir novamente, os scripts init
recriam dados, catalogos, client OIDC, usuario do Keycloak e conexao do Metabase.
