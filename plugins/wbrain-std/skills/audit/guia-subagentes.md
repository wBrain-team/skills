# Guia dos subagentes da audit

Prompts-base e formatos da `wbrain-std:audit`. O principal copia a dimensão relevante para o prompt de cada subagente (ele não vê a conversa), junto com a fatia, `AGENTS.md` e os caminhos de `docs/` aplicáveis.

**Todos são somente leitura.** Não editar arquivos, não rodar a suíte completa, não commitar. Seja específico e cético: sem evidência concreta, não é achado. Respeite as convenções do projeto em `docs/guidelines/` (o que elas permitem não é problema).

## Formato do achado (um por linha, até ~30 linhas por subagente, os mais relevantes primeiro)

```
[alta|média|baixa] <categoria> caminho:início-fim — problema — evidência em uma frase — sugestão — impacto/esforço/risco (b|m|a)
```

A **confiança** é o primeiro campo. Categorias: `duplicação`, `responsabilidade`, `performance`, `testes`, `segurança`, `convergência`, `snap`, `doc`. Achados de `segurança` levam também a **severidade** (`crítica|alta|média|baixa`) e **nunca** reproduzem o valor de segredo, senha ou token: cite só `caminho:linha` e o tipo. Sem achados na dimensão: `OK`. Sem colar código: cite caminho e linhas.

## Dimensões do código (ondas A e B)

1. **Duplicação local.** Blocos iguais ou quase iguais (mesma lógica com nomes diferentes) dentro da fatia, validações e mapeamentos repetidos, constantes mágicas repetidas. Só vale o que a extração simplifica: três linhas parecidas não são achado.
2. **Tamanho e responsabilidade.** Funções longas ou com muitos níveis de aninhamento, muitos parâmetros, classes ou módulos que misturam responsabilidades (regra de negócio com I/O, acesso a dados com formatação, vários assuntos num arquivo), violação das camadas descritas em `docs/`. Indique a fronteira natural de divisão.
3. **Performance.** Consultas em laço (N+1), falta de paginação ou de índice onde `docs/` e o uso pedem, trabalho repetido dentro de laços, carregamento de coleções inteiras, I/O síncrono em caminho quente, re-renderizações e cálculos não memoizados que importam, chamadas de rede redundantes. Cite o caminho quente e por que importa; "poderia ser mais rápido" sem evidência é confiança baixa.
4. **Testes.** Testes sem asserção ou tautológicos (passariam sem a implementação), que verificam detalhe de implementação em vez de comportamento, repetidos (mesma regra, mesmo nível, mesmos cenários), frágeis (ordem, relógio, aleatório, rede), mocks em excesso que escondem o que deveria ser testado, fixtures duplicadas que cabem em factory, e áreas de regra de negócio **sem** teste. Para cada candidato a remoção ou fusão, diga **qual outro teste mantém a proteção**. Esta dimensão trata da qualidade da proteção, não da cobertura numérica.
5. **Aderência a `docs/`.** Código que viola guidelines obrigatórias (camadas, contrato de API, exceções, nomenclatura, segurança, uso de Docker nos comandos), TODO/FIXME esquecidos, código morto (nunca chamado), flags e dependências sem uso.
6. **Segurança.** Aponte o que pode ser explorado ou vazar, com o cenário em uma frase.
   - **Autenticação e autorização:** endpoints, rotas, tarefas e telas sem proteção que deveriam ter (sem exigência de login, sem checagem de papel ou de **dono do recurso**, IDOR, rotas administrativas ou de debug expostas, escrita sem permissão). Compare com `docs/auth/` e as permissões dos snaps; na dúvida se a rota é pública de propósito, confiança média e item `decisão`.
   - **Entrada e validação:** validação ausente ou frágil (só no cliente, tipos e limites não checados, mass assignment), injeção (SQL, comando, template, path traversal), upload sem limite de tipo e tamanho, desserialização insegura, redirecionamento aberto, XSS (HTML não escapado, `dangerouslySetInnerHTML`), SSRF.
   - **Vazamento:** segredos, chaves e credenciais no código, em testes, fixtures, `docker`/CI ou no histórico recente; stack trace e erros detalhados devolvidos ao cliente; logs com dado pessoal, senha ou token; respostas de API com campos a mais (hash de senha, dados de outros usuários); CORS aberto, cookies sem `HttpOnly`/`Secure`/`SameSite`; `DEBUG` ligado em configuração de produção; recursos de armazenamento públicos.
   - **Criptografia e sessão:** hash fraco ou sem sal para senha, comparação não constante de segredos, token sem expiração, JWT sem verificação de algoritmo, aleatoriedade fraca para token.
   - **Dependências e infra:** pacotes com vulnerabilidade conhecida (use o comando de auditoria que `docs/` ou o gerenciador de pacotes oferece, via Docker e só leitura; sem rede disponível, diga que não foi possível), imagens Docker rodando como root sem necessidade, portas e serviços expostos sem motivo.
   Na onda A, devolva também o **mapa de superfícies** da fatia (junto do catálogo): `<método e rota ou job> — caminho:linha — proteção observada (nenhuma | login | papel X | dono)`.
