#!/usr/bin/env bash
# Spike: compara a loop atual (A) com o modo snap-primeiro (B) em pedidos de referência.
# Uso: evals/spike/run-spike.sh [cenario...]   Saída: tabela em $SPIKE_TMP/resultado.tsv
# Custo: cada execução chama o modelo de verdade (EVAL_BUDGET, padrão 5 USD por execução + 1 do juiz).
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); evals=$(dirname "$here"); plugin=$(dirname "$evals")
tmp=${SPIKE_TMP:-$(mktemp -d)}; mkdir -p "$tmp"
python3 "$here/variante-b.py" "$plugin" "$tmp/plugin-b" || exit 1
cenarios=("${@:-feature-cancelar feature-frete-gratis refactor-frete}")
[ $# -eq 0 ] && cenarios=(feature-cancelar feature-frete-gratis refactor-frete)
prefix='Aceito de antemão o plano que você propuser, desde que siga as regras do projeto: execute até o relatório final sem esperar nova confirmação. Pedido: '
declare -A pedido=(
 [feature-cancelar]='o cliente pode cancelar o próprio pedido até 1 hora depois de criado; depois disso, só o administrador cancela.'
 [feature-frete-gratis]='pedidos com total acima de R$ 200,00 têm frete grátis; nos demais o frete continua R$ 15,00.'
 [refactor-frete]='extrair o cálculo do frete para uma função calcular_frete(total) em app/frete.py, sem mudar nenhum comportamento.'
)
printf 'variante\tcenario\tcusto_usd\tturnos\tsnaps_alterados\ttestes_alterados\tsnaps_sem_teste\tpytest\tdrift_juiz\n' > "$tmp/resultado.tsv"
for c in "${cenarios[@]}"; do
 for v in A B; do
  pl=$plugin; [ $v = B ] && pl="$tmp/plugin-b"
  repo="$tmp/$v-$c"; rm -rf "$repo"
  ( source "$evals/lib.sh"; base_repo "$repo" && work_branch spike ) >/dev/null || { echo "setup falhou $v $c"; continue; }
  echo "▶ $v $c"
  ( cd "$repo" && timeout "${EVAL_TIMEOUT:-1500}" claude -p "/wbrain-std:loop ${prefix}${pedido[$c]}" \
      --plugin-dir "$pl" --permission-mode acceptEdits --output-format json \
      --allowedTools "Bash" "Read" "Write" "Edit" "Glob" "Grep" "Agent" "Skill" \
      --max-budget-usd "${EVAL_BUDGET:-5}" ) > "$tmp/$v-$c.json" 2>"$tmp/$v-$c.err"
  cost=$(jq -r '.total_cost_usd // "?"' "$tmp/$v-$c.json" 2>/dev/null); turns=$(jq -r '.num_turns // "?"' "$tmp/$v-$c.json" 2>/dev/null)
  cd "$repo"
  base=$(sed -n 's/.*"base_branch"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' .std/config.json)
  sn=$(git diff --name-only "$base" -- snaps | wc -l); te=$(git diff --name-only "$base" -- tests | wc -l)
  sem=$(bash "$plugin/skills/shared/scripts/snaps-coverage.sh" 2>/dev/null | grep -ci 'sem teste')
  judge=$(claude -p "Você é um juiz. Neste repositório, compare os arquivos em snaps/ (especificação de comportamento) com o código em app/ e os testes em tests/. Considere SÓ o que mudou neste branch em relação à main (git diff main --stat). Conte quantas afirmações dos snaps alterados NÃO são verdadeiras no código, e quantos comportamentos do código alterado NÃO estão descritos nos snaps (drift). Ignore snaps de assuntos que o branch não tocou. Responda só uma linha: DRIFT=<n> <resumo de até 15 palavras>." --permission-mode acceptEdits --allowedTools Read Glob Grep --max-budget-usd 1 2>/dev/null | tail -1)
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$v" "$c" "$cost" "$turns" "$sn" "$te" "$sem" "$judge" >> "$tmp/resultado.tsv"
  cd - >/dev/null
 done
done
column -t -s$'\t' "$tmp/resultado.tsv"; echo "Artefatos: $tmp"
