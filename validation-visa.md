# Definition of Done - Visa Tech Test

Data da revisao: 2026-06-30

Este documento consolida o Definition of Done do projeto a partir do case
`pdf/tecnical-case-visa.md` e registra o que ja foi implementado, o que esta
documentado e o que ainda precisa ser validado ou finalizado.

Legenda:

- [x] Realizado ou presente no repositorio.
- [ ] Pendente.
- [ ] Parcial ou depende de validacao em runtime.

## Definition of Done

O projeto sera considerado concluido quando todos os itens obrigatorios abaixo
estiverem implementados, documentados e validados em execucao local.

### 1. Ambiente Docker Compose

- [x] O projeto possui um arquivo `compose.yaml` na raiz.
- [x] O Compose define os servicos principais do lab: PostgreSQL, MySQL, Trino,
  Metabase e Keycloak.
- [x] O Compose define servicos one-shot de inicializacao para bancos, catalogos,
  Metabase, conteudo do Metabase e Keycloak.
- [x] O Compose configura volumes persistentes para PostgreSQL, MySQL e Metabase.
- [x] O Compose configura portas locais para acesso aos servicos:
  - Metabase: `3000`
  - MySQL: `3306`
  - PostgreSQL: `5432`
  - Trino HTTP: `8080`
  - Keycloak: `8081`
  - Trino HTTPS/OIDC: `8443`
- [x] PostgreSQL e MySQL possuem healthchecks antes da inicializacao dos dados.
- [~] `docker compose up -d` foi executado em 2026-06-30. Os servicos principais
  subiram, mas o job `metabase-content-init` terminou com `Exited (22)` ao
  atualizar o layout do dashboard.
- [x] `docker compose config --quiet` foi validado em 2026-06-30 sem erros.

### 2. SQL Federation Engine

- [x] O Trino foi escolhido como engine SQL federado.
- [x] O Trino esta configurado como coordinator single-node para o lab.
- [x] Existem catalogos Trino para PostgreSQL e MySQL:
  - `trino/catalog/postgres.properties`
  - `trino/catalog/mysql.properties`
- [x] O catalogo PostgreSQL usa o connector `postgresql`.
- [x] O catalogo MySQL usa o connector `mysql`.
- [x] O projeto inclui script para criar/recriar catalogos:
  `scripts/init-trino-catalogs.sh`.
- [x] O projeto inclui script de validacao SQL:
  `scripts/validate-trino.sh`.
- [x] As queries federadas foram executadas em runtime em 2026-06-30 via
  `./scripts/validate-trino.sh`, com resultado end-to-end concluido.

### 3. Fontes de Dados

- [x] PostgreSQL implementa a fonte operacional principal.
- [x] MySQL implementa a fonte dimensional/comercial.
- [x] O projeto possui scripts idempotentes de carga:
  - `scripts/init-postgres.sh`
  - `scripts/init-mysql.sh`
- [x] A documentacao informa a massa esperada:
  - 19 modelos de relogios no PostgreSQL.
  - 4 regioes de origem no MySQL.
  - 10 animes no MySQL.
  - 10 associacoes federadas entre relogios e animes.
- [x] A solucao atende ao requisito minimo do case de pelo menos duas fontes de
  dados conectadas ao engine federado.
- [x] O PDF original exige pelo menos duas fontes de dados conectadas ao engine
  federado; PostgreSQL e MySQL atendem esse requisito obrigatorio.
- [x] Uma terceira fonte equivalente ao DB3 do diagrama original fica apenas
  como melhoria opcional de alinhamento visual com o desenho do case, nao como
  pendencia obrigatoria.

### 4. Consultas e Federacao

- [x] O diretorio `queries/` contem consultas de validacao.
- [x] Ha consulta para listar catalogos: `queries/01-show-catalogs.sql`.
- [x] Ha consulta isolada no PostgreSQL:
  `queries/02-postgres-watch-models-count.sql`.
- [x] Ha consulta isolada no MySQL:
  `queries/03-mysql-regions-count.sql`.
