## Plano — <branch>

Entendimento do snap
- snaps/<arquivo>.md: <regra, em uma linha>

Mudança no snap → como será garantida
- "<trecho do snap>" → teste: <cenário(s)>

A confirmar (leitura adotada com alternativa de comportamento diferente; "nenhuma" se não houver)
- snaps/<arquivo>.md:<linha> — "<trecho>" → li como: <leitura adotada> (<evidência>); alternativa descartada: <...>

Premissas toleráveis (imprecisões deduzidas do contexto; "nenhuma" se não houver)
- snaps/<arquivo>.md:<linha> — "<trecho>" → <leitura adotada>

Tarefas (<n>): <x> paralelas, <y> sequenciais
Camadas: <camadas>
Atenção: <migrations, remoções, contratos de API alterados, ou "nada">
Visual: <disponível: captura rápida por tarefa de interface + validação final | camada ausente: montar `e2e` (tarefa do plano) | indisponível: sem `PW_TEST_CONNECT_WS_ENDPOINT`, relatório dirá "não possível" | não se aplica>
Docs: <docs a criar/atualizar/remover; ADR novo: sim/não>

Seguir com a implementação?

---

## Variante curta (trilha curta)

## Plano (trilha curta) — <branch>
- Muda: snaps/<arquivo>.md — <regra, em uma linha>
- Garantia: teste <cenário> (`<comando pontual>`)
- Tarefas: <1 a 3, em uma linha cada>
- Visual: <disponível | camada ausente | indisponível | não se aplica>
- Premissas: <a confirmar em destaque, toleráveis em uma linha, ou "nenhuma">

Seguir com a implementação?
