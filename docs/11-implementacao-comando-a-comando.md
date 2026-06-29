# Implementacao Comando a Comando

Este documento descreve como a stack foi implementada, em ordem logica. Ele nao
e um script unico; e um registro operacional das etapas para reconstruir a
arquitetura.

## 1. Criar estrutura de diretorios

```bash
mkdir -p scripts
mkdir -p trino/catalog
mkdir -p trino/etc
mkdir -p trino/certs
mkdir -p metabase/provisioning
```

## 2. Definir bancos no Compose

PostgreSQL:

```yaml
postgres:
  image: postgres:17-alpine
  container_name: postgres_db
  restart: always
  environment:
    POSTGRES_USER: trino
    POSTGRES_PASSWORD: "visa@123"
    POSTGRES_DB: lab1visa
  ports:
    - "5432:5432"
  volumes:
    - postgres_data:/var/lib/postgresql/data
  healthcheck:
    test: ["CMD-SHELL", "pg_isready -U trino -d lab1visa"]
```

MySQL:

```yaml
mysql_db:
  image: mysql:8.0
  container_name: mysql_server
  restart: always
  environment:
    MYSQL_USER: trino
    MYSQL_PASSWORD: "visa@123"
    MYSQL_ROOT_PASSWORD: admin123
    MYSQL_DATABASE: lab1visa
  ports:
    - "3306:3306"
```

## 3. Criar init do PostgreSQL

Arquivo:

```text
scripts/init-postgres.sh
```

Comando executado pelo container `postgres-init`:

```bash
psql -h "${POSTGRES_HOST}" -p "${POSTGRES_PORT}" -U "${POSTGRES_USER}" -d "${POSTGRES_DB}"
```

SQL aplicado:

```sql
DROP TABLE IF EXISTS shipments;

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
```

## 4. Criar init do MySQL

Arquivo:

```text
scripts/init-mysql.sh
```

Comando executado pelo container `mysql-init`:

```bash
mysql -h "${MYSQL_HOST}" -P "${MYSQL_PORT}" -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}"
```

SQL aplicado:

```sql
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(100),
  country VARCHAR(50)
);

INSERT INTO customers VALUES
(101, 'ACME Logistics', 'US'),
(102, 'North Supply', 'CA');
```

## 5. Criar catalogos do Trino

Arquivo:

```text
scripts/init-trino-catalogs.sh
```

Catalogo PostgreSQL:

```properties
connector.name=postgresql
connection-url=jdbc:postgresql://postgres:5432/lab1visa
connection-user=trino
connection-password=visa@123
```

Catalogo MySQL:

```properties
connector.name=mysql
connection-url=jdbc:mysql://mysql_db:3306
connection-user=trino
connection-password=visa@123
```

## 6. Gerar certificado local do Trino

```bash
openssl req -x509 \
  -newkey rsa:2048 \
  -sha256 \
  -days 365 \
  -nodes \
  -keyout trino/certs/trino.key \
  -out trino/certs/trino.crt \
  -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1,DNS:trino"

cat trino/certs/trino.key trino/certs/trino.crt > trino/certs/trino.pem
```

## 7. Configurar Trino

Arquivo:

```text
trino/etc/config.properties
```

Configuracao aplicada:

```properties
coordinator=true
node-scheduler.include-coordinator=true
discovery.uri=http://localhost:8080
catalog.management=${ENV:CATALOG_MANAGEMENT}
internal-communication.shared-secret=visa-tech-test-internal-shared-secret-change-me

http-server.authentication.type=oauth2,PASSWORD
http-server.https.enabled=true
http-server.https.port=8443
http-server.https.keystore.path=/etc/trino/certs/trino.pem

web-ui.authentication.type=oauth2
http-server.authentication.oauth2.issuer=http://keycloak.localhost:8081/realms/master
http-server.authentication.oauth2.client-id=trino
http-server.authentication.oauth2.client-secret=trino-client-secret
http-server.authentication.oauth2.scopes=openid,profile,email
http-server.authentication.oauth2.principal-field=preferred_username
```

## 8. Configurar password auth tecnico do Trino

Arquivo:

```text
trino/etc/password-authenticator.properties
```

```properties
password-authenticator.name=file
file.password-file=/etc/trino/password.db
```

Arquivo:

```text
trino/etc/password.db
```

Formato:

```text
metabase:<hash-bcrypt>
```

O hash foi gerado para a senha:

```text
metabase1
```

## 9. Configurar Keycloak

Arquivo:

```text
scripts/init-keycloak-trino-client.sh
```

Autenticacao administrativa:

```bash
/opt/keycloak/bin/kcadm.sh config credentials \
  --server "${KEYCLOAK_URL}" \
  --realm master \
  --user "${KEYCLOAK_ADMIN_USER}" \
  --password "${KEYCLOAK_ADMIN_PASSWORD}"
```

Criacao/atualizacao do client:

```bash
/opt/keycloak/bin/kcadm.sh create clients -r master \
  -s "clientId=trino" \
  -s enabled=true \
  -s publicClient=false \
  -s "secret=trino-client-secret" \
  -s standardFlowEnabled=true \
  -s 'redirectUris=["https://localhost:8443/oauth2/callback"]' \
  -s 'webOrigins=["https://localhost:8443"]'
```

Criacao/atualizacao do usuario:

```bash
/opt/keycloak/bin/kcadm.sh create users -r master \
  -s "username=trino-user" \
  -s enabled=true \
  -s emailVerified=true \
  -s "email=trino-user@example.com"

/opt/keycloak/bin/kcadm.sh set-password -r master \
  --userid "<user-id>" \
  --new-password "trino123" \
  --temporary=false
```

## 10. Remover oauth2-proxy

O servico `oauth2-proxy` foi removido do Compose porque o Trino passou a usar
OAuth2 nativo.

Limpeza aplicada:

```bash
docker compose up -d --remove-orphans
```

## 11. Configurar Metabase

Arquivo:

```text
scripts/init-metabase.sh
```

Passos executados:

```bash
curl -fsSL http://metabase:3000/api/session/properties
curl -fsSL -X POST http://metabase:3000/api/setup
curl -fsSL -X POST http://metabase:3000/api/session
curl -fsSL -X POST http://metabase:3000/api/database
```

Conexao criada:

```json
{
  "name": "Trino Federation",
  "engine": "starburst",
  "details": {
    "host": "trino",
    "port": 8443,
    "catalog": "postgres",
    "schema": "public",
    "user": "metabase",
    "password": "metabase1",
    "ssl": true,
    "additional-options": "SSLVerification=NONE"
  }
}
```

## 12. Subir stack

```bash
docker compose up -d
```

## 13. Validar Trino SSO

```bash
curl -k -I https://localhost:8443/ui/
```

Esperado:

```text
HTTP/2 303
Location: http://keycloak.localhost:8081/realms/master/protocol/openid-connect/auth...
```

## 14. Validar query federada

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT s.shipment_id, s.status, c.customer_name FROM postgres.public.shipments s JOIN mysql.lab1visa.customers c ON s.customer_id = c.customer_id"
```

Esperado:

```text
"1","IN_TRANSIT","ACME Logistics"
"2","DELIVERED","North Supply"
```

## 15. Validar Metabase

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
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total FROM postgres.public.shipments"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Esperado:

```json
[[20]]
```