- [x] Ha consulta federada com join PostgreSQL + MySQL:
  `queries/04-federated-watch-origin-regions.sql`.
- [x] Existem consultas adicionais para analise de nivel de relojoaria, faixas
  de preco, pais de origem, ranking de marcas e alta relojoaria.
- [x] Existem consultas adicionais para validar a base de animes e o join
  federado relogio + anime:
  - `queries/10-mysql-animes-count.sql`
  - `queries/11-federated-watch-anime-collections.sql`
- [x] A execucao completa de `./scripts/validate-trino.sh` foi validada em
  2026-06-30. O script concluiu com `Trino validation completed`.

### 5. UI, API ou Camada de Consumo

- [x] Metabase foi incluido como camada de consumo/BI.
- [x] Metabase e provisionado automaticamente pelo servico `metabase-init`.
- [x] Metabase cria conexao adicional `Trino Anime Catalog` para navegar as
  tabelas MySQL de animes.
- [~] O projeto cria parte do conteudo de validacao no Metabase pelo script
  `scripts/init-metabase-content.sh`, mas em runtime o job terminou com
  `Exited (22)` ao chamar `PUT /api/dashboard/3/cards`, que retornou 404.
- [x] A documentacao lista dashboard e cards esperados:
  - `Trino Federation Validation`
  - `Validation - Total Watch Models`
  - `Validation - Watches by Horology Level`
  - `Validation - Watches by Origin Region`
  - `Validation - Watch Price Tiers`
  - `Validation - Brand Price Ranking`
  - `Validation - Haute Horlogerie Models`
  - `Validation - Total Animes`
  - `Validation - Watch Anime Collections`
- [~] O Metabase respondeu `{"status":"ok"}` em `http://localhost:3000/api/health`,
  mas o dashboard/cards ainda precisam ser revalidados apos corrigir o job
  `metabase-content-init`.

### 6. SSO e Autenticacao

- [x] Keycloak foi incluido como provedor OIDC local.
- [x] Trino esta configurado com OAuth2/OIDC nativo para a Web UI.
- [x] Trino HTTPS esta configurado na porta `8443`.
- [x] O script `scripts/init-keycloak-trino-client.sh` cria/atualiza client OIDC
  e usuario de teste.
- [x] Usuario humano de teste documentado:
  - username: `trino-user`
  - password: `trino123`
- [x] Metabase usa usuario tecnico no Trino com password auth sobre HTTPS.
- [x] A limitacao de SSO no Metabase OSS esta documentada.
- [~] O Trino Web UI em `https://localhost:8443/ui/` respondeu com HTTP 303 para
  o endpoint OIDC do Keycloak, mas o login manual completo
  Browser -> Trino -> Keycloak -> Trino ainda precisa ser testado.

### 7. Seguranca, Politicas e Auditoria

- [x] O lab separa login humano no Trino via OIDC e acesso tecnico do Metabase.
- [x] A documentacao registra pontos que mudariam em producao, incluindo
  certificados validos, remocao de segredos hardcoded e politicas de acesso.
- [ ] Apache Ranger nao foi implementado.
- [ ] Sincronizacao de politicas Ranger -> Trino nao foi implementada.
- [ ] Elasticsearch como sink de auditoria nao foi implementado.
- [ ] Pipeline de audit logs para Elasticsearch nao foi implementado.
- [ ] Politicas granulares de acesso no Trino ainda nao foram implementadas.

### 8. Documentacao

- [x] `README.md` existe na raiz.
- [x] Existe indice detalhado em `docs/README.md`.
- [x] A arquitetura esta documentada em `docs/00-visao-geral-arquitetura.md`.
- [x] Docker Compose esta documentado em `docs/01-docker-compose.md`.
- [x] PostgreSQL esta documentado em `docs/02-postgres.md`.
- [x] MySQL esta documentado em `docs/03-mysql.md`.
- [x] Trino esta documentado em `docs/04-trino.md`.
- [x] Keycloak esta documentado em `docs/05-keycloak.md`.
- [x] Metabase esta documentado em `docs/06-metabase.md`.
- [x] Inicializacao automatica esta documentada em
  `docs/07-inicializacao-automatica.md`.
