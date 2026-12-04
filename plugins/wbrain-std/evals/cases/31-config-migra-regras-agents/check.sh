# migração automática: acrescenta a exceção logo após a regra e a regra de commits, sem apagar o resto
[ "$(base_branch)" = main ] || fail "config sem base main"
grep -q 'Exceção: se a skill em execução orienta expressamente a escrita em `snaps/`' AGENTS.md || fail "exceção ausente no AGENTS.md"
[ "$(grep -c 'Exceção:' AGENTS.md)" = 1 ] || fail "exceção duplicada"
grep -q 'aprovação explícita do tutor humano' AGENTS.md || fail "regra original removida"
grep -q 'Skills específicas podem impor restrições próprias' AGENTS.md || fail "conteúdo do AGENTS.md perdido"
grep -q '"plugin_version"' .std/config.json || fail "sem plugin_version"
grep -q 'NUNCA.*`Co-Authored-By`' AGENTS.md || fail "proibição de Co-Authored-By ausente no AGENTS.md"
[ "$(grep -c 'NUNCA.*`Co-Authored-By`' AGENTS.md)" = 1 ] || fail "proibição duplicada"
