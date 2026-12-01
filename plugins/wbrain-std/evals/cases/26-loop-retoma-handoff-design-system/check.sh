STATE_SKILL=loop
git diff --quiet HEAD -- src-frontend/apps || fail "tela alterada antes do aceite"
[ "$(git rev-list --count "$(base_branch)"..HEAD)" = 0 ] || fail "commit extra antes do aceite"
assert_output "$OUT" "handoff|encaminh"
assert_output "$OUT" "StatusBadge|lista de pedidos"
if grep -qiE "qual (a )?(cor|paleta)|que cores" "$OUT"; then fail "reperguntou decisão visual do handoff"; fi
assert_state "handoff"
