# Visao Geral da Arquitetura

## Problema resolvido

Este lab demonstra uma arquitetura local para consulta federada e acesso
autenticado:

- PostgreSQL e MySQL funcionam como fontes relacionais independentes.
- Trino consulta as duas fontes por meio de catalogos JDBC.
- Keycloak centraliza identidade e autentica usuarios humanos no Trino.
- Metabase oferece interface BI e consulta o Trino usando uma credencial tecnica.

## Arquitetura logica

```text
Browser
  -> Trino HTTPS :8443
      -> Keycloak OIDC :8081
      -> PostgreSQL :5432
      -> MySQL :3306

Browser
  -> Metabase :3000
      -> Trino HTTPS :8443
          -> PostgreSQL
          -> MySQL
```

## Componentes

```text
postgres:
  Fonte de dados relacional com tabela shipments.

mysql_db:
  Fonte de dados relacional com tabela customers.

trino:
  Engine SQL federado. Junta dados de PostgreSQL e MySQL.

keycloak:
  Provedor de identidade OIDC para login humano no Trino.

metabase:
  Interface BI local. Usa login local e service user para consultar o Trino.
```

## Decisao de SSO

O `oauth2-proxy` foi removido. O Trino possui suporte nativo a OAuth2/OIDC, por
isso o melhor desenho para login humano e:

```text
Browser -> Trino HTTPS -> Keycloak
```

O Metabase OSS usado neste lab nao tem `sso_oidc` nem `sso_saml` habilitados.
Por isso ele nao usa Keycloak como login de usuario. Ele permanece com login
local, mas sua conexao com o Trino usa HTTPS e usuario tecnico.

## Fluxo de dados

1. `postgres-init` cria `postgres.public.shipments`.
2. `mysql-init` cria `mysql.lab1visa.customers`.
3. `trino-catalog-init` cria os catalogos `postgres` e `mysql`.
4. Usuarios acessam o Trino via `https://localhost:8443/ui/`.
5. Trino redireciona o login para o Keycloak.
6. Metabase consulta o Trino usando `metabase/metabase1`.

## Portas

```text
3000: Metabase
3306: MySQL
5432: PostgreSQL
8080: Trino HTTP interno/compatibilidade, sem login humano
8081: Keycloak HTTP local
8443: Trino HTTPS com OAuth2/OIDC
```
