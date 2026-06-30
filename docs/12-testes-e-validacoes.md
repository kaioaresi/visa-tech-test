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

PostgreSQL recebe dados operacionais de relojoaria:

- `postgres.public.watch_models`: 19 modelos de relogios com marca, modelo,
  nivel de relojoaria, preco e pais de origem.

MySQL recebe dados dimensionais de pais/regiao:

- `mysql.lab1visa.regions`: paises de origem dos relogios agrupados por regiao.
- `mysql.lab1visa.animes`: 10 animes usados para colecoes tematicas.
- `mysql.lab1visa.anime_genres`: generos dos animes.
- `mysql.lab1visa.anime_studios`: estudios responsaveis pelos animes.
- `mysql.lab1visa.watch_anime_collections`: ponte entre modelos de relogio e
  animes.

Essas tabelas foram escolhidas para permitir uma consulta federada real:
modelos de relogio no PostgreSQL enriquecidos com dimensoes geograficas e
colecoes tematicas de anime no MySQL.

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
- `02-postgres-watch-models-count.sql`: valida 19 modelos no PostgreSQL.
- `03-mysql-regions-count.sql`: valida 4 regioes de origem no MySQL.
- `04-federated-watch-origin-regions.sql`: valida join federado relogio + regiao.
- `05-watch-level-summary.sql`: resume modelos por nivel de relojoaria.
- `06-watch-price-tiers.sql`: segmenta modelos por faixa de preco.
- `07-watch-origin-summary.sql`: consolida modelos por pais de origem.
- `08-brand-price-ranking.sql`: lista ranking de marcas/modelos por preco.
- `09-haute-horlogerie-models.sql`: lista modelos de alta relojoaria.
- `10-mysql-animes-count.sql`: valida 10 animes no MySQL.
- `11-federated-watch-anime-collections.sql`: valida join federado relogio +
  anime.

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
6. cria ou atualiza 8 perguntas;
7. atualiza o layout do dashboard com essas perguntas.

O setup do Metabase tambem cria a conexao `Trino Anime Catalog`, apontando para
`mysql.lab1visa`, para que as tabelas de animes aparecam no navegador visual do
Metabase.

O servico Docker Compose que executa esse script e:

```bash
docker compose up --force-recreate metabase-content-init
```

## Conteudo exibido no Metabase

O dashboard `Trino Federation Validation` contem:

- `Validation - Total Watch Models`
- `Validation - Watches by Horology Level`
- `Validation - Watches by Origin Region`
- `Validation - Watch Price Tiers`
- `Validation - Brand Price Ranking`
- `Validation - Haute Horlogerie Models`
- `Validation - Total Animes`
- `Validation - Watch Anime Collections`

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

Esse script e util para checagem tecnica antes da apresentacao. Na demo, execute
manualmente a validacao pelo Metabase para mostrar o fluxo completo
Metabase -> Trino -> PostgreSQL/MySQL.

No Metabase, acesse a conexao `Trino Federation`, crie uma pergunta de SQL
nativo e execute a query abaixo sem `;` no final:

```sql
WITH validation_checks AS (
  SELECT
    'postgres_watch_models_loaded' AS check_name,
    count(*) AS actual_value,
    19 AS expected_value
  FROM postgres.public.watch_models

  UNION ALL

  SELECT
    'mysql_origin_regions_loaded' AS check_name,
    count(*) AS actual_value,
    4 AS expected_value
  FROM mysql.lab1visa.regions

  UNION ALL

  SELECT
    'mysql_animes_loaded' AS check_name,
    count(*) AS actual_value,
    10 AS expected_value
  FROM mysql.lab1visa.animes

  UNION ALL

  SELECT
    'federated_watch_region_join' AS check_name,
    count(*) AS actual_value,
    19 AS expected_value
  FROM postgres.public.watch_models w
  JOIN mysql.lab1visa.regions r
    ON w.origin_country = r.country

  UNION ALL

  SELECT
    'federated_watch_anime_join' AS check_name,
    count(*) AS actual_value,
    10 AS expected_value
  FROM postgres.public.watch_models w
  JOIN mysql.lab1visa.watch_anime_collections c
    ON w.watch_id = c.watch_id
  JOIN mysql.lab1visa.animes a
    ON c.anime_id = a.anime_id
)
SELECT
  check_name,
  actual_value,
  expected_value,
  CASE
    WHEN actual_value = expected_value THEN 'PASS'
    ELSE 'FAIL'
  END AS status
FROM validation_checks
ORDER BY check_name
```

Resultado esperado:

```text
federated_watch_anime_join      10  10  PASS
federated_watch_region_join     19  19  PASS
mysql_animes_loaded             10  10  PASS
mysql_origin_regions_loaded      4   4  PASS
postgres_watch_models_loaded    19  19  PASS
```

Opcionalmente, valide uma query simples pelo Metabase via API:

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
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total_watch_models FROM postgres.public.watch_models"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Resultado esperado:

```json
[[19]]
```

## Resultado validado

Na execucao local, a suite retornou:

- catalogos: `mysql`, `postgres`, `system`;
- total de modelos de relogio: `18`;
- total de regioes de origem: `4`;
- join federado com 19 linhas;
- query Metabase -> Trino com `total_watch_models = 19`;
- dashboard Metabase com 8 cards ativos.
