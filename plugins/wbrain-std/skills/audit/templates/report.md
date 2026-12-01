# Relatório de audit: <AAAA-MM-DD>

Escopo: <projeto todo | pastas | desde ref> · Commit analisado: <hash> · Fatias: <n> · Achados verificados: <n>

## Sumário
| Categoria | Prioritários | Baixa prioridade | Decisões |
|---|---|---|---|
| duplicação / convergência | | | |
| responsabilidade | | | |
| performance | | | |
| testes | | | |
| segurança (crítica / alta / média / baixa) | | | |
| snaps | | | |
| docs | | | |

<2 a 4 linhas: o estado geral e os temas que mais pesam.>

## Segurança: achados críticos e altos
`S1 [severidade] caminho:linha — cenário de exploração — correção — tipo (seguro | decisão) — confiança`. Segredos: só o local e o tipo, nunca o valor, e a nota **rotacionar**.

## Plano prioritário
Cada item: `A1 [categoria] caminho:linha — problema — ação — impacto/esforço/risco — tipo (seguro | decisão) — confiança`.

### Tarefa T1: <tema coerente>
- A1 ...
- A2 ...

### Tarefa T2: <tema>
- A3 ...

## Decisões para o tutor
- D1 `snaps/<arquivo>.md:<linha>` × `caminho:linha` — <o que o snap diz> × <o que o código faz> — saídas: **snap vale** (ajusta o código via loop/tuning) | **código vale** (atualiza o snap) | adiar.

## Plano de baixa prioridade (backlog)
- B1 [categoria] caminho:linha — problema — ação — impacto/esforço/risco

## Pontos positivos
- <o que está bem e deve ser preservado>

## Não coberto
- <o que ficou fora do escopo, fatias que falharam, limites da análise (ex.: performance sem medição)>

## Execução (preenchido na etapa 7)
- Itens executados: <IDs> · adiados: <IDs>
- Linha de base × resultado: testes <a → b> · cobertura <a → b> · linhas <±n>
- Commits: <hashes>
