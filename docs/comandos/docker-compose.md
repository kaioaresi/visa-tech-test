# Comandos Docker Compose

## Subir stack

```bash
docker compose up -d
```

## Acompanhar logs

```bash
docker compose logs -f
```

Por servico:

```bash
docker compose logs -f trino
docker compose logs -f keycloak
docker compose logs -f metabase
docker compose logs -f postgres
docker compose logs -f mysql_db
```

## Ver status

```bash
docker compose ps
```

## Recriar um servico

```bash
docker compose up -d --force-recreate trino
```

## Reexecutar init scripts

```bash
docker compose up --force-recreate postgres-init
docker compose up --force-recreate mysql-init
docker compose up --force-recreate trino-catalog-init
docker compose up --force-recreate keycloak-init
docker compose up --force-recreate metabase-init
```

## Remover containers orfaos

```bash
docker compose up -d --remove-orphans
```

## Parar ambiente

```bash
docker compose down
```

## Apagar ambiente e volumes

```bash
docker compose down -v
```
