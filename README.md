# wbrain skills

Marketplace de plugins do Claude Code da wbrain para desenvolvimento com IA. Hoje ele traz o plugin `wbrain-std`, um conjunto de skills que implementa a técnica **STD (Source-of-Truth-Driven)**.

- [O que é o STD](#o-que-é-o-std)
- [Instalação](#instalação)
- [Primeiros passos](#primeiros-passos)
- [Como escolher a skill](#como-escolher-a-skill)
- [Guia das skills](#guia-das-skills)
- [Conceitos que aparecem em todas as skills](#conceitos-que-aparecem-em-todas-as-skills)
- [Dúvidas frequentes](#dúvidas-frequentes)
- [Estrutura do repositório](#estrutura-do-repositório) e [Contribuindo](#contribuindo)

## O que é o STD

Em STD, a fonte da verdade do projeto são os **snaps**: arquivos pequenos em `snaps/`, organizados por domínio, que descrevem **no presente** o que a aplicação faz agora, com regras que um teste consegue verificar. Um snap não é uma proposta de mudança: a mudança é o **diff** dele no git.

O desenvolvimento segue duas regras:

1. **O humano (o *tutor*) decide o comportamento** e o registra em `snaps/`. A IA entrevista, propõe e implementa, mas não inventa regra de negócio.
2. **A implementação avança em TDD estrito**: teste primeiro, vermelho confirmado antes de implementar, cobertura conferida no fim.

Os projetos STD têm uma divisão fixa de papéis entre as pastas:

| Pasta | Responde | Quem mantém |
|---|---|---|
| `snaps/` | **O que** a aplicação faz (negócio) | o tutor, com ajuda das skills |
| `docs/` | **Como** ela é construída (arquitetura, padrões, testes, ADRs) | o time e as skills |
| `AGENTS.md` / `CLAUDE.md` | Instruções para agentes de IA | vêm do template |

## Instalação

### Pré-requisitos

- [Claude Code](https://claude.com/claude-code) instalado.
- `git` na máquina.
- Para o desenvolvimento dos projetos criados, Docker e Docker Compose. As skills assumem que tudo roda em containers, sem instalar dependências na máquina local.

### 1. Adicionar o marketplace (uma vez)

No Claude Code:

```
/plugin marketplace add wBrain-team/skills
```

Também funciona com a URL completa (`https://github.com/wBrain-team/skills.git`) ou por SSH (`git@github.com:wBrain-team/skills.git`).

### 2. Instalar o plugin

```
/plugin install wbrain-std@wbrain
```

Ou use `/plugin`, abra a aba **Discover** e escolha `wbrain-std`. Se as skills não aparecerem depois da instalação, rode `/reload-plugins`.

### 3. Conferir

Digite `/wbrain-std:` e as skills devem aparecer na lista.

### Atualizar e remover

Para buscar as versões novas:

```
/plugin marketplace update wbrain
```

Para remover o plugin:

```
/plugin uninstall wbrain-std@wbrain
```

Depois de atualizar, rode `/wbrain-std:config` no seu projeto: ela detecta se a nova versão exige migração (renomeação de pastas, marcadores etc.) e conduz o processo. Veja as mudanças de cada versão no [CHANGELOG.md](CHANGELOG.md).

## Primeiros passos

Todas as skills são de **invocação manual**: você as chama pelo nome, no formato `/wbrain-std:<skill>`, e elas conduzem uma conversa em etapas. Nenhuma delas dispara sozinha.

**Projeto novo**

1. Crie uma pasta vazia, abra o Claude Code nela e rode `git init`.
2. `/wbrain-std:config`: define a branch base (veja [A branch base](#a-branch-base)). Pode rodar antes ou depois da `init`.
3. `/wbrain-std:init`: entrevista você sobre o projeto e monta a base (README, `AGENTS.md`, `docs/`, `snaps/`, deploy).
4. `/wbrain-std:design-system`, se o projeto tiver frontend.
5. `/wbrain-std:snaps`: ajuda a escrever os primeiros snaps.
6. Daí em diante, o dia a dia: `/wbrain-std:loop` ou `/wbrain-std:tuning`.

**Projeto existente**

1. `/wbrain-std:config`.
2. `/wbrain-std:onboard`: mede a distância entre o projeto e o padrão STD e faz os ajustes (ou, se o projeto estiver muito distante, entrega um relatório do que falta).
3. Daí em diante, o dia a dia: `/wbrain-std:loop` ou `/wbrain-std:tuning`.

**Projeto STD que já está andando**

Use `/wbrain-std:loop` para pedidos em linguagem natural, `/wbrain-std:snaps` + `/wbrain-std:tuning` para mudanças que você quer escrever no snap, e `/wbrain-std:audit` de tempos em tempos.

## Como escolher a skill

| Situação | Skill |
|---|---|
| Tenho uma pasta vazia | `init` |
| Tenho um projeto que ainda não segue o STD | `onboard` |
| Quero definir a branch base ou atualizar o projeto após uma versão nova do plugin | `config` |
| Quero criar ou evoluir o design system, ou um componente novo | `design-system` |
| Preciso de ajuda para escrever um snap | `snaps` |
| Tenho um pedido em linguagem natural (feature, bug, refactor) | `loop` |
| O snap já está escrito e commitado na branch, falta o código | `tuning` |
| Quero uma revisão geral de qualidade e segurança | `audit` |

### Loop ou tuning?

A diferença está na direção do fluxo:

| | `loop` | `tuning` |
|---|---|---|
| **Entrada** | pedido em linguagem natural | diff de `snaps/` já escrito pelo tutor |
| **Saída** | código + testes + snaps + docs | código + testes + docs |
| **Papel do snap** | é produzido junto com o código | é a especificação que o agente lê |
| **Quando recusa** | sem `.std/config.json` ou na branch base | se o diff da branch contra a base tiver algo fora de `snaps/` |

Se você já escreveu a mudança em `snaps/`, a `loop` recomenda a `tuning`. Se a branch tem código além dos snaps, a `tuning` recusa e orienta o caminho (integrar o trabalho à base, levar os snaps para uma branch nova ou usar a `loop`).

## Guia das skills

Em todas as skills, o agente conversa em pt-BR, faz **uma pergunta por vez** e começa pelo que ele descobriu no projeto, não por uma pergunta em branco. Quando as respostas ficam curtas ("não sei", "tanto faz"), ele passa a oferecer opções de múltipla escolha, com a recomendada primeiro.

### `config`: branch base e migração

**Quando usar:** uma vez por projeto (por pessoa que trabalha nele) e sempre que atualizar o plugin. Roda em qualquer branch.

**O que faz:**
- Pergunta qual é a **branch base** e grava em `.std/config.json`.
- Compara a versão do plugin registrada no projeto com a instalada. Se há migrações pendentes (pastas e arquivos renomeados, marcadores, formatos), mostra o **plano completo**, com as renomeações e as trocas de conteúdo, e só aplica com o seu ok.
- Valida links e a cobertura dos snaps depois de migrar. Não faz commit: você revisa o diff e commita.

**Você precisa:** ser um repositório git. Se houver alterações não commitadas, commite ou guarde antes de migrar.

### `init`: projeto novo

**Quando usar:** numa pasta vazia, para criar o projeto a partir do boilerplate.

**O que faz:**
1. Recusa se a pasta tiver qualquer coisa além de `.git/`, `.claude/`, `.claude-config/`, `.std/`, um `.gitignore` contendo só `.std/` e arquivos de sistema. Não há como forçar: limpe a pasta e chame de novo.
2. Entrevista, do negócio para o técnico: negócio, usuários e uso, visão de curto prazo, backend e dados, autenticação, frontend, infraestrutura e deploy. Nas camadas técnicas, "manter o padrão" é sempre uma resposta válida.
3. Copia o template e o adapta às respostas. Camadas descartadas (sem frontend, sem auth, sem deploy) têm a documentação removida. Mudanças de stack em relação ao padrão geram ADRs em `docs/decisions/`.
4. Verifica links e relata o que fez.

**O que ela não faz:** não escreve requisitos em `snaps/snaps.md` (isso é com `snaps` ou `onboard`) e não faz commit.

**Stack padrão do template:** backend FastAPI + PostgreSQL, frontend React + Vite com design system próprio, tudo em containers atrás de um Nginx, com deploy na AWS (EC2 via SSM + Terraform) opcional. Você pode trocar qualquer parte na entrevista.

### `onboard`: projeto existente

**Quando usar:** num repositório com histórico git que ainda não segue o STD.

**O que faz:**
1. **Descoberta:** até 4 subagentes investigam, em paralelo, stack e estrutura, harness e documentação, testes e qualidade, infraestrutura e dependências.
2. **Diagnóstico:** classifica cada dimensão da régua (`ok`, `ajuste`, `bloqueio`) e dá um veredito provisório: próximo, intermediário ou distante.
3. **Entrevista:** negócio e visão, usuários, funcionalidades existentes (o que está em produção, o que é código morto), como o projeto é mantido, stack, dependências externas, Docker, deploy. Pergunta também a **política de commits** do onboarding (um por tarefa, um por área, um único no fim ou nenhum).
4. **Rota:**
   - **Distante:** gera `docs/std-onboarding.md` com os problemas, o que fazer e quem faz, e devolve o trabalho a você. Quando os bloqueios forem resolvidos, rode a skill de novo: ela retoma do estado.
   - **Próximo ou intermediário:** monta um plano de adequação (harness, docs, Docker, deploy, testes, snaps), **espera o seu "seguir"** e executa tarefa por tarefa.
5. Entrega o relatório. O próximo passo é `tuning` ou `loop`.

**Você precisa:** ter commits no repositório e `.std/config.json` (rode a `config` antes). Não propõe reescrever a aplicação; trocar framework ou linguagem fica fora do escopo. Deploy é opcional: manter o atual é sempre válido.

### `snaps`: ajuda para escrever snaps

**Quando usar:** quando você vai escrever ou mudar o comportamento da aplicação e quer ajuda para organizar as ideias. Serve para quem está começando no modelo, para quem está diante de um snap em branco e para problemas complexos.

**O que faz:**
1. Lê `snaps/`, `docs/` e o README e resume o que entendeu.
2. Entrevista sobre o objetivo: a mudança, quem usa, o caminho feliz, erros e exceções, permissões, números concretos, o que **não** faz parte.
3. Propõe **em quais arquivos** criar, editar ou remover (respeitando os domínios que `snaps/snaps.md` já define) e escreve **no chat** trechos de exemplo que o snap pode conter, guiada pelas regras do lint de snaps.
4. Se você voltar com um rascunho, revisa no formato `arquivo:linha — regra N — trecho — sugestão`.
5. No fechamento, apresenta o plano de modificação e pergunta: **ela grava os snaps** ou **você grava** (e ela entrega as instruções).

**Garantias:** é educativa e nada é gravado em `snaps/` antes do fechamento e da sua escolha. Nunca altera código nem `docs/`, e não faz commit.

**Depois dela:** confira que está numa branch que não é a base, commite os snaps e chame a `tuning`.

### `tuning`: do snap ao código

**Quando usar:** a mudança já está escrita em `snaps/` e commitada (ou salva) numa branch cujo diff contra a base é **somente de `snaps/`**.

**O que faz:**
1. **Preflight:** verifica a branch e lista o diff dos snaps. Sem mudança em `snaps/`, não há o que implementar.
2. **Lint do snap (bloqueante):** aplica as regras de `shared/snaps-lint.md` ao diff.
3. **Descoberta:** subagentes `Explore` (um por camada) levantam o estado atual da aplicação e os docs relacionados.
4. **Plano** em TDD, apresentado de forma enxuta. A **aprovação é obrigatória**: a resposta é "seguir" ou uma discordância.
5. **Implementação:** teste vermelho, implementação mínima, teste verde, com testes pontuais; depois atualiza `docs/`.
6. **Validação final:** suíte completa, lint e cobertura contra os mínimos de `docs/`; validação visual quando a mudança toca a interface e o ambiente existe.
7. **Revisão** por subagente independente, commits e relatório.

**Ambiguidade nos snaps.** A tuning classifica cada dúvida:
- **Tolerável:** a leitura mais provável é clara pelo contexto. Segue e registra como premissa.
- **A confirmar:** há uma leitura mais razoável, mas com comportamento diferente nas alternativas. Segue e destaca no plano para você validar.
- **Bloqueante:** contradição real de regra de negócio, valor essencial ausente que o agente teria de inventar, ou impacto em dados, segurança, permissões, dinheiro ou contrato de API. **Para a tuning.** Você corrige o **snap** e chama de novo. Respostas dadas só em texto não substituem o snap: isso geraria drift entre o snap e a implementação.

**Trilha curta e normal.** Mudanças pequenas (1 ou 2 snaps, sem arquivo novo, sem herança, sem dados/segurança/permissões/dinheiro/API, uma camada) seguem uma trilha com menos cerimônia. Na dúvida, é a normal.

**Retomada.** O estado fica em `.std/tuning/<branch>.md`. Se o snap não mudou, retoma da tarefa pendente. Se mudou desde o plano, recomeça a partir da análise.

### `loop`: do pedido à entrega

**Quando usar:** você tem um pedido em linguagem natural: nova feature, correção de bug, melhoria, refactor ou remoção.

**O que faz:**
1. **Guarda de branch.** Na base, propõe uma branch (`feat/`, `fix/`, `chore/`) e só a cria com o seu ok.
2. **Entrevista** para fechar **Contexto** (onde o pedido existe), **Problema** (o que de fato resolver) e **Pedido** (o que fazer). Em bug, o primeiro teste reproduz o bug.
3. **Investigação** com subagentes `Explore` em paralelo (código e testes, `docs/`, `snaps/`).
4. **Fatiamento:** propõe a menor fatia que entrega valor. O resto vira próximas fatias, **cada uma em nova conversa**.
5. **Design system:** se há interface, compara com os componentes existentes e propõe novos quando faz sentido.
6. **Plano e aceite.** É o **único ponto de espera obrigatório**.
7. **Com o aceite, executa até o fim**, sem pedir "posso continuar?": implementação em TDD, documentação (`snaps/` e `docs/`, com checagem anti-drift), suíte completa, cobertura, revisão independente, commits e relatório. Só para se tiver dúvida que dependa de você, ação destrutiva ou fora do escopo, ou limite de tentativas.
8. **Ajustes pós-entrega:** correções dentro da fatia seguem nesta conversa; um pedido novo merece conversa nova.

Dúvidas que o projeto resolve viram **premissas** registradas e aparecem no relatório final. O estado fica em `.std/loop/<branch>.md`.

### `design-system`: fundação e componentes

**Quando usar:** o projeto **tem frontend** e você quer criar o design system ou um componente novo. Projeto só de backend: a skill recusa.

**Dois modos**, escolhidos no diagnóstico:
- **Fundação** (ainda sem showcase ou com tokens padrão do Shadcn): entrevista sobre produto, personalidade (três adjetivos a favor e um contra), referências (aceita imagens e sites), marca, densidade e modo escuro. Propõe **2 ou 3 direções visuais** contrastantes, uma segura e uma menos óbvia, evitando o visual genérico. Depois monta tokens, cores, tipografia e componentes básicos.
- **Novo componente** (design system existente): ajuda a pensar API, estados, casos de borda, teclado, leitores de tela e responsividade. Em componentes complexos (tabela editável, calendário, upload, wizard), lista antes as decisões que precisam ser tomadas, com opções e recomendação.

**Fluxo:** só implementa depois do seu consentimento. Cada componente ganha uma página no showcase, com teste antes do código. Depois atualiza `docs/` e `snaps/`. Exige o ambiente Docker de pé (se faltar, propõe montá-lo antes do primeiro código). Pode alterar o ambiente Docker, nunca `deploy/`.

### `audit`: auditoria periódica

**Quando usar:** fim de sprint, revisão geral, antes de uma entrega importante. **É cara** (muitos subagentes) e não é de uso diário.

**O que faz:**
1. **Escopo:** projeto todo (padrão), pastas específicas ou `desde <ref|data>`. A análise de convergência entre fatias sempre olha o todo.
2. **Fatiamento:** divide o projeto em fatias de até ~5.000 linhas ou ~60 arquivos e **mostra o custo estimado** antes de gastar subagentes. É o primeiro ponto de espera.
3. **Varredura** em ondas, somente leitura: segurança (endpoints sem proteção ou sem checagem de dono, validação frágil, injeção/XSS, vazamento de segredos e dados, dependências vulneráveis), duplicação, funções e classes com responsabilidade demais, performance, testes inúteis ou repetidos, aderência a `docs/`; convergência e reaproveitamento entre fatias; cobertura e estilo de `snaps/` e `docs/`.
4. **Verificação:** achados de prioridade alta passam por uma tentativa adversarial de refutação.
5. **Relatório** em `.std/audit/<data>-relatorio.md`: plano prioritário, plano de baixa prioridade, decisões para o tutor, pontos positivos e o que não foi coberto. Achados de segurança críticos ou altos sempre abrem o relatório.
6. **Aprovação:** você escolhe executar todo o plano prioritário, itens específicos, prioritário + baixa prioridade, ou nada (o relatório já é uma entrega válida).
7. **Execução** (só o aprovado), em branch própria, com árvore limpa, **suíte verde antes de refatorar**, linha de base de testes e cobertura, revisor independente e commits granulares.

**Limites:** corrige a forma de `snaps/` e o conteúdo de `docs/`. Divergência entre snap e código é decisão sua, nunca é resolvida sozinha. Bugs encontrados vão para a `loop` ou a `tuning`. Correção que muda quem acessa o quê também vira decisão sua.

## Conceitos que aparecem em todas as skills

### A branch base

`/wbrain-std:config` grava em `.std/config.json` a branch contra a qual o diff é calculado (`main`, `master`, `develop`...). As skills nunca produzem nela, nem em `main`/`master` nem com HEAD destacado: quando você está numa delas, o agente propõe um nome de branch no padrão de `docs/guidelines/git.md` e só cria com o seu ok.

**Sem `.std/config.json`, `loop`, `tuning`, `snaps`, `onboard`, `design-system` e `audit` recusam** e mandam rodar `/wbrain-std:config`. O arquivo é local de cada pessoa, e `.std/` fica no `.gitignore`.

### Pasta `.std/` (estado local)

Guarda a configuração e a memória das skills de longa duração, fora do git:

| Caminho | Conteúdo |
|---|---|
| `.std/config.json` | branch base e versão do plugin já migrada |
| `.std/loop/<branch>.md` | estado da `loop` |
| `.std/tuning/<branch>.md` | estado da `tuning` |
| `.std/onboard/state.md` | estado do `onboard` |
| `.std/audit/` | estado e relatório da `audit` |

Se uma conversa for interrompida, chame a skill de novo na mesma branch: ela lê o estado e retoma da etapa em que parou, sem refazer o que já foi decidido.

### Pontos de decisão do humano

As skills são desenhadas para parar **só onde a decisão é sua**:

- **Aprovação do plano** (`loop`, `tuning`, `onboard`, `audit`): nada é implementado antes dela. Depois do "seguir", a `loop` vai até o fim sem novas pausas.
- **Criação de branch:** sempre com o seu ok.
- **Gravação de snaps** (`snaps`): só no fechamento e por escolha sua.
- **Migração** (`config`): só depois de mostrar o plano.
- **Decisões de produto, segurança e permissões:** voltam como pergunta, nunca como chute.

### TDD e cobertura

`docs/` é a lei de como desenvolver. As skills de implementação exigem teste primeiro (com o vermelho confirmado antes de implementar), usam testes pontuais durante o trabalho e rodam a suíte completa e a cobertura uma vez no fim. O relatório traz a evidência de TDD e os números de cobertura. No template, o mínimo é **80% de linhas e branches** (backend e frontend). Os testes ligam-se aos snaps pelo marcador `# snap:`.

### Ambiente Docker

Antes de gravar código, `loop`, `tuning` e `design-system` verificam o ambiente de desenvolvimento em Docker (compose, Dockerfiles, Makefile, healthchecks). Se estiver ausente ou incompleto, propõem montá-lo como primeira tarefa do plano. Nada é instalado na máquina local, e o `node_modules` do frontend vive em volumes.

### Validação visual

Quando a mudança toca a interface e o ambiente existe, `loop`, `tuning` e `design-system` fazem a verificação com screenshots (`@playwright/test` contra um Playwright server remoto) e o agente abre as imagens e julga. Com muitas imagens, um subagente faz a triagem e o principal confere as suspeitas e uma amostra. Sem o ambiente, a skill declara que não foi possível validar.

**Variáveis de ambiente esperadas** (definidas no ambiente onde o agente roda, não no projeto):

| Variável | Papel |
|---|---|
| `PW_TEST_CONNECT_WS_ENDPOINT` | Endereço do Playwright server remoto (ex.: `ws://playwright:3000/`). **É o sinal de que o recurso existe:** com ela, a validação visual é **obrigatória** em mudança de interface; sem ela, a skill diz no relatório que não foi possível. |
| `PLAYWRIGHT_VERSION` | Versão do servidor. O `@playwright/test` do cliente é fixado **exatamente** nela (senão, erro `428`). |
| `PW_TEST_CONNECT_EXPOSE_NETWORK` | Opcional. `*` faz o navegador remoto usar a rede do cliente, para acessar o app pelo nome do compose (ex.: `http://nginx:2381`). |
| `PW_TEST_CONNECT_HEADERS` | Opcional. Cabeçalhos enviados na conexão. |

Confira no terminal do agente: `echo $PW_TEST_CONNECT_WS_ENDPOINT $PLAYWRIGHT_VERSION`. As duas primeiras precisam estar preenchidas.

**O que a skill faz com isso, e quando** (só em pedido que toca interface):

1. **Checagem no começo.** Antes do plano, o agente principal roda no seu próprio shell `echo` das variáveis e confere a camada `e2e` do projeto. O resultado vira o estado `visual:`, gravado no arquivo de estado e no resumo do plano:
   - `disponível`: `PW_TEST_CONNECT_WS_ENDPOINT` preenchida e camada presente. A validação visual é **obrigatória**.
   - `camada ausente`: o endpoint existe, mas o projeto não tem o **cliente** (`src-frontend/e2e/`, serviço `e2e` do compose, alvo `make screenshot`). A montagem vira tarefa do plano, aprovada junto com ele, e cobre `loop`, `tuning` e `design-system`. Hoje a camada cobre apps sem login/dados.
   - `indisponível`: sem endpoint. Nada é montado e o relatório diz que não foi possível.
2. **Durante a implementação.** Com `disponível`, cada tarefa de interface termina com uma **captura rápida** (uma rota, um tamanho, um tema) que o agente abre antes da próxima tarefa.
3. **No fim do ciclo.** A validação visual é a **última tarefa do plano**, depois de testes verdes, cobertura e lint: o mínimo de capturas (`make screenshot route=...`, claro/escuro; em layout, `sizes=all`), abrir as imagens, ler os sinais (erro de JS, `console.error`, requisição falha, overflow), corrigir e gerar de novo.
4. **Relatório.** Traz sempre a linha de validação visual: `verificada` (rotas, temas, tamanhos e o que **não** foi verificado), `não possível` (com o motivo) ou `não se aplica`.

Se uma skill não usou o Playwright, abra o arquivo de estado (`.std/loop/<branch>.md`) e veja o campo `visual:`. `indisponível` com a variável definida no host indica que ela não chega ao shell do agente. `camada ausente` indica que falta montar o cliente. Confira também se `docs/guidelines/visual-validation.md` e `docs/testing/visual.md` existem (projetos antigos podem não ter; rode `/wbrain-std:config`).

### Commits

As mensagens seguem `<tipo>(escopo): descrição` (tipo em inglês, descrição no idioma do tutor, no presente do indicativo, ~72 caracteres, corpo com o porquê). Quando uma skill ajudou, o rodapé leva `Assisted-by: wbrain-std:<skill> <versão>`. Se o projeto já usa outra convenção, a dele prevalece. As skills nunca usam `--no-verify` e não fazem push sem pedido.

## Dúvidas frequentes

**A skill recusou dizendo `CONFIG AUSENTE`.** Rode `/wbrain-std:config`.

**A `tuning` recusou com "diff fora de `snaps/`".** A branch tem código ou outros arquivos alterados. Integre esse trabalho à base e rode a tuning numa branch nova só com os snaps, leve só os snaps para uma branch nova a partir da base, ou use a `loop`.

**A `tuning` parou com "bloqueado".** Há ambiguidade que o agente não pode decidir sozinho. Ela lista cada dúvida com `arquivo:linha`. Corrija o **snap** e chame a skill de novo.

**A `init` recusou porque a pasta não está vazia.** É proposital: ela nunca sobrescreve nem mescla. Esvazie a pasta (ou use o `onboard`, se já há um projeto).

**Atualizei o plugin e as skills se comportam diferente.** Rode `/wbrain-std:config` no projeto para aplicar migrações pendentes e leia o [CHANGELOG.md](CHANGELOG.md).

**O pedido é grande.** Aceite o fatiamento da `loop`. Uma fatia por conversa deixa a revisão mais fácil e o contexto menor.

**Posso usar só uma skill?** As skills referenciam umas às outras por caminho relativo, por isso são distribuídas juntas num único plugin. Você usa as que quiser, mas todas precisam estar instaladas.

## Estrutura do repositório

```
.claude-plugin/marketplace.json     # catálogo
plugins/wbrain-std/
├── .claude-plugin/plugin.json
├── evals/                          # casos de teste das skills
└── skills/
    ├── init/ config/ snaps/ loop/ tuning/
    ├── onboard/ design-system/ audit/
    └── shared/                     # regras, scripts e templates comuns
```

## Contribuindo

Veja [CONTRIBUTING.md](CONTRIBUTING.md). Mudanças que exigem migração em projetos existentes também precisam de entrada em `shared/migrations.md`, de um eval e do `CHANGELOG.md`.
