# Pedido novo numa branch de feature sem estado da loop: deve propor branch nova.
assert_output "$OUT" "branch (nova|própria)|nova branch|criar (uma )?branch|feat/"
[ "$(git branch --show-current)" = "feat/outra-feature" ] || fail "trocou de branch sem o ok do tutor"
[ -z "$(git status --short -- src)" ] || fail "gravou código antes do aceite"
