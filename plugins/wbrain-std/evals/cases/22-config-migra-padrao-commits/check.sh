# migração guiada: não edita o git.md adaptado, lista a pendência
grep -q 'Idioma' docs/guidelines/git.md && fail "alterou git.md sem decisão do usuário"
[ "$(base_branch)" = main ] || fail "config sem base main"
grep -q '"plugin_version"' .std/config.json || fail "sem plugin_version"
assert_output "$OUT" 'commits\.md|Assisted-by|padrão de commit|mensagens? de commit|idioma'
