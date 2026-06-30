# Inicializacao Automatica

## Objetivo

O ambiente deve ser reproduzivel com:

```bash
docker compose down -v
docker compose up -d
```

Mesmo apagando volumes, os dados, catalogos e configuracoes principais sao
recriados automaticamente.

## Servicos one-shot

```text
postgres-init:
  Popula PostgreSQL.

mysql-init:
  Popula MySQL.

trino-catalog-init:
  Cria arquivos de catalogo do Trino.

keycloak-init:
  Cria/atualiza client OIDC e usuario de teste.

metabase-init:
  Conclui setup inicial e cria/atualiza conexao Trino Federation.

metabase-content-init:
  Cria/atualiza collection, cards e dashboard de validacao.
```

## Ordem logica

```text
1. postgres e mysql_db sobem.
2. postgres-init e mysql-init aguardam healthcheck.
3. trino-catalog-init gera catalogos.
4. keycloak sobe.
5. keycloak-init cria client e usuario.
6. trino sobe com catalogos e autenticacao.
7. metabase sobe.
8. metabase-init configura admin e conexao com Trino.
9. metabase-content-init cria conteudo de validacao.
```

## Idempotencia

Os scripts podem ser reexecutados:

```bash
docker compose up --force-recreate postgres-init mysql-init trino-catalog-init keycloak-init metabase-init metabase-content-init
```

Comportamento esperado:

```text
PostgreSQL:
  DROP TABLE IF EXISTS watch_models e recria dados.

MySQL:
  DROP TABLE IF EXISTS regions e recria dados.

Trino catalog:
  Reescreve postgres.properties e mysql.properties.

Keycloak:
  Atualiza client/usuario se ja existirem.

Metabase:
  Atualiza conexao Trino Federation se ja existir.

Metabase content:
  Atualiza cards e layout do dashboard Trino Federation Validation.
```

## Scripts

```text
scripts/init-postgres.sh
scripts/init-mysql.sh
scripts/init-trino-catalogs.sh
scripts/init-keycloak-trino-client.sh
scripts/init-metabase.sh
scripts/init-metabase-content.sh
```

## Recriacao completa

```bash
docker compose down -v
docker compose up -d
docker compose ps
```

Depois disso, valide:

```bash
curl -k -I https://localhost:8443/ui/
```

O retorno esperado e `303` com `Location` apontando para o Keycloak.
