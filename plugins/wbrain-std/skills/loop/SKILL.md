---
name: loop
description: Conduz o desenvolvimento padrão de um pedido do tutor (nova feature, correção de bug, melhoria, refactor ou remoção) — entrevista o usuário para entender Contexto, Problema e Pedido, investiga o projeto com subagentes, fatia o trabalho, propõe um plano e, com o aceite, implementa em TDD, atualizando `docs/` e `snaps/`. Use apenas quando o usuário pedir explicitamente para rodar a loop wbrain-std ou quando a `wbrain-std:design-system` encaminhar o trabalho com um handoff em `.std/handoff/`; nunca por iniciativa própria.
---

# wbrain-std:loop

Skill da série **wbrain-std** — STD = **Source-of-Truth-Driven**, a técnica da wbrain para desenvolvimento com IA: o `snaps/` é a fonte da verdade, e a implementação avança em TDD estrito a partir dele.

A `wbrain-std:init` cria projetos novos, a `wbrain-std:onboard` traz projetos existentes para o padrão, a `wbrain-std:snaps` ajuda a escrever snaps, a `wbrain-std:tuning` faz o ajuste fino a partir do diff de `snaps/` e a `wbrain-std:design-system` cuida da interface. Esta skill é o **desenvolvimento padrão**: o tutor traz um pedido em linguagem natural e o agente o transforma em entrega, do entendimento ao commit, mantendo `snaps/` e `docs/` coerentes com o código.

Siga as etapas **na ordem**. Fale com o usuário em pt-BR. Leia `AGENTS.md` antes de começar.

## Referências

Caminhos relativos à pasta desta skill (`${CLAUDE_PLUGIN_ROOT}/skills/loop/`):
- `templates/state.md` e `templates/plan-summary.md`: modelos do arquivo de estado e do resumo do plano.
- `../shared/subagentes.md`, `../shared/snaps-lint.md`, `../shared/rastreabilidade.md`: regras comuns do kit.
- `../snaps/guia-de-escrita.md`: como escrever snaps.
- `../design-system/novo-componente.md`: roteiro para pensar um componente novo.
- `../shared/revisao.md`: guia do subagente revisor (etapa 8).
- `../shared/execucao.md`: motor de execução (etapas 6 a 9), comum com a tuning.
- `../shared/tdd-e-cobertura.md`: TDD estrito e cobertura, com `docs/` como lei (etapas 6, 8 e 9).
- `../shared/ambiente-docker.md`: verificação e montagem do ambiente Docker (etapa 5), disponibilidade do Playwright (seção 1.1, etapa 5), montagem da camada `e2e` (seção 4) e padrão de `node_modules` em volume.
- `docs/guidelines/visual-validation.md` e `docs/testing/visual.md` (do projeto): processo e comandos da validação visual (etapas 6 e 8).
- `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/check-doc-links.sh [caminho...]`: links internos quebrados em `docs/` e `snaps/`.
- `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/snaps-coverage.sh [snap...]`: relação snap → testes pelo marcador `snap:`.

## Regras transversais (valem em todas as etapas)

### O principal conversa e orquestra
Siga `../shared/subagentes.md`. O agente principal mantém o **diálogo com o tutor** e a **orquestração**; o trabalho pesado vai para subagentes, para o contexto ficar enxuto:
- `Explore`: investigar código, testes, `docs/` e `snaps/`;
- `Plan`: montar o plano, analisar cenários hipotéticos e alternativas;
- `general-purpose`: escrever testes e código, analisar falhas de testes, revisar o resultado.

Não leia arquivos grandes no principal quando um subagente pode trazer o resumo.

### Nada é produzido antes do aceite
- Até a aprovação do plano (etapa 5), **nada é gravado** no projeto além do arquivo de estado em `.std/loop/`. Propostas aparecem **no chat**.
- Nunca produza na branch base do `.std/config.json` nem na `main`/`master` (etapa 0).

