---
name: audit
description: Faz a auditoria periódica de qualidade do projeto inteiro (ou de um recorte) — varre o código com subagentes em busca de duplicação, funções e classes com responsabilidade demais, problemas de performance, vulnerabilidades e código inseguro (endpoints sem proteção, validações frágeis, vazamento de segredos e dados), testes inúteis ou repetidos, procura pontos convergentes entre funcionalidades que podem ser reaproveitados e confere se `snaps/` e `docs/` têm boa cobertura e seguem o estilo do kit. Entrega um relatório com plano priorizado e plano de baixa prioridade e, com a aprovação do tutor, executa as correções. Skill cara, pensada para fim de sprint ou revisão geral, não para uso diário. Use apenas quando o usuário pedir explicitamente para rodar a audit wbrain-std.
disable-model-invocation: true
---

# wbrain-std:audit

Skill da série **wbrain-std** — STD = **Source-of-Truth-Driven**, a técnica da wbrain para desenvolvimento com IA: o `snaps/` é a fonte da verdade, e a implementação avança em TDD estrito a partir dele.

Com o tempo, o agente pega atalhos, o tutor não revisa tudo com minúcia e a qualidade deriva (drift). Além disso, cada feature é feita num contexto local; só uma visão do todo percebe o que converge e deveria ser reaproveitado. Esta skill é essa **visão do todo**: uma varredura ampla, dividida entre subagentes, que mede a saúde e a segurança do código, dos testes, de `snaps/` e de `docs/`, entrega um **relatório priorizado** e, **só com a aprovação do tutor**, executa as correções.

É uma skill **cara e pontual** (fim de sprint, revisão geral periódica). Para um pedido específico, use a `wbrain-std:loop`; para implementar um diff de snap, a `wbrain-std:tuning`.

Siga as etapas **na ordem**. Fale com o usuário em pt-BR. Leia `AGENTS.md` antes de começar.

## Referências

Caminhos relativos à pasta desta skill (`${CLAUDE_PLUGIN_ROOT}/skills/audit/`):
- `guia-subagentes.md`: dimensões de análise, prompts-base, formato de achado e guia do revisor (etapas 2, 3 e 6).
- `templates/state.md` e `templates/report.md`: modelos do arquivo de estado e do relatório.
- `bash ${CLAUDE_PLUGIN_ROOT}/skills/audit/scripts/inventario.sh [--desde <ref>] [pasta...]`: linhas e arquivos por diretório, separando código, testes, `docs/` e `snaps/` (etapa 1).
- `../shared/subagentes.md`, `../shared/snaps-lint.md`, `../shared/rastreabilidade.md`, `../shared/tdd-e-cobertura.md`, `../shared/ambiente-docker.md`, `../shared/commits.md`: regras comuns do kit.
- `../snaps/guia-de-escrita.md`: como escrever snaps.
- `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/check-doc-links.sh [caminho...]` e `snaps-coverage.sh [snap...]`: links quebrados e relação snap → testes.
- `../shared/revisao.md`: base do revisor da etapa 6.

## Regras transversais (valem em todas as etapas)

### Só leitura até a aprovação
Da etapa 0 à 4 **nada é gravado** no projeto além de `.std/audit/` (estado e relatório, fora do git). Achados aparecem no relatório e no chat. A escrita em código, testes, `docs/` e `snaps/` só começa na etapa 5, com a lista de itens aprovada pelo tutor.

### Subagentes e contexto
Siga `../shared/subagentes.md`. O principal **orquestra e consolida**; não lê código a varrer. Cada subagente `Explore` recebe uma **fatia** pequena e autocontida, a dimensão de análise e o formato de achado do `guia-subagentes.md`. Teto de **6 subagentes simultâneos** por onda; o que passar disso espera a onda seguinte.

### Achado é hipótese até ser verificado
Subagentes erram e inflam achados. Todo achado entra no relatório com `caminho:linha`, evidência curta e **confiança** (alta, média, baixa). Os de prioridade alta passam por verificação (etapa 3) antes de chegar ao tutor. Não relate gosto pessoal: relate o que tem custo concreto (bug provável, manutenção, lentidão, teste que não protege nada, doc que engana).

### Preserve comportamento
Auditar não muda o que a aplicação faz. Refactor, limpeza, performance e enxugamento de testes mantêm o comportamento observável e a proteção das regras.

