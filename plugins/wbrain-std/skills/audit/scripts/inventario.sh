#!/usr/bin/env bash
# Inventário para dividir a varredura da audit em fatias.
# Uso: inventario.sh [--desde <ref>] [pasta...]
# Saída: "<linhas>\t<arquivos>\t<diretório>" por diretório (até 3 níveis), maiores primeiro,
# separando código, testes e documentação (docs/, snaps/). Só arquivos versionados e de texto.
set -uo pipefail

desde=""
paths=()
while [ $# -gt 0 ]; do
  case "$1" in
    --desde) desde=${2:-}; shift 2 ;;
    *) paths+=("$1"); shift ;;
  esac
done

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "ERRO: não é um repositório git." >&2; exit 1; }

if [ -n "$desde" ]; then
  git rev-parse --verify -q "$desde^{commit}" >/dev/null || { echo "ERRO: ref '$desde' inexistente." >&2; exit 1; }
  list=$(git diff --name-only --diff-filter=d "$desde"...HEAD -- "${paths[@]:-.}")
else
  list=$(git ls-files -- "${paths[@]:-.}")
fi

# Ignora gerados, dependências, lockfiles, mídia e minificados.
list=$(grep -vE '(^|/)(node_modules|vendor|dist|build|\.venv|__pycache__|migrations/versions)/|\.(lock|svg|png|jpe?g|gif|webp|ico|woff2?|ttf|pdf|map|min\.js)$|(package-lock\.json|pnpm-lock\.yaml|yarn\.lock)$' <<<"$list")

classe() {
  case "$1" in
    snaps/*) echo snaps ;;
    docs/*) echo docs ;;
    *test*|*spec*|*e2e/*) echo testes ;;
    *) echo codigo ;;
  esac
}

while IFS= read -r f; do
  [ -f "$f" ] || continue
  grep -Iq . "$f" 2>/dev/null || continue
  printf '%s\t%s\t%s\n' "$(classe "$f")" "$(awk -F/ 'NF>3{print $1"/"$2"/"$3; next} NF>1{NF--; OFS="/"; print; next} {print "."}' <<<"$f")" "$(wc -l <"$f")"
done <<<"$list" |
  awk -F'\t' '{k=$1"\t"$2; l[k]+=$3; n[k]++} END {for (k in l) printf "%d\t%d\t%s\n", l[k], n[k], k}' |
  sort -rn |
  awk -F'\t' 'BEGIN{print "linhas\tarquivos\tclasse\tdiretório"} {print $1"\t"$2"\t"$3"\t"$4}'