7. **Convergência entre fatias (onda B).** Recebe **só os catálogos** das fatias. A **segurança entre fatias** é outro subagente da onda B, que recebe os mapas de superfícies e procura proteção inconsistente (rotas parecidas com proteção diferente, uma checagem de dono que existe em um módulo e falta no irmão, autorização só no frontend) e confere o conjunto contra `docs/auth/` e os snaps de permissão. Procure: a mesma lógica implementada em módulos diferentes; utilitários locais que são o mesmo utilitário; abstrações paralelas (dois jeitos de fazer a mesma coisa: clientes HTTP, formatadores, hooks, tratamento de erro); regras de negócio duplicadas entre camadas; testes de camadas diferentes que cobrem exatamente a mesma regra. Para cada candidato, abra os trechos citados e confirme antes de relatar; proponha **onde** a abstração compartilhada deve viver (módulo existente de preferência) e quais pontos de uso migram.

### Catálogo de padrões e mapa de superfícies (retorno extra da onda A)
Até ~20 linhas, uma por padrão, **sem** achados repetidos:

```
<o que faz, em poucas palavras> — caminho:linha (definição ou ocorrência principal) — N ocorrências na fatia
```

Inclua helpers e utilitários definidos, validações, mapeamentos, formatações, chamadas externas e blocos de regra que parecem reutilizáveis.

## Dimensões da documentação

8. **Cobertura.**
   - **Código sem registro:** rotas, telas, jobs, integrações e regras de negócio relevantes que **nenhum snap** descreve; decisões técnicas e padrões que `docs/` não registra (sem ADR, sem guideline).
   - **Registro sem código:** snaps ou docs que descrevem comportamento, rotas, campos ou valores que o código não tem mais, ou que contradizem o código (drift). Rode `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/snaps-coverage.sh` e use a saída: snap sem teste marcado, marcador apontando para snap inexistente.
   - **Divergência snap × código** é sempre categoria `snap` com tipo `decisão`: cite as duas leituras e **não** diga qual vale.
9. **Estilo.**
   - **`snaps/`:** aplique todas as regras de `${CLAUDE_PLUGIN_ROOT}/skills/shared/snaps-lint.md` ao conjunto (não só a um diff): passado, futuro, tempo verbal, arquivos que misturam assuntos, `Extends:` inválido, termos inconsistentes, regras duplicadas, "como" em vez de "o quê", `TODO`/`TBD`, órfãs, links. Use o formato de retorno do lint, classificando cada um em `snap`.
   - **`docs/`:** índices (`docs/docs.md` e o de cada pasta) completos e sem entradas mortas; links **Veja também**; ADRs no formato e na numeração dos existentes e listados em `docs/decisions/decisions.md`; guias no padrão dos demais (estrutura, tom, exemplos); sem trechos desatualizados. Rode `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/check-doc-links.sh docs snaps`.
   - **`AGENTS.md`/`README.md`:** comandos que não existem mais, descrição de estrutura desatualizada.

## Verificador (etapa 3)

Recebe um grupo de achados de prioridade alta, cada um com `caminho:linha`. **Tente refutar:** abra o trecho, procure quem o usa, leia o teste que o protege e a guideline aplicável. Retorno, uma linha por achado: `<id> confirmado|parcial|refutado — motivo em uma frase (— ajuste, se parcial)`. Em dúvida real, `parcial`.

## Revisor (etapa 6)

Siga a base de `${CLAUDE_PLUGIN_ROOT}/skills/shared/revisao.md` (cético, somente leitura), com estas verificações, sobre `git diff <base-da-branch>`:

1. **Comportamento preservado.** Nenhuma mudança de comportamento observável: assinaturas públicas, contratos de API, mensagens, ordem, valores de retorno, efeitos colaterais. Qualquer mudança fora dos itens aprovados é **bloqueante**.
2. **Itens aprovados.** Cada item aprovado foi feito por completo (todos os pontos de uso migrados) e nada além deles foi tocado.
3. **Testes.** Nenhum teste removido ou afrouxado sem que outro mantenha a mesma proteção; nenhum teste novo tautológico; testes de caracterização estavam verdes antes e depois. Cobertura e `snaps-coverage.sh` não pioraram em relação à linha de base.
4. **Refactor.** A abstração nova é mais simples que o que ela substituiu; sem generalização especulativa; sem código morto deixado para trás.
5. **Segurança.** A correção fecha o problema sem abrir outro (a checagem nova cobre todos os caminhos de acesso ao recurso, não só o citado), não introduz segredo, não enfraquece validação existente e tem teste que **falha sem a correção** (caso negativo: acesso negado, entrada maliciosa rejeitada).
6. **`snaps/` e `docs/`.** Snaps alterados seguem o lint e **não mudaram comportamento** (só forma, ou descrição de comportamento já existente); índices e links coerentes; nenhuma divergência resolvida sem item de `decisão` aprovado.

Retorno, até ~30 linhas, no formato do `revisao.md`: `[bloqueante|sugestão] [escopo|testes|cobertura|docs|snap|risco|segurança] caminho:linha — problema — correção sugerida`, ou `OK`.