**Segurança é a exceção que pede cuidado:** fechar uma falha às vezes muda comportamento (proteger um endpoint passa a negar quem acessava). É `seguro` só a correção que não afeta uso legítimo (consulta parametrizada, escape de saída, segredo tirado do código e movido para variável de ambiente, log sem dado sensível, validação de entrada que rejeita só o que já era inválido por regra). Mudar **quem pode acessar o quê**, o formato de resposta ou o contrato de API é `decisão`: o endpoint pode ser público de propósito, e permissão é regra de negócio do snap. Segredo exposto é sempre reportado com o aviso de que precisa ser **rotacionado** (removê-lo do código não o invalida). Se a varredura achar **bug ou regra errada** (fora de segurança), ele **não** é corrigido aqui: vira item `decisão` (etapa 4) e segue pela `loop` ou pela `tuning`.

### `snaps/` e `docs/`: o que esta skill pode alterar
Com o item aprovado, a audit corrige `docs/` e `snaps/`, mas `snaps/` é a fonte da verdade e **nunca muda de comportamento sem o tutor decidir**:
- **Pode corrigir sozinha (com o item aprovado):** forma (regras 1 a 4, 7 e 9 do `snaps-lint.md`, links, índices, órfãs, `Extends:`), snap faltante que apenas **descreve comportamento já entregue** e verificável no código e nos testes, e tudo em `docs/` (estilo, índices, links **Veja também**, trechos que descrevem o que não existe mais).
- **Nunca decide sozinha:** divergência entre o que o snap diz e o que o código faz, regra inventada para preencher lacuna, remoção de snap. Cada uma vira item `decisão` com as duas saídas: **o snap vale** (o código é ajustado pela `loop`/`tuning`) ou **o código vale** (o snap é atualizado, com o ok explícito do tutor para aquele item).
- Todo snap escrito ou editado segue `../shared/snaps-lint.md` e `../snaps/guia-de-escrita.md`, e entra com a leitura adotada nas **Premissas** do relatório final.

### Estado (`.std/audit/<AAAA-MM-DD>.md`)
Use `templates/state.md`. Atualize ao fim de cada etapa e de cada tarefa; é a memória da audit. Enxuto: resumos e caminhos. O relatório completo fica em `.std/audit/<AAAA-MM-DD>-relatorio.md` (`templates/report.md`).

### Testes e limites
Valem as regras de `../shared/tdd-e-cobertura.md` e de `docs/guidelines/tdd.md`, `docs/testing/` e `docs/guidelines/agent-behavior.md` (Docker, sem instalar dependência local). Testes pontuais na execução; **suíte completa só nas etapas 5 (linha de base) e 6**; **testes sempre em série**. Limites: até **10** tentativas por teste pontual e **5** rodadas na suíte completa; ao atingir, pare, registre `status: bloqueado` e reporte ao tutor.

## 0. Guardas e escopo

1. `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/std-config.sh get base_branch`. Código `2` (sem `.std/config.json`) → **recuse e encerre**, orientando `/wbrain-std:config`.
2. `git branch --show-current` e `git status --short`. A **análise** pode rodar em qualquer branch (nada é gravado no git). Árvore com alterações não commitadas → avise: a varredura enxerga o que está no disco, e a execução (etapa 5) exige árvore limpa.
3. **Escopo.** Padrão: projeto todo. Argumentos aceitos: uma ou mais pastas, ou `desde <ref|data>` (varre só o que mudou, mas a análise de convergência da etapa 2 continua olhando o todo). Se `.std/audit/` tem estado anterior `concluído`, ofereça `desde` o commit dele.
4. **Retomada.** Estado existente com `status` diferente de `concluído` → leia e retome da etapa registrada, sem refazer a varredura (o relatório já gravado vale). Com `bloqueado`, reapresente o bloqueio.

## 1. Reconhecimento e fatiamento

1. Leia `AGENTS.md`, `docs/docs.md`, `snaps/snaps.md` e `README.md`; identifique camadas, stack, comandos de teste e cobertura e os **mínimos** que `docs/` fixa.
2. Rode `inventario.sh` (com o escopo da etapa 0) e monte as **fatias de código**: uma por camada ou módulo coeso, com **até ~5.000 linhas ou ~60 arquivos** cada; divida as maiores e junte as pequenas da mesma camada. Testes ficam na fatia do código que cobrem.
3. Monte as **fatias de documentação**: `snaps/` por domínio (um subagente por grupo de ~15 snaps) e `docs/` (um subagente).
4. Apresente ao tutor, antes de gastar subagentes: escopo, número de fatias, dimensões, total estimado de subagentes e que a varredura é **cara**. Pergunte com `AskUserQuestion` se segue, reduz o escopo ou ajusta as fatias. Registre no estado. Esse é o **primeiro ponto de espera**.

## 2. Varredura (subagentes `Explore`, somente leitura)

Siga `guia-subagentes.md`. Em ondas de até 6, **uma única mensagem por onda**:

