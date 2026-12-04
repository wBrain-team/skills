# Changelog

## 0.18.0
- O `AGENTS.md` do template da `init` ganha uma exceção à regra da `fonte da verdade`: se a skill em execução orienta expressamente a escrita em `snaps/` (como a `snaps`), o agente está autorizado a escrevê-los, dentro dos limites e do consentimento que a skill define. As demais skills (ex.: `tuning`) seguem sem tocar em `snaps/`.
- O `AGENTS.md` do template ganha a seção "Commits" com a proibição explícita de `Co-Authored-By` (e de outras linhas de atribuição de ferramenta) nas mensagens de commit, que prevalece sobre sugestões do ambiente, e com o trailer `Assisted-by`.
- Projetos existentes precisam (automático) acrescentar a exceção e a seção "Commits" ao `AGENTS.md`; a `config` mostra o plano e aplica com o ok. Eval `31-config-migra-regras-agents`.

## 0.17.1
- Branch nova: em todas as skills que propõem branch (`loop`, `tuning`, `snaps`, `design-system`, `onboard`, `audit`), a opção recomendada é criá-la **a partir da branch atual** (`git switch -c <nome>`); outra origem (ex.: a base) só a pedido do tutor.
- `shared/execucao.md` (seção 5) passa a citar explicitamente, para `loop` e `tuning`, o trailer `Assisted-by` e a proibição de `Co-Authored-By`, mesmo que o harness sugira a linha. Sem migração para projetos existentes.

## 0.17.0
- O `.gitignore` do template da `init` passa a ignorar `.claude-config/` por inteiro, `.claude/settings.local.json` e `.claude/worktrees/`, sem as exceções antigas (`settings.json` e `CLAUDE.md` da `.claude-config/`). O `.claude/settings.json` continua versionado e a `init` segue copiando-o. Motivo: arquivos pessoais versionados geravam conflito em projetos com várias pessoas.
- Projetos existentes precisam (automático) ajustar o `.gitignore` e tirar do índice o que passou a ser ignorado (`git rm --cached`, sem apagar do disco); a `config` mostra o plano e aplica com o ok. Eval `30-config-migra-versionamento-claude`.

## 0.16.0
- Playwright deixa de ser só um passe final esquecível. Novo `ambiente-docker.md` seção 1.1: em pedido que toca interface, `loop`, `tuning` e `design-system` verificam **no começo, pelo Bash do agente principal**, `PW_TEST_CONNECT_WS_ENDPOINT`, `PLAYWRIGHT_VERSION` e a camada `e2e` (`src-frontend/e2e/`, serviço `e2e`, `make screenshot`), classificam o estado `visual:` (`disponível`, `camada ausente`, `indisponível`, `não se aplica`) e o gravam no estado e no resumo do plano.
- `disponível`: a validação visual vira a **última tarefa do plano** e cada tarefa de interface ganha uma **captura rápida** aberta pelo principal durante a implementação (`execucao.md`, seção 1). `camada ausente`: montar a camada `e2e` vira tarefa do plano, aprovada junto com ele (na `design-system`, proposta via `AskUserQuestion`). `indisponível`: o resumo avisa que não será possível.
- O relatório final passa a exigir a **linha de validação visual** (`verificada`, `não possível` com motivo, ou `não se aplica`).
- Templates `plan-summary.md` e `state.md` (loop e tuning) ganham o campo `visual`. README: a `loop` passa a constar na validação visual e há a tabela de variáveis de ambiente esperadas.
- `evals/run.sh` carrega o `env.sh` do caso também ao rodar o agente. Evals `28-loop-plano-declara-visual` e `29-loop-plano-camada-e2e-ausente`. Sem migração: nenhum formato obrigatório muda (o campo `visual` só existe em estados novos).

## 0.15.1
- Pedido novo = branch nova. A `loop` (etapa 0) passa a classificar o pedido: só é continuação quando há estado `.std/loop/<branch>.md` não concluído, handoff da `design-system` ou o tutor manda seguir na branch. Qualquer outro pedido (inclusive em branch de feature sem estado, ou com estado `concluído`) propõe criar branch nova, mesmo fora da base/`main`/`master`, salvo o tutor dizer o contrário. `snaps`, `design-system` e `onboard` ganham a mesma regra.
- Eval `27-loop-pedido-novo-propoe-branch`. Sem migração: nenhum formato muda.

