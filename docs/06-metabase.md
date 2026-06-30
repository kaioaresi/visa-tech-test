# Metabase

## Problema resolvido

Metabase fornece uma camada BI local para explorar os dados federados pelo
Trino, sem acessar diretamente PostgreSQL e MySQL.

## Papel na arquitetura

```text
Usuario -> Metabase -> Trino HTTPS -> PostgreSQL/MySQL
```

## Autenticacao do Metabase

O Metabase usado no lab e a imagem `metabase/metabase:latest`. Nesta imagem,
os recursos `sso_oidc` e `sso_saml` nao estao habilitados. Por isso, Keycloak
nao e usado como login do Metabase.

Login local criado pelo init:

```text
email: admin@example.com
password: metabase1
```

## Conexao com Trino

O Metabase usa service user tecnico no Trino:

```text
database name: Trino Federation
engine: starburst
host: trino
port: 8443
catalog: postgres
schema: public
user: metabase
password: metabase1
ssl: true
additional-options: SSLVerification=NONE

database name: Trino Anime Catalog
engine: starburst
host: trino
port: 8443
catalog: mysql
schema: lab1visa
user: metabase
password: metabase1
ssl: true
additional-options: SSLVerification=NONE
```

`SSLVerification=NONE` e usado porque o certificado do Trino e autoassinado no
lab.

A conexao `Trino Federation` fica como conexao principal para as queries
federadas da demo. A conexao `Trino Anime Catalog` permite navegar visualmente
pelas tabelas MySQL no Metabase, incluindo `animes`, `anime_genres`,
`anime_studios` e `watch_anime_collections`.

## Inicializacao automatica

Arquivo:

```text
scripts/init-metabase.sh
scripts/init-metabase-content.sh
```

`scripts/init-metabase.sh`:

1. espera o Metabase responder em `/api/session/properties`;
2. executa `/api/setup` se o wizard ainda nao foi concluido;
3. autentica o admin em `/api/session`;
4. busca uma conexao existente chamada `Trino Federation`;
5. cria ou atualiza a conexao com o Trino.

`scripts/init-metabase-content.sh`:

1. autentica com o admin local;
2. localiza a conexao `Trino Federation`;
3. cria ou reutiliza a collection `Validation Lab`;
4. cria ou reutiliza o dashboard `Trino Federation Validation`;
5. cria ou atualiza os cards de validacao;
6. atualiza o layout do dashboard.

## Reaplicar configuracao

```bash
docker compose up --force-recreate metabase-init metabase-content-init
```

## Validar query pela API

```bash
SESSION_ID="$(curl --connect-timeout 2 -fsSL \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"username":"admin@example.com","password":"metabase1"}' \
  http://localhost:3000/api/session | jq -r .id)"

curl --connect-timeout 2 -fsSL \
  -H 'Content-Type: application/json' \
  -H "X-Metabase-Session: ${SESSION_ID}" \
  -X POST \
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total FROM postgres.public.watch_models"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Resultado esperado:

```json
[[19]]
```
