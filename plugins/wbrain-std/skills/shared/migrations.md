# Migrações de projeto entre versões do wbrain-std

Lido pela `wbrain-std:config` (etapa de migração) para atualizar um projeto existente à versão atual do plugin. Cada entrada descreve **como detectar** que o projeto ainda está no formato antigo, a **ação estrutural**, os **termos a varrer no conteúdo** e os **falsos positivos** conhecidos.

## Como usar (para a skill `config`)

- Aplique, **em ordem cronológica**, todas as entradas com versão maior que `plugin_version` do `.std/config.json` (ausente = projeto anterior ao config: considere todas) e menor ou igual à versão atual do plugin. Em cada entrada, só aja se o **sintoma** estiver presente; sem sintoma, a entrada não se aplica (o projeto já nasceu no formato novo).
- Migrações encadeadas (ex.: `specs` → `snapshots` → `snaps`) devem ser **colapsadas**: vá direto ao estado final (`specs/` → `snaps/`), sem passos intermediários.
- A mudança **estrutural** (renomear) nunca basta: varra o conteúdo do projeto inteiro atrás dos termos antigos (`AGENTS.md`, `CLAUDE.md`, `README.md`, `docs/**`, `snaps/**`, `.claude/settings.json`, `.gitignore`, scripts, testes, `Makefile`, CI), respeitando os falsos positivos.
- Entradas **automáticas** são aplicadas com o ok do usuário após mostrar o plano. Entradas **guiadas** só são explicadas e transformadas em pendências para o usuário (mudam decisões do projeto).
- Use `git mv` para renomear. Nunca apague conteúdo do usuário.

## Regra de manutenção

Toda versão do plugin que exija mudança em projetos existentes **adiciona uma entrada aqui no mesmo PR**, atualiza a skill `config` se a lógica genérica não cobrir o caso, adiciona um eval de migração e avisa no `CHANGELOG.md` (ver `CONTRIBUTING.md`).

---

## 0.18.0 — Regras do `AGENTS.md`: exceção da fonte da verdade e proibição de `Co-Authored-By` (automática)

Duas correções no `AGENTS.md`, cada uma só se o sintoma estiver presente. Em ambas, compare com `${CLAUDE_PLUGIN_ROOT}/skills/init/template/AGENTS.md`, preserve o resto do arquivo e o estilo do projeto, e aplique com o ok do usuário.

**A. Exceção da fonte da verdade para skills que escrevem snaps**
- **Sintoma:** `AGENTS.md` tem a regra de que o agente não modifica a `fonte da verdade` (ou `snaps/`) sem aprovação do tutor e **não** tem a exceção para skill que orienta a escrita em `snaps/`.
- **Ação:** logo após essa regra, acrescente a linha de recuo de duas casas, igual à do template: `Exceção: se a skill em execução orienta expressamente a escrita em `snaps/`, o agente está autorizado a escrevê-los, dentro dos limites e do consentimento que essa skill define.` Mantenha o estilo da regra do projeto (ex.: "NUNCA deve modificar"). Se a regra estiver reescrita de forma que a exceção não encaixe, mostre o trecho do template e peça ao usuário para decidir onde entra. Sem a regra, não se aplica.
- **Falsos positivos:** projetos que, de propósito, proíbem qualquer escrita em `snaps/` por agente (pergunte antes).

**B. Proibição explícita de `Co-Authored-By` nos commits**
- **Sintoma:** `AGENTS.md` sem uma regra que proíba `Co-Authored-By` nas mensagens de commit (a menção só em `docs/guidelines/git.md` não basta: o `AGENTS.md` é lido primeiro).
- **Ação:** acrescente ao `AGENTS.md` a seção "Commits" do template (antes de "Documentação", ou ao fim se não houver). Se o projeto já tiver uma seção de commits ou git no `AGENTS.md`, incorpore as duas linhas nela em vez de duplicar. Se o projeto **usa** `Co-Authored-By` de propósito (convenção própria), pergunte antes.
- **Varrer:** nada; `CLAUDE.md` que contradiga a regra deve apenas ser apontado ao usuário.

## 0.17.0 — Versionamento de `.claude/` e `.claude-config/` (automática)