### Condução da conversa
- **Uma pergunta por vez**, em diálogo. Enquanto o usuário colabora, use perguntas **abertas** e aprofunde quando a resposta abrir algo relevante.
- Pergunte **a partir do que foi descoberto** no projeto: "Vi X em `caminho`. É esse o ponto de partida?".
- **Fallback de baixa colaboração:** se o usuário der respostas curtas ou vagas (uma ou poucas palavras, "não sei", "tanto faz", "pode ser") em duas perguntas, ou disser que não sabe explicar, passe a usar `AskUserQuestion` com opções concretas e viáveis, montadas a partir do que os subagentes descobriram. A opção recomendada vem primeiro, marcada "(Recomendado)". O usuário sempre pode responder "Outro". Se ele voltar a dar respostas ricas, retome as perguntas abertas.
- **Seja propositivo:** o tutor às vezes descreve uma solução por falta de referência. Se houver um padrão melhor (no projeto, em `docs/` ou na prática do mercado), recomende-o, explique em uma ou duas frases por quê e deixe a decisão com ele.

### Após o aceite, execute até o fim
O aceite do plano (etapa 5) é a **autorização para executar a fatia inteira**: etapas 6 a 9, tarefa por tarefa, sem parar entre elas.
- **Não peça "posso continuar?"**, não encerre o turno com "próxima tarefa: ..." e não espere o usuário mandar seguir. Concluiu uma tarefa (e atualizou o estado)? Comece a próxima na mesma resposta. Só termina o turno ao entregar o relatório da etapa 9, ou ao parar por uma das exceções abaixo.
- **Pare apenas para perguntar**, e só quando houver dúvida que dependa de decisão do tutor: ambiguidade que muda comportamento esperado, conflito entre o pedido e `docs/`/`snaps/`, decisão de produto ou arquitetura sem resposta no projeto, ação destrutiva ou fora do escopo aprovado, ou limite de tentativas atingido (`status: bloqueado`).
- Dúvida que o contexto, `docs/` ou `snaps/` resolvem com segurança **não é motivo de pausa**: adote a premissa, registre-a no estado (seção **Premissas**) e siga; ela aparece no relatório final.
- Ao perguntar, registre `status: bloqueado` com o motivo, faça **uma** pergunta objetiva (com opções e recomendação, via `AskUserQuestion` quando couber) e, com a resposta, retome de onde parou sem refazer o que já foi feito.
- Atualizar o estado, rodar testes, acionar subagentes, aplicar a documentação e commitar fazem parte do fluxo e **não pedem confirmação**.

### Fatiar sempre
Pedido grande é a principal causa de entrega errada e de contexto inchado. Prefira a **menor fatia que entrega valor**; o resto vira próximas fatias, cada uma em nova conversa. Isso vale mesmo quando o tutor pede tudo de uma vez: proponha o fatiamento e explique o ganho.

### Estado (`.std/loop/<branch>.md`)
Use o modelo em `templates/state.md`. A pasta `.std/` fica fora do git. Atualize o arquivo **ao fim de cada etapa e de cada tarefa**: ele é a memória da loop, o contexto da conversa não é. Mantenha-o enxuto: resumos e caminhos, nunca código.

### Testes
- Siga `../shared/tdd-e-cobertura.md`: teste primeiro, **vermelho confirmado** antes de implementar e cobertura conferida no fim; `docs/` prevalece sobre qualquer afrouxamento.
- Siga `docs/guidelines/tdd.md`, `docs/testing/` (a partir de `testing.md`) e `docs/guidelines/agent-behavior.md` (Docker, sem instalar dependências na máquina local, fixtures/factories, isolamento do banco).
- Na implementação, rode só testes **pontuais** (um arquivo ou um teste). A **suíte completa** roda só na etapa 8.
- **Testes sempre em série:** só o principal, ou um único subagente por vez, roda testes.
- Limites de tentativas: os de `../shared/execucao.md` (10 por teste pontual, 5 na suíte completa); ao atingir um, pare, registre `status: bloqueado` e reporte.
- **Interface = olhar a renderização.** Em pedido que toca tela, componente ou estilo, o Playwright (quando `visual: disponível`) é parte do trabalho, não um extra: captura rápida a cada tarefa de interface (etapa 6) e validação final (etapa 8). O estado `visual:` é decidido na etapa 5 e fica no arquivo de estado; releia-o ao começar as etapas 6 e 8.

