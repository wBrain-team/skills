# projeto no formato 0.17: AGENTS.md com a regra da fonte da verdade, sem a exceção
cat >> AGENTS.md <<'EOT'

Protocolo:
- A `fonte da verdade` deste projeto está em `./snaps`.
- Um agente só pode modificar a `fonte da verdade` com aprovação explícita do tutor humano.
- Skills específicas podem impor restrições próprias: siga sempre as instruções da skill em execução.
EOT
git add -A && git commit -qm "projeto no formato 0.17"