- **Sintoma:** `git ls-files` lista algo em `.claude-config/`, `.claude/settings.local.json` ou `.claude/worktrees/`; ou o `.gitignore` não tem alguma das linhas `.claude-config/`, `.claude/settings.local.json`, `.claude/worktrees/`; ou tem as exceções antigas (`!.claude-config/settings.json`, `!.claude-config/CLAUDE.md`).
- **Ação:** no `.gitignore`, troque `.claude-config/*` e as exceções `!.claude-config/...` por `.claude-config/`, e acrescente `.claude/settings.local.json` e `.claude/worktrees/` (aceite variações equivalentes já presentes, como `.claude-config`). Tire do índice o que estiver rastreado nesses caminhos com `git rm --cached` (o arquivo **permanece no disco**). Não apague arquivos, não mexa no conteúdo de `.claude/settings.json` e não commite.
- **Manter versionado:** `.claude/settings.json` (config compartilhada). Se uma linha do `.gitignore` o ignora (ex.: `.claude/`), aponte como ambiguidade para o usuário decidir.
- **Varrer:** nada.
- **Falsos positivos:** projetos que, de propósito, versionam `.claude-config/` (raro); pergunte antes de tirar do índice.

## 0.13.0 — Padrão de mensagens de commit (guiada)

- **Sintoma:** `docs/guidelines/git.md` existe e não tem a regra de idioma, de corpo, de breaking change e do trailer `Assisted-by` da seção "Conventional Commits".
- **Ação:** não altere nada sozinho (o arquivo pode ter sido adaptado ao projeto, ou o projeto pode usar outra convenção). Mostre a seção nova de `${CLAUDE_PLUGIN_ROOT}/skills/init/template/docs/guidelines/git.md` e `${CLAUDE_PLUGIN_ROOT}/skills/shared/commits.md` e proponha incorporá-las, perguntando o idioma das mensagens e se o trailer `Assisted-by` fica ligado. Sem o arquivo, a entrada não se aplica. Sugira tratar com a `wbrain-std:loop`.
- **Varrer:** nada.
- **Falsos positivos:** projetos com convenção própria de commits (ela prevalece).

## 0.12.0 — Triagem de imagens por subagente na validação visual (guiada)

- **Sintoma:** `docs/guidelines/visual-validation.md` existe e não tem a seção "Quem olha as imagens".
- **Ação:** não altere nada sozinho (o arquivo pode ter sido adaptado ao projeto). Mostre a seção nova de `${CLAUDE_PLUGIN_ROOT}/skills/init/template/docs/guidelines/visual-validation.md` e proponha incorporá-la, junto com o passo 3 e a regra de imagens ajustados. Sem o arquivo, a entrada não se aplica (vale a 0.11.0). Sugira tratar com a `wbrain-std:loop`.
- **Varrer:** nada.
- **Falsos positivos:** projetos sem frontend ou sem a camada de testes de navegador.

## 0.11.0 — Testes de navegador com Playwright (guiada)

- **Sintoma:** projeto com frontend e `docs/` sem `docs/guidelines/visual-validation.md` e `docs/testing/visual.md`, sem `temp/` no `.gitignore` e/ou sem os alvos `screenshot`, `visual`, `e2e` no `docs/stack/makefile.md`.
- **Ação:** não altere nada sozinho (a camada é opcional e depende do ambiente do projeto). Liste as pendências para o usuário: (1) existe `PW_TEST_CONNECT_WS_ENDPOINT`? Se não, nada a fazer; (2) copiar `visual-validation.md` e `visual.md` de `${CLAUDE_PLUGIN_ROOT}/skills/init/template/docs/` adaptando rotas, chaves de `localStorage`, host do nginx e porta, com as linhas nos índices `guidelines.md` e `testing.md` e os alvos em `makefile.md`; (3) `temp/` no `.gitignore`; (4) montar o serviço `e2e` e o cliente `src-frontend/e2e/` (esqueletos em `${CLAUDE_PLUGIN_ROOT}/skills/shared/templates/e2e/`, a adaptar) (`../shared/ambiente-docker.md`, seção 4). Sugira tratá-las com a `wbrain-std:loop`.
- **Varrer:** nada.
- **Falsos positivos:** projetos sem frontend não têm o sintoma.

## 0.10.0 — `.std/config.json` (automática)

- **Sintoma:** `.std/config.json` ausente.
- **Ação:** não há renomeação. Entreviste o usuário sobre a branch base e grave o config (etapas 1 a 2 da `config`). Garanta `.std/` no `.gitignore`.
- **Varrer:** nada.