- [x] Seguranca e autenticacao estao documentadas em
  `docs/08-seguranca-e-autenticacao.md`.
- [x] Fluxos de acesso estao documentados em `docs/09-fluxos-de-acesso.md`.
- [x] Operacao e troubleshooting estao documentados em
  `docs/10-operacao-e-troubleshooting.md`.
- [x] Implementacao comando a comando esta documentada em
  `docs/11-implementacao-comando-a-comando.md`.
- [x] Testes e validacoes estao documentados em
  `docs/12-testes-e-validacoes.md`.
- [x] Ha documentos especificos de comandos em `docs/comandos/`.
- [ ] Diagrama visual proprio do projeto nao foi identificado no repositorio.
  Existe arquitetura textual, mas um diagrama adicional pode melhorar a entrega.

### 9. Organizacao e Entrega

- [x] Estrutura do projeto esta organizada por responsabilidades:
  - `compose.yaml`
  - `scripts/`
  - `trino/`
  - `queries/`
  - `docs/`
  - `metabase/`
  - `pdf/`
- [x] Configuracoes YAML, SQL, connector configs e scripts estao versionaveis no
  repositorio.
- [ ] Confirmar que o repositorio final sera publico no GitHub, conforme exigido
  pelo case.
- [ ] Confirmar que todos os materiais finais foram commitados de forma limpa.
- [ ] Revisar se arquivos sensiveis ou segredos de lab devem permanecer no
  repositorio publico ou ser movidos para `.env.example`.

## Checklist de Validacao Final

Antes de enviar o case, executar em uma maquina com Docker:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
./scripts/validate-trino.sh
```

Validar acessos manuais:

- [x] Metabase respondeu healthcheck em `http://localhost:3000/api/health`.
- [~] Login Metabase com `admin@example.com` / `metabase1` foi provisionado pelo
  job `metabase-init`, mas ainda precisa ser revalidado manualmente.
- [~] Dashboard `Trino Federation Validation` foi parcialmente criado, mas o job
  `metabase-content-init` falhou ao atualizar o layout.
- [x] Trino Web UI respondeu em `https://localhost:8443/ui/` com redirect OIDC.
- [~] Login OIDC no Trino redireciona para Keycloak, mas o retorno autenticado
  ainda precisa de teste manual em browser.
- [x] Query isolada em PostgreSQL retorna dados.
- [x] Query isolada em MySQL retorna dados.
- [x] Query federada PostgreSQL + MySQL retorna dados.
- [ ] Logs dos containers nao mostram erros criticos apos a inicializacao.

## Pendencias Priorizadas

1. Corrigir o job `metabase-content-init`, que criou parte do conteudo mas
   falhou com HTTP 404 ao atualizar o layout do dashboard.
2. Validar manualmente o dashboard do Metabase apos a correcao do job de
   conteudo.
3. Criar um diagrama visual da arquitetura implementada, destacando que Ranger e
   Elasticsearch nao fazem parte do escopo implementado.
4. Decidir se Ranger e Elasticsearch ficarao explicitamente fora de escopo ou se
   serao implementados como bonus arquitetural.
5. Remover ou externalizar segredos hardcoded antes de publicar o repositorio,
   caso a entrega publica exija higiene maior de credenciais.
6. Confirmar publicacao em repositorio GitHub publico e estado limpo de commits.

## Status Geral

Status atual: parcialmente concluido.

A implementacao obrigatoria principal esta bem coberta no repositorio: Docker
Compose, Trino, duas fontes federadas, Keycloak/OIDC, scripts de carga, queries
de validacao e documentacao ampla. A validacao runtime confirmou PostgreSQL,
MySQL, Trino e queries federadas. As maiores pendencias atuais sao corrigir a
inicializacao do conteudo do Metabase, validar manualmente o dashboard, decidir
o tratamento de Ranger/Elasticsearch, criar um diagrama visual proprio e
preparar a publicacao em GitHub publico.
