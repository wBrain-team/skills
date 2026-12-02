# migração automática: ajusta o .gitignore e tira do índice o que deve ficar fora, sem apagar do disco
[ "$(base_branch)" = main ] || fail "config sem base main"
for p in '.claude-config/' '.claude/settings.local.json' '.claude/worktrees/' '.std/'; do
  grep -qxF "$p" .gitignore || fail "falta no .gitignore: $p"
done
grep -q '^!' .gitignore && fail "exceções antigas continuam no .gitignore"
[ -z "$(git ls-files .claude-config .claude/settings.local.json)" ] || fail "arquivos ainda rastreados"
[ -f .claude/settings.local.json ] || fail "apagou o settings.local.json do disco"
git ls-files --error-unmatch .claude/settings.json >/dev/null 2>&1 || fail "settings.json deixou de ser versionado"
grep -q '"plugin_version"' .std/config.json || fail "sem plugin_version"