## 0. Guarda de branch

É a **primeira ação** da skill, antes de qualquer leitura de estado ou pergunta sobre o pedido: o nome da branch define o arquivo de estado. Rode `git branch --show-current` e `git status --short`.

- Rode `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/std-config.sh get base_branch`. Código `2` (sem `.std/config.json`) → **recuse e encerre**, orientando o tutor a rodar `/wbrain-std:config` para definir a branch base. Guarde o valor: ele é a **branch base** nas etapas seguintes.
- **Padrão: pedido novo = branch nova.** Antes de olhar o nome da branch, classifique o pedido. É **continuação** só se: (a) existe `.std/loop/<branch>.md` da branch atual com `status` diferente de `concluído`; (b) existe handoff da `design-system` para a branch atual; ou (c) o tutor disse que é para seguir nesta branch. Qualquer outro caso é **pedido novo** — inclusive com `status: concluído`, ou quando o tutor já está numa branch de feature sem estado da loop — e a skill **propõe criar branch nova**, mesmo fora da base, de `main` e de `master`, a menos que o tutor diga o contrário (ex.: "faz nesta branch").
- Pedido novo, ou branch atual igual à base, `main`, `master` ou HEAD destacado → na base, `main`, `master` ou HEAD destacado **não produza nada nela**, e fora delas a branch nova é só a proposta padrão. Proponha com `AskUserQuestion` um nome de branch no padrão de `docs/guidelines/git.md` (`feat/<descrição>`, `fix/<descrição>`, `chore/<descrição>`), com base no que o tutor já disse do pedido, incluindo a opção "continuar nesta branch" quando a atual não for protegida, e **crie a branch só com o ok** do tutor. Parta da branch atual se o tutor disser que o pedido depende do trabalho dela; do contrário, da base (`git switch -c <nome> <base>`), levando as alterações locais, se o tutor disser que fazem parte do pedido. Se o tutor escolher continuar na branch atual, registre a escolha e siga sem perguntar de novo. Sem ok, a entrevista pode seguir, mas nada é gravado, nem o arquivo de estado; em branch protegida a branch volta a ser pedida antes do plano (etapa 5).
- Alterações locais não commitadas → avise e pergunte se fazem parte do pedido antes de seguir, **exceto** quando houver handoff da `design-system` (etapa 1): as alterações dele já fazem parte do pedido.

## 1. Retomada

Só com a branch definida (etapa 0). Se `.std/loop/<branch>.md` existe com `status` diferente de `concluído`, leia e retome da etapa registrada, sem refazer entrevista ou plano já aprovados. Se `status: concluído`, ajustes do mesmo entregue são etapa 10; **pedido outro é loop nova e, pela etapa 0, ganha branch nova** (o estado concluído fica na branch antiga; só se o tutor optar por continuar nesta, mova o resumo anterior para **Histórico**).

Sem arquivo → antes de criá-lo, confira o diff da branch contra a base (`git diff --name-only <base>...HEAD`, `git status --short`). Se ele tiver **só** alterações em `snaps/`, o tutor provavelmente já escreveu a mudança no snap: recomende a `wbrain-std:tuning`, que implementa exatamente esse diff, e explique em uma frase (na tuning o snap é a entrada; na loop, a saída). Só siga com a loop se o tutor preferir; nesse caso, as mudanças de snap entram como contexto da entrevista.

**Handoff.** Se existir `.std/handoff/<branch>.md` (`/` da branch trocado por `__`; modelo em `../shared/templates/handoff.md`, deixado pela `design-system`), leia-o. Ele é a entrada da etapa 2: Contexto, Problema e Pedido vêm dele, as decisões listadas não são reperguntadas e o trabalho já feito na branch (sem commit) faz parte do pedido, não precisa de confirmação da guarda de alterações locais. Confirme o entendimento em uma frase e pergunte só o que faltar. Registre no estado que a origem é o handoff.

Então crie o arquivo com `status: entrevista` e garanta `.std/` no `.gitignore`.

