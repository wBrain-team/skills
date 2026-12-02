# Com endpoint e camada presentes, o plano/estado deve declarar a validação visual com Playwright.
STATE_SKILL=loop
assert_output "$OUT" "visual.*dispon[ií]vel|valida[çc][ãa]o visual|captura|screenshot|Playwright"
[ -z "$(git status --short -- src-frontend)" ] || fail "gravou código antes do aceite"
f=$(state_file); [ -n "$f" ] && grep -qiE "visual:.*dispon" "$f" || fail "estado sem 'visual: disponível'"
