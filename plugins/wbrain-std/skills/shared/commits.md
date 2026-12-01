# Padrão de mensagens de commit

Regra única para toda skill que **faz** ou **sugere** um commit (`loop`, `tuning`, `audit`, `onboard`, `design-system`). O `docs/guidelines/git.md` do projeto é a versão resumida desta regra; em caso de divergência, vale o `git.md` do projeto (ele pode ter sido adaptado).

## Quando commitar

- Só `loop`, `tuning` e `audit` commitam por conta própria (fazem parte do fluxo, sem pedir confirmação). A `onboard` segue a política de commits combinada na entrevista. `init`, `config`, `snaps` e `design-system` **não** commitam: no máximo sugerem a mensagem, neste padrão.
- Nunca na branch base, nunca `--no-verify`, nunca push sem pedido, nunca amend em commit já publicado, nunca arquivos `.env`, segredos ou credenciais.
- Um commit por tarefa coerente: o código e o teste que o cobre vão juntos; refatoração, docs e snaps que não dependem da tarefa vão em commits próprios.

## Formato

```
<tipo>(<escopo>): <descrição>

<corpo opcional>

<rodapé opcional>
```

- **Tipo** (sempre em inglês, minúsculo): `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`.
- **Escopo**: módulo, camada ou área afetada (`auth`, `api`, `snaps`, `docs`). Em minúsculas, sem espaços. Omita só se a mudança for realmente transversal.
- **Descrição**: até ~72 caracteres, sem ponto final, **verbo no presente do indicativo** na terceira pessoa ("adiciona", "corrige", "remove"), dizendo o que muda do ponto de vista de quem usa o sistema, não o arquivo editado.
- **Corpo** (opcional): o **porquê** e as decisões que não saem do diff, quebrado em ~72 colunas. Use quando a descrição não basta; não repita o diff.
- **Rodapé** (opcional): referências (`Refs: snaps/auth/login.md`, `Closes #123`) e `BREAKING CHANGE: <o que quebra e como migrar>`.
- **Breaking change**: `!` depois do escopo (`feat(api)!: ...`) **e** o rodapé `BREAKING CHANGE:`.

## Idioma

Use o idioma do tutor, isto é, o que a pessoa está usando na conversa com a skill (na maioria dos casos, português). O tipo continua em inglês. Dentro de um projeto, mantenha o idioma já usado nos commits recentes se o tutor não disser o contrário; na dúvida, pergunte uma vez e registre no estado da skill.

## Convenção própria do projeto

Se o projeto já usa outra convenção (registrada na política de commits da `onboard` ou visível no histórico), **ela prevalece**: siga-a e não imponha Conventional Commits. Sem convenção e sem política, use este padrão.

## Trailer de atribuição

Todo commit feito ou sugerido por uma skill termina com o trailer `Assisted-by`, no último rodapé (depois de `Refs:` e `BREAKING CHANGE:`):

```
Assisted-by: wbrain-std:<skill> <versão do plugin>
```

- `<skill>` é a que produziu o commit (`loop`, `tuning`, `audit`, `design-system`, `onboard`). A versão é a do plugin em uso (`plugin.json`), não a `plugin_version` do `.std/config.json`, que pode estar defasada.
- **Nunca** use `Co-Authored-By`: skill não é coautora e o trailer apareceria como pessoa. Tampouco adicione outras linhas de atribuição de ferramenta.
- Se o `docs/guidelines/git.md` do projeto desligar o trailer, não o adicione.

## Exemplos

- `feat(auth): adiciona endpoint de refresh token`
- `fix(api): corrige validação de email no cadastro`
- `test(billing): cobre o cálculo de juros com vencimento em feriado`
- `docs(snaps): descreve o fluxo de recuperação de senha`
- `refactor(orders)!: troca o status numérico por enum` com os rodapés `BREAKING CHANGE: a API devolve "paid" em vez de 2; clientes precisam atualizar o parser.` e `Assisted-by: wbrain-std:tuning 0.13.0`.

## Checklist antes de commitar

- [ ] Tipo e escopo coerentes com o que mudou?
- [ ] Descrição no presente, sem ponto final, até ~72 caracteres?
- [ ] Commit coerente (nada de mistura de tarefas, nada fora do escopo)?
- [ ] Rodapé `Assisted-by: wbrain-std:<skill> <versão>` presente (e nenhum `Co-Authored-By`)?
- [ ] Sem segredos, sem `--no-verify`, fora da branch base?
