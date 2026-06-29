# Trino

## Problema resolvido

Trino e o engine SQL federado da arquitetura. Ele permite consultar PostgreSQL e
MySQL com uma unica interface SQL, sem mover os dados para um data warehouse.

## Papel na arquitetura

```text
Usuario humano -> Trino HTTPS/OIDC -> Keycloak
Metabase -> Trino HTTPS/PASSWORD
Trino -> PostgreSQL
Trino -> MySQL
```

## Arquivos principais

```text
trino/etc/config.properties
trino/etc/password-authenticator.properties
trino/etc/password.db
trino/certs/trino.pem
trino/catalog/postgres.properties
trino/catalog/mysql.properties
```

## Configuracao de servidor

Arquivo:

```text
trino/etc/config.properties
```

Pontos importantes:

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

## Autenticacao

O Trino usa dois tipos de autenticacao:

```text
oauth2:
  Login humano no Web UI via Keycloak.

PASSWORD:
  Service user tecnico usado pelo Metabase.
```

## Certificado TLS

O lab usa certificado autoassinado:

```text
trino/certs/trino.crt
trino/certs/trino.key
trino/certs/trino.pem
```

O navegador exibira aviso de certificado na primeira visita a:

```text
https://localhost:8443/ui/
```

## Catalogos

PostgreSQL:

```properties
connector.name=postgresql
connection-url=jdbc:postgresql://postgres:5432/lab1visa
connection-user=trino
connection-password=visa@123
```

MySQL:

```properties
connector.name=mysql
connection-url=jdbc:mysql://mysql_db:3306
connection-user=trino
connection-password=visa@123
```

## Query federada

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT s.shipment_id, s.status, c.customer_name FROM postgres.public.shipments s JOIN mysql.lab1visa.customers c ON s.customer_id = c.customer_id"
```

Resultado esperado:

```text
"1","IN_TRANSIT","ACME Logistics"
"2","DELIVERED","North Supply"
```
