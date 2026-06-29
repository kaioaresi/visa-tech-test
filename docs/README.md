# Documentacao do Lab Visa Tech Test

Este diretorio documenta a stack local composta por PostgreSQL, MySQL, Trino,
Keycloak e Metabase, executada com Docker Compose.

## Ordem de leitura

1. [Visao geral da arquitetura](./00-visao-geral-arquitetura.md)
2. [Docker Compose](./01-docker-compose.md)
3. [PostgreSQL](./02-postgres.md)
4. [MySQL](./03-mysql.md)
5. [Trino](./04-trino.md)
6. [Keycloak](./05-keycloak.md)
7. [Metabase](./06-metabase.md)
8. [Inicializacao automatica](./07-inicializacao-automatica.md)
9. [Seguranca e autenticacao](./08-seguranca-e-autenticacao.md)
10. [Fluxos de acesso](./09-fluxos-de-acesso.md)
11. [Operacao e troubleshooting](./10-operacao-e-troubleshooting.md)
12. [Implementacao comando a comando](./11-implementacao-comando-a-comando.md)
13. [Testes e validacoes da solucao](./12-testes-e-validacoes.md)

## Comandos

- [Docker Compose](./comandos/docker-compose.md)
- [Validacoes](./comandos/validacoes.md)
- [Testes](./comandos/testes.md)
- [Reset do ambiente](./comandos/reset-ambiente.md)

## Acessos

```text
Trino UI: https://localhost:8443/ui/
Keycloak: http://keycloak.localhost:8081
Metabase: http://localhost:3000
PostgreSQL: localhost:5432
MySQL: localhost:3306
```

## Credenciais locais

```text
Keycloak admin:
  username: admin
  password: labvisa

Trino SSO:
  username: trino-user
  password: trino123

Metabase:
  email: admin@example.com
  password: metabase1

Trino service user para Metabase:
  username: metabase
  password: metabase1
```

## Resultado esperado

Depois de executar:

```bash
docker compose up -d
```

O ambiente deve:

- subir PostgreSQL e MySQL com dados de exemplo;
- criar catalogos do Trino para PostgreSQL e MySQL;
- configurar Keycloak como IdP OIDC do Trino;
- configurar o Trino com HTTPS, OAuth2 e password auth tecnico;
- inicializar o Metabase e cadastrar a conexao `Trino Federation`;
- criar a collection `Validation Lab` e o dashboard `Trino Federation Validation`;
- permitir login humano no Trino via Keycloak.