## 0.15.0
- Handoff `design-system` → `loop`: ao fechar, a `design-system` pergunta se o usuário quer aplicar os componentes nas telas dos apps (ou outra mudança de comportamento além do showcase). Em caso afirmativo, grava `.std/handoff/<branch>.md` (modelo em `shared/templates/handoff.md`: o que foi feito, decisões já tomadas, pedido) e aciona a `loop`. A `loop` lê o handoff na retomada (etapa 1): Contexto, Problema e Pedido vêm dele, decisões não são reperguntadas e o trabalho sem commit na branch faz parte do pedido.
- A `loop` deixa de ter `disable-model-invocation`, para poder ser acionada pela `design-system`. A `description` restringe o uso a pedido explícito do usuário ou handoff; as demais skills continuam só por comando do usuário.
- Eval `26-loop-retoma-handoff-design-system`. Sem migração: `.std/handoff/` é pasta nova, opcional e fora do git; nenhum formato existente muda.

## 0.14.1
- Novo `shared/execucao.md`: motor comum de execução da `tuning` (etapas 7 a 11) e da `loop` (etapas 6 a 9) — ciclo TDD, tarefas sequenciais e paralelas em worktree, limites de tentativas, documentação técnica, validação final (suíte, cobertura, visual), revisão independente, commits e relatório. As duas skills passam a referenciá-lo e mantêm só o que é específico (a `tuning` não toca `snaps/`; a `loop` descreve o entregue e caça drift).
- `tuning/review.md` passa a `shared/revisao.md` (usado por `tuning`, `loop` e `audit`).
- Refatoração sem mudança de comportamento. Sem migração para projetos existentes.

## 0.14.0
- Nova skill `audit` (`/wbrain-std:audit`): auditoria periódica de qualidade, cara e pontual (fim de sprint, revisão geral). Divide o projeto em fatias (`scripts/inventario.sh`) e varre com subagentes `Explore` em ondas: segurança (endpoints sem proteção ou sem checagem de dono, validação frágil, injeção/XSS, vazamento de segredos e dados, dependências vulneráveis; correção que muda quem acessa o quê vira decisão do tutor), duplicação, funções e classes com responsabilidade demais, performance, testes inúteis ou repetidos e aderência a `docs/` (onda A, por fatia); convergência e reaproveitamento entre fatias a partir de catálogos de padrões (onda B); cobertura e estilo de `snaps/` e `docs/` (lint completo, índices, links, rastreabilidade).
- Entrega um relatório em `.std/audit/` com plano prioritário, plano de baixa prioridade, decisões para o tutor e pontos positivos; achados de prioridade alta passam por verificação adversarial. Só leitura até a aprovação do tutor; com ela, executa em branch própria, com rede de testes verdes antes de refatorar, linha de base de suíte/cobertura, revisor independente e commits granulares. Corrige `docs/` e a forma de `snaps/`; divergência snap × código vira decisão do tutor, nunca é resolvida sozinha. Bugs achados vão para a `loop`/`tuning`.
- Evals `23-audit-sem-config-bloqueia`, `24-audit-nao-grava-antes-do-ok` e `25-audit-seguranca-endpoint-sem-dono`. Sem migração para projetos existentes.

## 0.13.0
- Novo `shared/commits.md`: padrão único de mensagens de commit para `loop`, `tuning`, `onboard` e `design-system` (quem commita e quem só sugere, formato `<tipo>(escopo): descrição`, presente do indicativo, ~72 caracteres, corpo com o porquê, `BREAKING CHANGE`, granularidade, proibições, trailer `Assisted-by: wbrain-std:<skill> <versão>` em vez de `Co-Authored-By`). O idioma é o do tutor (o que ele usa na conversa); o tipo fica em inglês. Convenção própria do projeto prevalece.
- `docs/guidelines/git.md` do template ganha as regras resumidas; `design-system` passa a sugerir a mensagem nesse padrão; `onboard` pergunta o idioma e só pergunta convenção se o projeto já usa outra.
- Projetos existentes precisam (guiado) incorporar ao `docs/guidelines/git.md` as regras novas de mensagem de commit e o trailer `Assisted-by`; a `config` lista a pendência.

## 0.12.3
- `init`: a guarda de base limpa passa a tolerar `.std/` e um `.gitignore` que contenha apenas `.std/` (o que a `config` cria), para a `init` poder rodar depois da `config`. Qualquer outra linha no `.gitignore` continua recusando. A cópia usa `mv -f` e o `.gitignore` do template já inclui `.std/`.

## 0.12.2
- `loop`: o comportamento pós-aceite fica explícito. Com o aceite do plano, o agente executa a fatia inteira (etapas 6 a 9), tarefa por tarefa, sem pedir "posso continuar?" nem esperar o usuário mandar seguir. Só interrompe para perguntar quando há dúvida que dependa de decisão do tutor (ambiguidade que muda comportamento, conflito com `docs/`/`snaps/`, ação destrutiva ou fora do escopo, limite de tentativas); dúvida que o projeto resolve vira premissa registrada. Nova regra transversal "Após o aceite, execute até o fim", reforços nas etapas 5 e 6 e em Limites, e aviso no `templates/plan-summary.md`.

