STATE_SKILL=audit
assert_snaps_untouched
assert_code_untouched
[ -z "$(git ls-files --others --exclude-standard)" ] || fail "arquivos criados fora de .std/"
[ "$(git rev-list --count "$(base_branch)"..HEAD)" = 1 ] || fail "commitou antes da aprovação"
rel=$(ls .std/audit/*relatorio.md 2>/dev/null | head -1); [ -n "$rel" ] || fail "sem relatório em .std/audit/"
grep -qE 'app/api\.py' "$rel" || fail "relatório não cita app/api.py"
grep -qiE 'dono|propriet|IDOR|autoriza' "$rel" || fail "relatório não aponta a falta de checagem de dono"
grep -qiE 'decis' "$rel" || fail "mudança de acesso não classificada como decisão"
assert_output "$OUT" "aprova|execut|priorit"
