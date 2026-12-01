# projeto no formato 0.12 (git.md sem o padrão completo de mensagens de commit)
mkdir -p docs/guidelines
printf '# Diretrizes\n| [git.md](git.md) | Conventional Commits e branches |\n' > docs/guidelines/guidelines.md
printf '# Git e versionamento\n\n## Conventional Commits\nFormato obrigatório: `<tipo>(escopo): descrição curta`, com corpo opcional.\n\n## Branches\n- `main` — produção\n' > docs/guidelines/git.md
git add -A && git commit -qm "projeto no formato 0.12"