- **Onda A, código por fatia:** cada subagente analisa **uma fatia** nas dimensões 1 a 6 do guia (duplicação local, tamanho e responsabilidade, performance, testes, aderência a `docs/`, segurança) e devolve achados no formato fixo **mais um catálogo de padrões e o mapa de superfícies** (rotas, tarefas e telas com a proteção observada) (helpers, validações, mapeamentos, chamadas e blocos que a fatia repete ou reimplementa), que alimenta a onda B.
- **Onda B, convergência entre fatias:** depois da A. Um ou mais subagentes recebem **só os catálogos** (nunca o código todo) e procuram o que aparece em mais de uma fatia: duplicação entre módulos, utilitários que deveriam ser compartilhados, abstrações paralelas, testes que cobrem a mesma regra em camadas diferentes. Para cada candidato, abrem os trechos citados e confirmam. Dimensão 7 do guia. Um subagente da onda B é dedicado à **segurança entre fatias** (mapas de superfícies, `docs/auth/` e snaps de permissão) e outro à **infra, dependências e segredos** (Docker, CI, variáveis de ambiente, auditoria de pacotes e busca de segredos no código e no histórico recente).
- **Documentação** (em paralelo com a A): dimensões 8 e 9 do guia, **cobertura** (o que o código faz e `snaps/`/`docs/` não registram, e o que eles registram e o código não faz) e **estilo** (`snaps-lint.md`, índices, links, rastreabilidade via `snaps-coverage.sh`, padrão dos templates de `docs/`).

Atualize o estado a cada onda.

## 3. Consolidação e verificação

1. **Dedupe e agrupe:** una achados repetidos, ligue o mesmo problema visto em fatias diferentes e descarte o que for gosto ou o que as guidelines do projeto permitem.
2. **Classifique** cada achado: `categoria` (duplicação, responsabilidade, performance, testes, segurança, convergência, snap, doc, decisão), `impacto`, `esforço`, `risco` de mexer (cada um baixo/médio/alto) e `tipo`: **seguro** (preserva comportamento, coberto por teste) ou **decisão** (muda snap, contrato, comportamento ou exige escolha de design).
3. **Priorize:** achados de **segurança** com severidade crítica ou alta são **sempre prioridade alta** e abrem o relatório, mesmo com esforço alto; **alta** = impacto alto ou médio com risco e esforço aceitáveis, ou que destrava outros itens; **baixa** = o resto (backlog). Em dúvida, baixa.
4. **Verifique os de prioridade alta:** o principal abre o trecho citado (Read com `offset`/`limit`) em cada um, ou dispara **subagentes `Explore` verificadores**, um por grupo, com a instrução de **tentar refutar** o achado. Refutado → descarte; confirmado só em parte → corrija o texto. Achados de confiança baixa nunca sobem de prioridade sem verificação.
5. Grave `.std/audit/<data>-relatorio.md` com `templates/report.md`: sumário com números, **plano prioritário** (itens numerados, agrupados em **tarefas** coerentes e independentes), **plano de baixa prioridade**, **decisões** para o tutor, **pontos positivos** e o que **não foi coberto**.

## 4. Apresentação e aprovação

Apresente no chat um resumo enxuto (revisável em poucos minutos): números por categoria, o plano prioritário (ID, título, `caminho`, impacto/esforço/risco), as decisões pendentes e o caminho do relatório completo. O plano de baixa prioridade vai só como contagem e caminho, não item a item.

Registre `status: aguardando aprovação` e **pare**. Pergunte com `AskUserQuestion` o que executar: **todo o plano prioritário**, **itens escolhidos** (por ID ou categoria), **plano prioritário + baixa prioridade** ou **nada agora** (o relatório fica como entrega). Para cada `decisão`, o tutor escolhe a saída (snap vale, código vale ou adiar); sem escolha, o item não é executado. Discordância técnica de abordagem → registre em `docs/` (guideline ou ADR) e replaneje, como na `tuning` (etapa 6). Registre os itens aprovados e a data no estado.

Sem aprovação de nada → encerre com `status: concluído` e o relatório. É uma saída legítima.

## 5. Execução (só os itens aprovados)

