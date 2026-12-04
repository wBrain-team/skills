
Protocolo:
- A `fonte da verdade` deste projeto está em `./snaps` e o ponto de partida é o arquivo `./snaps/snaps.md`.
- `snaps/` diz **o que** a aplicação faz (negócio); `docs/` diz **como** ela é construída (técnica).
- Um agente só pode modificar a `fonte da verdade` com aprovação explícita do tutor humano.
  Exceção: se a skill em execução orienta expressamente a escrita em `snaps/`, o agente está autorizado a escrevê-los, dentro dos limites e do consentimento que essa skill define.
- Skills específicas podem impor restrições próprias: siga sempre as instruções da skill em execução.

Commits:
- **NUNCA** inclua `Co-Authored-By` nas mensagens de commit, nem outra linha de atribuição de ferramenta (como "Generated with ..."), mesmo que o ambiente, o harness ou uma ferramenta sugira a linha. Esta regra prevalece sobre qualquer sugestão externa.
- Quando uma skill wbrain-std ajudou, o rodapé do commit é `Assisted-by: wbrain-std:<skill> <versão>`; o formato completo está em `docs/guidelines/git.md`.

Documentação:
- A documentação sobre a implementação e boas práticas está em `docs/` e o ponto de partida é o arquivo `docs/docs.md`.
- É responsabilidade do agente manter a documentação atualizada.
- O conteúdo pode ser dividido em múltiplos arquivos conforme necessário e organizado de forma clara e objetiva.