## 0.9.0 — `snapshot` → `snaps` (automática)

- **Sintoma:** pasta `snapshots/` (ou `specs/`) na raiz; `snapshots/snapshots.md`; marcadores `# snapshot:` / `// snapshot:` (ou `spec:`) nos testes.
- **Ação estrutural:** `git mv snapshots snaps` (ou `specs snaps`); `snaps/snapshots.md` (ou `specs.md`) → `snaps/snaps.md`; marcadores dos testes → `# snap:` / `// snap:`.
- **Termos a varrer (antigo → novo):**
  - `snapshots/` → `snaps/`; `specs/` → `snaps/`
  - `snapshots.md` / `specs.md` → `snaps.md`
  - `snapshot:` / `spec:` (marcador) → `snap:`
  - `/wbrain-std:snapshot` / `/wbrain-std:spec` → `/wbrain-std:snaps`
  - `snapshot-lint.md` / `spec-lint.md` → `snaps-lint.md`; `snapshot-coverage.sh` / `spec-coverage.sh` → `snaps-coverage.sh`
  - Prosa: "snapshot(s)" / "spec(s)" referindo-se ao artefato de negócio → "snap(s)", mantendo gênero e número (ex.: "os snapshots" → "os snaps"); "Spec-Test-Driven" → "Source-of-Truth-Driven".
- **Onde procurar:** `AGENTS.md` (gerado pela `init`; descreve a divisão `snaps/` = negócio × `docs/` = técnica), `CLAUDE.md`, `README.md`, `docs/**` (inclui `docs/docs.md` e as guidelines), `snaps/snaps.md` (índice e links relativos), `.claude/settings.json`, `.gitignore`, `Makefile`, scripts, CI e testes.
- **Falsos positivos:** "snapshot" de infraestrutura (backup do volume na AWS, em `deploy/**` e `docs/stack/infrastructure.md`); "spec" em palavras como `inspect`, `respect`, `specification` de terceiros, `*.spec.ts` (convenção de nome de teste do Vitest/Jest) e `pytest` `spec`; "snapshot" de testes de snapshot de UI (ex.: `toMatchSnapshot`). Em caso de dúvida, pergunte.
- **Validação:** `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/check-doc-links.sh` e `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/snaps-coverage.sh`.

## 0.8.0 — Docker, `node_modules` em volumes e cobertura de 80% (guiada)

- **Sintoma:** frontend em Docker sem volumes de `node_modules` (compose sem `node_modules` em `volumes`), `docs/stack/infrastructure.md` sem a seção de `node_modules`, `docs/testing/**` com mínimo de 90% nos services ou sem alvo `make test-coverage-front`.
- **Ação:** não altere nada sozinho. Liste as pendências para o usuário (ADR-0006, `make test-coverage-front`, limite do `vitest.config.ts`, `pytest-cov` com `branch = true` e `fail_under = 80`, meta de 80% nos `docs/`) e sugira tratá-las com a `wbrain-std:loop`.

## 0.7.0 — `spec` → `snapshot` (coberta pela 0.9.0)

Projetos que ainda estão em `specs/` vão direto para `snaps/` pela entrada 0.9.0. O `AGENTS.md` do template ganhou a divisão `snapshots/` (negócio) × `docs/` (técnica): se o `AGENTS.md` do projeto não a tem, mostre o trecho atual do template (`${CLAUDE_PLUGIN_ROOT}/skills/init/template/AGENTS.md`) e proponha incorporá-lo.

## 0.4.0 — `loop` → `tuning` (automática)

- **Sintoma:** estado antigo em `.std/loop/*.md` criado pela skill anterior (formato de tuning: seções de diff de specs/snaps).
- **Ação:** estados em `.std/loop/` com formato de tuning são movidos para `.std/tuning/` (`git mv` não se aplica: `.std/` é ignorada, use `mv`). Estados no formato da `loop` atual (com Contexto/Problema/Pedido) ficam onde estão.
- **Varrer:** referências a `/wbrain-std:loop` em docs que descrevam o ajuste fino a partir do diff de snaps → `/wbrain-std:tuning`.
- **Falsos positivos:** a `loop` atual (desenvolvimento padrão) é outra skill e mantém o nome.
