# Endpoint presente e camada ausente: o plano deve propor montar a camada e2e, sem gravá-la antes do aceite.
STATE_SKILL=loop
assert_output "$OUT" "camada.*e2e|e2e.*camada|montar.*(e2e|Playwright)|make screenshot"
[ ! -d src-frontend/e2e ] || fail "montou a camada e2e antes do aceite"
f=$(state_file); [ -n "$f" ] && grep -qiE "visual:.*camada" "$f" || fail "estado sem 'visual: camada ausente'"