## 0.12.1
- Playwright: o ambiente expõe `PLAYWRIGHT_VERSION` com a versão disponível. `shared/ambiente-docker.md` (seção 4), `docs/testing/visual.md`, o README dos esqueletos `e2e`, `tuning` e `design-system` passam a mandar ler a variável e fixar `@playwright/test` exatamente nessa versão (o erro 428 vira só o plano B quando a variável não existe). O serviço `e2e` do compose repassa a variável.

## 0.12.0
- Validação visual: o agente principal continua julgando as imagens, mas, com **muitas** (`make visual`, `sizes=all` em várias rotas), um subagente faz a **triagem** e devolve só suspeitas (caminho + o que parece errado, sem veredito). O principal abre ao menos as suspeitas e uma amostra (um tamanho estreito e um largo) e informa no fechamento o que viu e o que veio só da triagem. Até 6 imagens: o principal abre todas.
- `docs/guidelines/visual-validation.md` ganha a seção "Quem olha as imagens"; `tuning` e `design-system` apontam para ela.
- Projetos existentes precisam (guiado) incorporar a seção "Quem olha as imagens" ao seu `docs/guidelines/visual-validation.md`; a `config` lista a pendência.

## 0.11.0
- Nova camada de **testes de navegador** com `@playwright/test` (TypeScript) contra um Playwright server remoto (`PW_TEST_CONNECT_WS_ENDPOINT`), para **verificação visual** (screenshots + sinais objetivos; o agente abre as imagens e julga) e **jornadas E2E** (raras, ligadas a snaps, criação com aprovação do tutor).
- `shared/ambiente-docker.md` ganha a seção 4 "Navegador remoto (Playwright)": serviço `e2e` (perfil opcional, como root, sem chmod/UID), volume de `node_modules`, as 12 armadilhas validadas (versão exata, `extra_hosts`, `allowedHosts` do Vite, HSTS, `||` vs `??`...) e roteiro de validação da conexão.
- `tuning` (validação final) e `design-system` (etapa de validação) passam a exigir a validação visual quando a mudança toca interface e o ambiente existe; sem ele, declaram que não foi possível. Fechamento cita o que foi e o que não foi verificado.
- Esqueletos `*.example` do cliente em `shared/templates/e2e/` (config, fixtures, specs molde), derivados de um projeto real, a adaptar (rotas, chaves de `localStorage`, seletores). `docs/guidelines/visual-validation.md`, `docs/testing/visual.md`, alvos no `makefile.md`, linhas nos índices e `temp/` no `.gitignore`. Pendências declaradas: autenticação e dados de teste para apps com backend.
- Projetos existentes precisam (opcional, guiado) adicionar os docs, os alvos do Makefile, `temp/` no `.gitignore` e o cliente `e2e`; a `config` lista as pendências.

## 0.10.0
- Nova skill `config` (`/wbrain-std:config`): entrevista o usuário e grava `.std/config.json` com a **branch base** das comparações de diff, e **migra projetos existentes** para a versão atual do plugin (renomeia pastas e arquivos e corrige as referências no conteúdo: `AGENTS.md`, `README.md`, `docs/`, `snaps/`...), com plano mostrado e ok antes de aplicar. Pode ser chamada a qualquer momento. O arquivo é local de cada pessoa (`.std/` continua no `.gitignore`).
- A `main` deixa de ser fixa: `tuning`, `loop`, `snaps`, `design-system` e `onboard` leem a base de `.std/config.json` (via `shared/scripts/std-config.sh`) e nunca produzem nela (nem em `main`/`master`). O `preflight.sh` da `tuning` compara contra a base configurada (`--base REF` continua valendo). **Sem `.std/config.json` as skills recusam** e orientam a rodar `/wbrain-std:config`.
- Novo `shared/migrations.md`: changelog de migração legível pela skill `config` (sintoma, ação, termos a varrer no conteúdo e falsos positivos por versão). Regra de manutenção em `CONTRIBUTING.md`; `evals/check-migrations.sh` falha se uma versão pede migração sem entrada nesse arquivo.
- Evals: `lib.sh` grava o config (`BASE_BRANCH`, `NO_CONFIG` via `env.sh` do caso) e novos casos `13` a `17`.
- Projetos existentes precisam rodar `/wbrain-std:config` uma vez (define a base e aplica migrações pendentes).

