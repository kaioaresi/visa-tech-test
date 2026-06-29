# Operacao e Troubleshooting

## Ver status

```bash
docker compose ps
```

## Ver logs

```bash
docker compose logs -f trino
docker compose logs -f keycloak
docker compose logs -f metabase
```

## Trino redireciona para Keycloak

Validacao:

```bash
curl -k -I https://localhost:8443/ui/
```

Esperado:

```text
HTTP/2 303
Location: http://keycloak.localhost:8081/realms/master/protocol/openid-connect/auth...
```

## Erro de certificado no navegador

O certificado do Trino e autoassinado. No lab, aceite o aviso do navegador para
continuar.

Em producao, use um certificado confiavel.

## Erro 403 no Trino HTTP

Se rodar query contra:

```text
http://localhost:8080
```

Pode aparecer:

```text
Authentication over HTTP is not enabled
```

Use HTTPS:

```text
https://localhost:8443
```

## Metabase nao conecta no Trino

Verifique a conexao cadastrada:

```text
host: trino
port: 8443
engine: starburst
ssl: true
additional-options: SSLVerification=NONE
user: metabase
```

Reaplique:

```bash
docker compose up --force-recreate metabase-init
```

## Keycloak client errado

Reaplique:

```bash
docker compose up --force-recreate keycloak-init
```

Valide:

```bash
docker exec keycloak /opt/keycloak/bin/kcadm.sh get clients \
  -r master \
  -q clientId=trino \
  --fields clientId,redirectUris,webOrigins
```

## Trino nao sobe

Veja erro raiz:

```bash
docker compose logs trino
```

Pontos comuns:

```text
internal-communication.shared-secret ausente
certificado TLS ausente
Keycloak issuer inacessivel
catalogo com hostname errado
```

## Recriar tudo do zero

```bash
docker compose down -v
docker compose up -d
```
