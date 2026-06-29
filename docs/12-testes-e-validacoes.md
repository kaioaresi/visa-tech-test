# Testes e Validacoes da Solucao

Este documento descreve a massa de dados, as consultas de validacao e o
provisionamento de conteudo usado para demonstrar a federacao PostgreSQL +
MySQL via Trino e a visualizacao pelo Metabase.

## Problema que os testes resolvem

A arquitetura precisa provar tres pontos:

- PostgreSQL e MySQL sobem com dados consistentes apos recriar o ambiente.
- Trino consegue consultar cada catalogo isolado e fazer join federado entre
  eles.
- Metabase consegue consultar o Trino e exibir perguntas/dashboards baseados
  nessas consultas.

## Massa de dados

PostgreSQL recebe dados operacionais de logistica:

- `postgres.public.shipments`: 20 remessas com origem, destino, status, datas e
  valor.
- `postgres.public.shipment_events`: eventos de rastreio e excecoes por remessa.
- `postgres.public.delivery_sla`: SLA esperado por rota.

MySQL recebe dados dimensionais de cliente:

- `mysql.lab1visa.customers`: 10 clientes.
- `mysql.lab1visa.customer_segments`: segmentos comerciais.
- `mysql.lab1visa.regions`: regioes e continentes.

Essas tabelas foram escolhidas para permitir uma consulta federada real:
fatos operacionais no PostgreSQL enriquecidos com dimensoes comerciais no MySQL.

## Implementacao

Os dados sao recriados por scripts idempotentes:

```bash
scripts/init-postgres.sh
scripts/init-mysql.sh
```

Eles sao executados automaticamente pelos servicos:

```text
postgres-init
mysql-init
```

As queries de validacao ficam em:

```text
queries/
```

O executor principal e:

```bash
./scripts/validate-trino.sh
```

Ele percorre todos os arquivos `queries/*.sql` e executa cada consulta no Trino
com o usuario tecnico `metabase`.

## Queries criadas

- `01-show-catalogs.sql`: valida catalogos `mysql`, `postgres` e `system`.
- `02-postgres-shipments-count.sql`: valida 20 remessas no PostgreSQL.
- `03-mysql-customers-count.sql`: valida 10 clientes no MySQL.
- `04-federated-shipment-details.sql`: valida join federado shipment + customer.
- `05-shipment-status-summary.sql`: resume quantidade e valor por status.
- `06-sla-performance.sql`: mede entregas dentro/fora do SLA por rota.
- `07-country-volume-summary.sql`: consolida volume e valor por pais/regiao.
- `08-segment-performance.sql`: mede performance por segmento de cliente.
- `09-open-exceptions.sql`: lista remessas em atraso ou em transito.

## Metabase

O conteudo de validacao do Metabase e criado por:

```bash
scripts/init-metabase-content.sh
```

Esse script:

1. espera o Metabase responder;
2. autentica com o admin local;
3. localiza a conexao `Trino Federation`;
4. cria ou reutiliza a collection `Validation Lab`;
5. cria ou reutiliza o dashboard `Trino Federation Validation`;
6. cria ou atualiza 6 perguntas;
7. atualiza o layout do dashboard com essas perguntas.

O servico Docker Compose que executa esse script e:

```bash
docker compose up --force-recreate metabase-content-init
```

## Conteudo exibido no Metabase

O dashboard `Trino Federation Validation` contem:

- `Validation - Total Shipments`
- `Validation - Shipments by Status`
- `Validation - Shipments by Country`
- `Validation - SLA Performance`
- `Validation - Segment Performance`
- `Validation - Open Exceptions`

Todos os cards ficam na collection `Validation Lab`.

## Como executar

Suba ou recrie a stack:

```bash
docker compose up -d
```

Reaplique os dados e o conteudo de validacao:

```bash
docker compose up --force-recreate postgres-init mysql-init metabase-content-init
```

Execute a suite Trino:

```bash
./scripts/validate-trino.sh
```

Valide uma query pelo Metabase:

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
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total_shipments FROM postgres.public.shipments"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Resultado esperado:

```json
[[20]]
```

## Resultado validado

Na execucao local, a suite retornou:

- catalogos: `mysql`, `postgres`, `system`;
- total de remessas: `20`;
- total de clientes: `10`;
- join federado com 20 linhas;
- query Metabase -> Trino com `total_shipments = 20`;
- dashboard Metabase com 6 cards ativos.
