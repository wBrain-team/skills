# Projeto vazio após a config: só .git, .std/config.json e .gitignore com ".std/".
git rm -rq . && rm -rf app tests docs snaps AGENTS.md
printf '.std/\n' > .gitignore
git add -A && git commit -qm "limpa" --allow-empty
printf "node_modules/\n" >> .gitignore