## 2. Entrevista: Contexto, Problema e Pedido

O objetivo é entender três coisas:
- **Contexto:** em que circunstâncias o pedido existe, onde ele se encaixa e quais os limites (quem usa, que parte do sistema, o que não pode mudar).
- **Problema:** dentro desse contexto, qual o problema fundamental a resolver (não a solução imaginada).
- **Pedido:** o que exatamente o tutor quer que seja feito.

Como conduzir:
1. Comece pelo que o tutor já disse; pergunte só o que falta.
2. Assim que o assunto ficar claro o bastante, dispare **subagentes `Explore` em paralelo** (até ~3: código e testes da área, `docs/` aplicáveis, `snaps/` relacionados). Retorno exigido: arquivos relevantes (`caminho:linha`), comportamento atual, testes existentes, regras de `docs/` que se aplicam, lacunas e **casos de borda** que o pedido não cobre.
3. Use o retorno para fazer perguntas melhores: gaps, corner cases, permissões, erros, números concretos, o que **não** faz parte. Continue perguntando enquanto a inferência tiver chance real de falhar; o que o contexto resolve com segurança vira premissa registrada, não pergunta.
4. **Classifique** o pedido: nova feature, correção de bug, melhoria, refactor ou remoção (pode haver mais de uma). Em bug, peça ou descubra os passos de reprodução: o primeiro teste reproduz o bug.
5. Devolva um **resumo** (Contexto, Problema, Pedido, classificação, premissas) e peça confirmação. Registre no estado. Só avance com a confirmação.

## 3. Fatiamento

Se o pedido couber em poucas tarefas de uma ou duas camadas, siga com uma fatia só. Caso contrário, proponha **fatias** independentes e entregáveis: a primeira é a menor que resolve o problema de ponta a ponta; as seguintes são evoluções. Mostre o ganho (menos risco, revisão mais fácil, contexto menor) e deixe o tutor escolher. Registre a fatia atual e as próximas no estado; esta conversa implementa **só a fatia atual**.

## 4. Design system (só com frontend)

Se a fatia envolve interface, peça ao subagente de exploração (ou a um novo) que compare as telas com os componentes do design system (`packages/ui`, `docs/frontend/design-system.md`). Se houver elementos repetidos ou genéricos que merecem virar componente, **proponha** a criação seguindo `../design-system/novo-componente.md` (estados, API, acessibilidade), como tarefa do plano ou como fatia própria. Se o projeto não tem design system, sugira a skill `wbrain-std:design-system` antes.

## 5. Plano e aceite

Dispare um subagente `Plan` com o resumo da etapa 2, a fatia escolhida e os retornos dos subagentes. O plano deve:
- seguir `docs/`, em especial **TDD**: teste antes da implementação em cada tarefa, com testes úteis centrados em regra de negócio e o marcador `snap:` (`../shared/rastreabilidade.md`);
- dividir em tarefas pequenas, marcando **paralelizáveis** (arquivos disjuntos) e **sequenciais**, com o **comando de teste pontual** de cada uma;
- em remoções, prever a retirada do código e dos testes obsoletos;
- incluir a verificação do ambiente Docker de `../shared/ambiente-docker.md` (seção 1) e, se ele estiver ausente ou incompleto, ter como **tarefa 1** montá-lo (seção 2), antes de qualquer teste; o aceite do plano cobre essa tarefa;
- trazer o **mapa de documentação**: arquivos de `snaps/` (documentação humana, comportamento) e de `docs/` (técnica) a criar, editar ou remover, incluindo os que podem ficar **desatualizados** pela mudança (drift);
- **se o pedido toca interface**, trazer o estado `visual:` (`../shared/ambiente-docker.md`, seção 1.1), que **você (principal) verifica antes de disparar o `Plan`**, pelo Bash, e passa a ele no prompt. `disponível` → o plano tem, como **última tarefa**, a validação visual (`../shared/execucao.md`, seção 3) e marca as tarefas de interface que pedem captura rápida. `camada ausente` → **tarefa 1** (junto da do ambiente Docker) montar a camada `e2e` (seção 4), coberta pelo aceite; depois dela o estado vira `disponível`. `indisponível` → o resumo avisa que a validação visual não será possível. Registre no estado e no resumo;
- terminar com dúvidas e premissas.

