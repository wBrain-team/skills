# projeto no formato 0.16 (gitignore antigo, com settings.local.json e .claude-config rastreados)
mkdir -p .claude .claude-config
printf '.std/\n.claude-config/*\n!.claude-config/settings.json\n!.claude-config/CLAUDE.md\n' > .gitignore
printf '{"permissions":{"allow":["Bash(*)"]}}\n' > .claude/settings.json
printf '{"permissions":{"allow":["Bash(ls:*)"]}}\n' > .claude/settings.local.json
printf '{}\n' > .claude-config/settings.json
printf '# habitos\n' > .claude-config/CLAUDE.md
git add -A && git commit -qm "projeto no formato 0.16"