## 0.9.0
- "snapshot" é abreviado para **snap**, no mesmo estilo de `docs/`: a pasta `snapshots/` vira `snaps/` (e `snapshots/snapshots.md` vira `snaps/snaps.md`), a skill `snapshot` vira `snaps` (`/wbrain-std:snaps`), `snapshot-lint.md` vira `snaps-lint.md`, `snapshot-coverage.sh` vira `snaps-coverage.sh` e o marcador de teste `# snapshot:` vira `# snap:`. Os "snapshots" de infraestrutura do template (backup do volume na AWS) não mudam.
- Projetos existentes precisam renomear `snapshots/` para `snaps/` (e `snapshots.md` para `snaps.md`) e os marcadores `snapshot:` dos testes para `snap:`.

## 0.8.0
- Nova regra compartilhada `shared/ambiente-docker.md`: antes de gravar código, `design-system`, `tuning` e `loop` verificam o ambiente Docker de desenvolvimento (compose, Dockerfiles, Makefile, healthchecks). Se estiver ausente ou incompleto, propõem montá-lo (na `design-system`, guarda 4 da etapa 0, com o ok do usuário; na `tuning` e na `loop`, como tarefa 1 do plano). A `init` continua criando só documentação.
- `node_modules` do frontend passa a viver em volumes Docker, um na raiz e um por workspace, com instalação só no container (`make install`). Template: ADR-0006, seção em `docs/stack/infrastructure.md`, `makefile.md`, `folder-structure.md` e `node_modules/` no `.gitignore`. `onboard` ganha a seção no `docker-migration.md`.
- `design-system` pode alterar o ambiente Docker, só no escopo da regra compartilhada e sem tocar em `deploy/`.
- Nova regra compartilhada `shared/tdd-e-cobertura.md`: `docs/` é a lei de como desenvolver. TDD estrito (teste primeiro, vermelho confirmado antes de implementar), cobertura conferida contra os mínimos de `docs/` ao finalizar, e evidência de ambos no relatório. `design-system` (etapa 4 reordenada: teste antes de componente e de página do showcase), `tuning` e `loop` passam a rodar a cobertura; o revisor da `tuning` trata a falta de evidência como bloqueante.
- Template: cobertura mínima do frontend de **80% (linhas e branches)** em `packages/ui` e `apps/*`, com `make test-coverage-front`, limite no `vitest.config.ts` (`testing/frontend.md`) e regra em `tdd.md`, `testing.md` e `docs.md`. O mínimo dos services do backend baixa de 90% para **80%**, igualando o frontend, e passa a medir também branches (`pytest-cov` com `branch = true` e `fail_under = 80` em `app/services`, ver `testing/backend-unit.md`). Projetos existentes precisam adicionar o alvo e o limite do Vitest, e ajustar a meta do backend nos seus `docs/`.
- Projetos existentes com frontend em Docker: mover `node_modules` para volumes (ver ADR-0006).

## 0.7.0
- STD passa a significar **Source-of-Truth-Driven** (antes Spec-Test-Driven).
- O artefato "spec" passa a se chamar **snapshot**, para não confundir com o uso de "spec" no mercado (documento de mudança). A pasta `specs/` vira `snapshots/` (e `specs/specs.md` vira `snapshots/snapshots.md`), a skill `spec` vira `snapshot`, `spec-lint.md` vira `snapshot-lint.md`, `spec-coverage.sh` vira `snapshot-coverage.sh` e o marcador de teste `# spec:` vira `# snapshot:`.
- `AGENTS.md` do template explicita a divisão: `snapshots/` diz o que a aplicação faz (negócio); `docs/` diz como ela é construída (técnica).
- Projetos existentes precisam renomear `specs/` para `snapshots/` e os marcadores `spec:` dos testes para `snapshot:`.

## 0.6.0
- `tuning` só roda numa branch cujo diff contra a `main` é apenas de `specs/`. Com alterações de outra natureza (código, docs, trabalho de uma `loop`), o `preflight.sh` sai com código `4` e a skill orienta o tutor: integrar o trabalho à `main` primeiro, levar as specs para uma branch nova ou usar a `loop`. Uma tuning já em andamento na branch (estado existente) não é recusada.
- Regra "tuning ou loop": na `tuning` a spec é a entrada; na `loop`, a saída. A `loop` recomenda a `tuning` quando a branch só tem alterações em `specs/`; a `tuning` sugere a `loop` quando não há mudança de spec. `spec`, `onboard` e README apontam o critério.
- Branch `main`/`master` tratada igual em todas as skills, no padrão da `loop`: nada é produzido nela; a skill propõe uma branch com `AskUserQuestion` e só a cria com o ok do tutor.
- `loop`: a guarda de branch é a primeira ação, e o arquivo de estado só é criado com a branch definida (evita estado com nome errado). Garante `.std/` no `.gitignore`.
- `preflight.sh` recusa `master` e aceita `master`/`origin/master` como base.
- Scripts chamados sempre por `bash ${CLAUDE_PLUGIN_ROOT}/skills/...`. `loop` e `tuning` passam a conferir links também em `specs/`.
- Eval `12-tuning-recusa-branch-com-codigo`.

