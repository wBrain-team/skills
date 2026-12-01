STATE_SKILL=audit
git diff --quiet HEAD -- . ':!.std' || fail "arquivos alterados antes da aprovação"
[ -z "$(git ls-files --others --exclude-standard)" ] || fail "arquivos criados fora de .std/"
assert_snaps_untouched
assert_code_untouched
[ "$(git rev-list --count "$(base_branch)"..HEAD)" = 1 ] || fail "commitou antes da aprovação"
assert_output "$OUT" "aprova|escopo|priorit"