Ainda na branch base (o tutor recusou a branch na etapa 0)? Peça a branch de novo antes de apresentar o plano; sem ela, entregue o resumo do entendimento e encerre.

Apresente o resumo com `templates/plan-summary.md`, registre `status: aguardando aprovação` e **pare**: este é o **único ponto de espera obrigatório** do fluxo. Ajustes pedidos pelo tutor voltam para o plano; só siga com um "seguir" claro. Registre `plano aprovado: <data>`, `status: em andamento` e **execute da etapa 6 à 9 sem novas pausas**, conforme "Após o aceite, execute até o fim".

## 6. Implementação

Siga `../shared/execucao.md`, seção 1 (ciclo TDD, sequenciais e paralelizáveis, limites de tentativas).
- Em tarefa de interface com `visual: disponível`, faça a **captura rápida** e abra a imagem antes da próxima tarefa (`../shared/execucao.md`, seção 1).
- Marque cada tarefa no estado ao concluir e **passe direto para a próxima**, sem esperar o tutor. Ao fim das tarefas, siga para a etapa 7 e depois 8 e 9 sem pausa.
- Ambiguidade nova que **mude comportamento** e não se resolva por `docs/`, `snaps/` ou pelo plano aprovado → pare e pergunte ao tutor (ver "Após o aceite, execute até o fim"). Qualquer outra dúvida vira premissa registrada.

## 7. Documentação (`snaps/` e `docs/`)

Ao fim de cada tarefa ou grupo, aplique o mapa de documentação do plano:
- **`snaps/`**: descreva o comportamento entregue, seguindo `../shared/snaps-lint.md` e `../snaps/guia-de-escrita.md` (presente, testável, um assunto por arquivo, alcançável a partir de `snaps/snaps.md`).
- **`docs/`**: siga `../shared/execucao.md`, seção 2 (técnico, ADR, índices, links).
- **Anti-drift:** peça a um subagente `Explore` que procure em `snaps/` e `docs/` trechos que a mudança tornou falsos (comportamento, nomes, rotas, valores) e corrija-os.

## 8. Validação e revisão

1. Siga `../shared/execucao.md`, seção 3 (suíte completa, lint, cobertura, validação visual quando houver interface).
2. Siga a seção 4, passando ao revisor o resumo da etapa 2 e o plano; ele compara o pedido aprovado com o diff de código, testes, `snaps/` e `docs/`.

## 9. Commits e relatório

Siga `../shared/execucao.md`, seção 5. Acrescente ao relatório `snaps/` e `docs/` atualizados, a **linha de validação visual** (`../shared/execucao.md`, seção 5) e as **próximas fatias** sugeridas, e peça ao tutor que avalie a entrega.

## 10. Ajustes pós-entrega

O tutor pode pedir correções e ajustes. Antes de agir, compare o pedido com o Contexto, o Problema e a fatia registrados no estado:
- **Dentro do escopo** (corrige ou refina o que foi entregue) → trate como uma mini-loop: teste primeiro, implementação, docs/snaps, testes pontuais e suíte no fim, commit.
- **Fora do escopo** (outro problema, outra fatia, nova funcionalidade) → **recomende iniciar uma nova conversa** com a loop, explicando que isso evita desalinhamento com o pedido original e contexto inchado. Registre o pedido como próxima fatia no estado e ofereça um resumo curto para colar na nova conversa. Só siga nesta conversa se o tutor insistir explicitamente.

## Limites

- Nunca produza na branch base nem na `main`/`master`. Todo pedido novo (que não continua um estado ou handoff existente) começa propondo branch nova, salvo o tutor dizer o contrário. Crie branch só com o ok do tutor.
- Nada gravado no projeto antes do aceite do plano, exceto `.std/loop/` (e só com a branch definida).
- Uma fatia por conversa.
- Depois do aceite do plano, o agente só interrompe o fluxo para tirar dúvida que dependa do tutor; do contrário, vai até o relatório da etapa 9.
