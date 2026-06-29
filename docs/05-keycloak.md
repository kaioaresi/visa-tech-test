# Keycloak

## Problema resolvido

Keycloak centraliza a identidade para login humano no Trino. Ele atua como
provedor OIDC da arquitetura.

## Papel na arquitetura

```text
Trino Web UI -> redirect OIDC -> Keycloak -> callback Trino
```

## Configuracao no Compose

```text
image: quay.io/keycloak/keycloak:26.6
container_name: keycloak
command: start-dev
KC_BOOTSTRAP_ADMIN_USERNAME: admin
KC_BOOTSTRAP_ADMIN_PASSWORD: labvisa
port: 8081 -> 8080
```

## Client OIDC

Criado pelo `keycloak-init`:

```text
client_id: trino
client_secret: trino-client-secret
redirect_uri: https://localhost:8443/oauth2/callback
web_origin: https://localhost:8443
realm: master
```

## Usuario de teste

Criado pelo `keycloak-init`:

```text
username: trino-user
password: trino123
email: trino-user@example.com
```

## Script de inicializacao

Arquivo:

```text
scripts/init-keycloak-trino-client.sh
```

O script:

1. autentica no Keycloak com `kcadm.sh`;
2. busca o client `trino`;
3. cria ou atualiza o client;
4. busca o usuario `trino-user`;
5. cria ou atualiza o usuario;
6. redefine a senha do usuario como nao temporaria.

## Reaplicar configuracao

```bash
docker compose up --force-recreate keycloak-init
```

## Validar client

```bash
docker exec keycloak /opt/keycloak/bin/kcadm.sh config credentials \
  --server http://localhost:8080 \
  --realm master \
  --user admin \
  --password labvisa

docker exec keycloak /opt/keycloak/bin/kcadm.sh get clients \
  -r master \
  -q clientId=trino \
  --fields clientId,enabled,publicClient,redirectUris,webOrigins
```
