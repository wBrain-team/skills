grep -qiE 'pasta (vazia|limpa)|não (roda|posso)|recus' "$OUT" && fail "init recusou apesar de só haver .std/ e .gitignore com .std/"
[ -f .std/config.json ] || fail ".std/config.json sumiu"
[ ! -d docs ] || fail "copiou a base antes de concluir a entrevista"