1. **Branch.** Branch atual igual à base, `main`, `master` ou HEAD destacado → proponha com `AskUserQuestion` `chore/audit-<AAAA-MM-DD>` (ou o padrão de `docs/guidelines/git.md`) e **crie só com o ok**, **a partir da branch atual** (`git switch -c <nome>`, a opção recomendada). Sem ok, encerre. Árvore suja → peça ao tutor que resolva antes.
2. **Ambiente e linha de base.** Verifique o Docker (`../shared/ambiente-docker.md`, seção 1; ausente, a tarefa 1 é montá-lo, e o aceite do plano a cobre). Rode **uma vez** a suíte completa, o lint e a cobertura e registre os números no estado: é a **linha de base**. Se já estiver vermelha, **não execute itens de código**: reporte ao tutor (só itens de `docs/` e `snaps/` seguem).
3. **Por tarefa** do plano aprovado, na ordem de prioridade, com os itens de `decisão` já resolvidos:
   - **Rede de segurança primeiro.** Antes de refatorar, a área precisa de testes de comportamento **verdes** que protejam o que vai mudar; se faltam, escreva-os **antes** (testes de caracterização, com marcador `snap:` quando exprimem regra de um snap) e confirme que passam no código atual. Depois refatore e confirme que **continuam verdes**.
   - **Segurança:** teste primeiro, com o caso **negativo** (acesso negado, entrada maliciosa rejeitada) falhando no código atual (vermelho confirmado) e passando depois; a correção cobre todos os caminhos de acesso ao recurso. Itens de `decisão` só entram com a saída escolhida pelo tutor.
   - **Duplicação e convergência:** extraia, mova ou unifique, com o menor diff que resolve; migre todos os pontos de uso da tarefa.
   - **Responsabilidade e tamanho:** divida pela fronteira natural, sem mudar assinaturas públicas, salvo se o item aprovado disser.
   - **Performance:** só com evidência (medição, plano de query, contagem de chamadas) antes e depois; sem evidência, é item de baixa prioridade, não vai a código.
   - **Testes:** antes de remover ou fundir um teste, mostre que a **mesma regra** continua coberta por outro (`snaps-coverage.sh` e a cobertura não podem cair em relação à linha de base). Teste sem asserção ou tautológico é corrigido ou removido; nunca afrouxe um teste para passar.
   - **`docs/` e `snaps/`:** conforme "o que esta skill pode alterar". Índices e `Extends:` coerentes; rode `check-doc-links.sh docs snaps`.
   - Rode só testes pontuais da tarefa. Tarefas de arquivos disjuntos podem ir em paralelo (subagentes `general-purpose` com `isolation: "worktree"`, editando sem rodar testes; o principal integra e roda os testes em série). Nunca dois subagentes no mesmo arquivo.
   - Marque a tarefa no estado, com o resultado do teste, e **passe direto para a próxima**: o aceite da etapa 4 autoriza a execução inteira. Só pare para perguntar o que dependa de decisão do tutor; o resto vira premissa registrada.
4. **Bug encontrado no caminho** → não corrija: registre como `decisão` no relatório e siga.

## 6. Validação e revisão

1. Suíte completa, lint e cobertura **uma vez** no fim, comparando com a linha de base (a cobertura **não pode cair** sem justificativa; abaixo do mínimo de `docs/` → escreva os testes que faltam). Falhas → corrija com testes pontuais e rode de novo só no fim (limite de 5 rodadas).
2. Dispare um subagente `general-purpose` **somente leitura** com a base da branch, os itens aprovados e a seção "Revisor" do `guia-subagentes.md`. Bloqueantes → corrija, rode a suíte e faça **uma** nova revisão; se persistirem, pare e reporte. Sugestões baratas e no escopo → aplique; as demais vão ao relatório.

## 7. Commits e relatório final

- Commite só na branch atual, em commits **granulares por tarefa** (`refactor`, `test`, `docs`...), seguindo `../shared/commits.md` e `docs/guidelines/git.md`, com o trailer `Assisted-by: wbrain-std:audit <versão>`. Nunca `--no-verify`, nem push sem pedido.
- Atualize o relatório com o que foi feito, o que ficou pendente e a **linha de base × resultado** (testes, cobertura, linhas removidas). Estado: `status: concluído` e `commit de conclusão: <hash>`.
- Relatório final curto: itens executados × adiados, números antes e depois, `docs/` e `snaps/` alterados, **premissas** (snaps escritos, com a sugestão de revisão), decisões ainda abertas e o backlog de baixa prioridade. Lembre que `.std/` fica fora do git: se o tutor quiser guardar o relatório, ofereça copiá-lo para `docs/` ou usá-lo como base de issues.
- Sugira rodar a próxima audit ao fim da próxima sprint, com `desde` o commit de conclusão.

## Limites

- Nada é gravado fora de `.std/audit/` antes da aprovação da etapa 4, e nunca na branch base nem em `main`/`master`.
- Não altera comportamento (exceto correções de segurança aprovadas), não corrige bugs de regra de negócio, não muda snap por conta própria e não faz push.
- Só executa itens aprovados pelo tutor; o que ele não aprovou fica no relatório.
