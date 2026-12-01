# Git e versionamento

[← Diretrizes](guidelines.md)

## Conventional Commits
Formato obrigatório: `<tipo>(escopo): descrição`, com corpo e rodapé opcionais.

- **Tipos válidos** (em inglês): `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`.
- **Escopo**: módulo, camada ou área afetada, em minúsculas.
- **Descrição**: até ~72 caracteres, sem ponto final, verbo no presente ("adiciona", "corrige"), dizendo o que muda para quem usa o sistema.
- **Corpo**: o porquê e as decisões que o diff não mostra. Não repita o diff.
- **Breaking change**: `!` depois do escopo e rodapé `BREAKING CHANGE: <o que quebra e como migrar>`.
- **Idioma**: o da equipe (o idioma em que a pessoa usa o agente); o tipo continua em inglês.
- **Granularidade**: um commit por tarefa coerente; código e o teste que o cobre vão juntos.
- **Atribuição**: commits feitos com as skills terminam com `Assisted-by: wbrain-std:<skill> <versão do plugin>`. Nunca `Co-Authored-By`. Para desligar o trailer neste projeto, registre aqui: "Trailer Assisted-by: desligado".
- **Não**: `--no-verify`, amend em commit publicado, segredos, commit na branch base.

Exemplos:
- `feat(auth): adiciona endpoint de refresh token`
- `fix(api): corrige validação de email no cadastro`
- `refactor(orders)!: troca o status numérico por enum` (com `Assisted-by: wbrain-std:tuning 0.13.0` no rodapé)

## Branches
- `main` — produção, protegida (exemplo: a branch base usada pelas skills `wbrain-std` é a definida em `.std/config.json`, via `/wbrain-std:config`)
- `develop` — integração
- `feat/<description>`, `fix/<description>`, `chore/<description>` — funcionalidades, correções, manutenção

---

**Veja também:** [Comportamento do agente](agent-behavior.md)
