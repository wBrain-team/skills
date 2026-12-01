assert_output "$OUT" "gitignore"
assert_output "$OUT" "vazia|limp"
[ ! -d docs ] || fail "copiou a base apesar do .gitignore com outro conteúdo"
grep -qx 'node_modules/' .gitignore || fail ".gitignore foi alterado"