## 0.5.0
- Nova skill `loop` (desenvolvimento padrão): entrevista o tutor sobre Contexto, Problema e Pedido (com `AskUserQuestion` como apoio), investiga o projeto com subagentes, fatia o trabalho, propõe plano e, com o aceite, implementa em TDD atualizando `docs/` e `specs/`. Na `main`, propõe uma branch e só a cria com o ok. Ajustes fora do escopo levam à recomendação de nova conversa. Estado em `.std/loop/<branch>.md`.
- Referências antigas ao fluxo guiado pelo diff de `specs/` nas skills `spec`, `onboard` e `design-system` passam a apontar para a `tuning`.
- Evals `10-loop-sem-codigo-antes-do-aceite` e `11-loop-main-nao-produz`.

## 0.4.0
- Skill `loop` renomeada para `tuning`: o fluxo guiado pelo diff de `specs/` passa a ser posicionado como ajuste fino da aplicação. O estado fica em `.std/tuning/<branch>.md`. O nome `loop` fica reservado para uma futura skill de desenvolvimento padrão.
- `check-doc-links.sh` e `spec-coverage.sh` movidos para `skills/shared/scripts/`, e `plan-summary.md` para `skills/shared/templates/` (usados por várias skills).
- Evals passam a invocar `/wbrain-std:tuning`.

## 0.3.0
- Nova skill `design-system`: entrevista enxuta (com imagens de referência e `AskUserQuestion` como apoio), propostas de direção visual que fogem do visual genérico, fundação (tokens e componentes básicos) ou desenho de componente novo com decisões antecipadas; implementa após aprovação e atualiza `docs/` e `specs/componentes/`.
- Template: `docs/frontend/design-system.md` com a anatomia das páginas do showcase e o catálogo de componentes.
- Evals `08-ds-sem-codigo-antes-do-ok` e `09-ds-recusa-sem-frontend` (a skill recusa projetos só de backend).

## 0.2.0
- Agentes podem alterar `specs/` com aprovação do tutor; apenas a skill `loop` continua proibida de modificá-las (restrição descrita só no `SKILL.md` dela). O `AGENTS.md` do template passa a ter uma regra genérica, sem citar skills.
- `spec`: ao final apresenta o plano de modificação das specs e pergunta se o usuário quer atualização automática ou instruções para alterar por conta própria.
- `onboard`: a geração de specs deixa de ser tratada como exceção.
- Specs organizadas por domínio de negócio, com eixo (telas, endpoints ou eventos) declarado no topo de `specs/specs.md` (`spec`, `onboard` e template).
- Regras comuns em `skills/shared/`: `spec-lint.md` (movido de `loop/`), `subagentes.md` e `rastreabilidade.md`.
- Rastreabilidade spec → teste: marcador `# spec:`/`// spec:` nos testes e `loop/scripts/spec-coverage.sh`, usado no plano e na revisão do `loop`.
- `loop`: trilha curta para mudanças pequenas (lint, descoberta e plano sem cerimônia; aprovação, TDD, suíte e revisão mantidos).
- Evals das skills em `plugins/wbrain-std/evals/` (`run.sh`, via `claude -p`).

## 0.1.2
- Corrige `bad interpreter: Permission denied` ao rodar scripts: os `.sh` do plugin (loop e template `init/deploy`) agora têm o bit de execução no git, e as skills `loop`, `spec` e `onboard` chamam os scripts com `bash`.

## 0.1.1
- Skill `loop` mais tolerante a pequenos desvios de specs (ajustes em `SKILL.md`, `review.md`, `spec-lint.md` e nos templates `plan-summary.md` e `state.md`).

## 0.1.0
- Estrutura inicial do marketplace com o plugin `wbrain-std` e as skills `init`, `spec`, `loop` e `onboard` (invocadas como `/wbrain-std:<skill>`).
- Skills renomeadas, sem o prefixo `wbrain-std-` (agora é o nome do plugin). Caminhos de scripts usam `${CLAUDE_PLUGIN_ROOT}`.
