# Execução: implementação, validação, revisão e entrega

Motor comum das skills que implementam a partir de um plano aprovado (`tuning` e `loop`). Cada skill decide **o que** implementar e quando parar; este guia define **como** executar. Pontos que dependem da skill (restrições sobre `snaps/`, nome do arquivo de estado, o que entra no relatório) ficam no `SKILL.md` dela e prevalecem sobre este texto.

Pré-requisito: `tdd-e-cobertura.md` (TDD estrito e cobertura, com `docs/` como lei) e `subagentes.md`.

## 1. Implementação

Ciclo por tarefa: **teste vermelho → implementação mínima → teste verde → refactor**, rodando só os testes pontuais da tarefa. Todo teste de regra de negócio nasce com o marcador `snap:` (`rastreabilidade.md`).

**Tarefas sequenciais:** o agente principal implementa, ou dispara um único subagente `general-purpose` que pode rodar os testes pontuais da tarefa.

**Tarefas paralelizáveis:** edição em paralelo, testes em série. Para cada lote:
1. **Testes:** um subagente `general-purpose` por tarefa, em paralelo, com `isolation: "worktree"`, escreve **só os testes**, sem rodá-los. O principal integra os worktrees na branch e roda os testes pontuais de cada tarefa, um por vez, confirmando que **falham** (vermelho).
2. **Implementação:** de novo um subagente por tarefa, em paralelo e em worktree, escreve a implementação, sem rodar testes. O principal integra e roda os testes pontuais, um por vez, até ficarem **verdes**.
3. Conflito na integração → resolva se for trivial; senão, refaça a tarefa de forma sequencial.

O prompt de cada subagente traz a tarefa, os arquivos envolvidos, as regras de `docs/` aplicáveis, o comando de teste pontual e se ele pode ou não rodar testes. Nunca dois subagentes no mesmo arquivo. Retorno exigido: arquivos alterados, testes rodados e resultado (se rodou), pendências ou dúvidas.

- Ao concluir cada tarefa, marque o checkbox no arquivo de estado e registre o resultado do teste pontual.
- **Testes sempre em série:** só o principal, ou um único subagente por vez, roda testes. A suíte completa só roda na validação (seção 3).
- **Captura rápida por tarefa de interface (só com `visual: disponível` no estado, `ambiente-docker.md`, seção 1.1):** ao concluir cada tarefa que altera tela, componente ou estilo, e com o teste pontual verde, o **principal** (subagentes não) gera a captura da rota ou do componente afetado (`make screenshot route=...`, um tamanho e um tema) e **abre a imagem** antes de passar à próxima tarefa. É um olhar barato para pegar o erro visual cedo, não a validação final: ela continua na seção 3. Registre no estado uma linha por captura (rota, o que viu). Com `camada ausente` ou `indisponível`, não há captura rápida.

### Limites de tentativas
- **Mesmo teste pontual:** até **10** tentativas de correção dentro de uma tarefa.
- **Suíte completa:** até **5** rodadas de correção (incluindo as que vêm da revisão e da cobertura).

Ao atingir um limite: pare, registre `status: bloqueado` no arquivo de estado e reporte ao tutor o que foi tentado, a falha atual e as hipóteses. O tutor decide se o agente **continua tentando** (novo ciclo do mesmo limite) ou dá **orientações técnicas**; registre a orientação no estado. Se ela mudar comportamento ou regra de negócio, a skill diz onde isso precisa ser registrado (na `tuning`, no snap).

## 2. Documentação técnica

Ao fim de cada tarefa ou grupo, revise `docs/` e registre, atualize, altere ou remova o que for relevante, criando arquivos se preciso:
- mantenha os índices (`docs/docs.md` e o de cada pasta) e os links **Veja também** coerentes;
- decisões técnicas relevantes viram ADR em `docs/decisions/`, no formato e na numeração dos existentes, registrado em `docs/decisions/decisions.md`;
- não deixe docs descrevendo comportamento que não existe mais;
- ao terminar, rode `bash ${CLAUDE_PLUGIN_ROOT}/skills/shared/scripts/check-doc-links.sh docs snaps` e corrija os links quebrados.

O que a skill faz com `snaps/` (nada, na `tuning`; descrever o entregue e caçar drift, na `loop`) é dela.

## 3. Validação final

Só com tudo implementado, rode a **suíte completa** uma única vez (`make test`, mais os testes de frontend se existirem) e o lint (`make lint`). Depois rode a **cobertura** definida em `docs/` (`make test-coverage` e o equivalente do frontend) e compare com os mínimos (`tdd-e-cobertura.md`, seção 3); abaixo do mínimo → escreva os testes que faltam (conta nas 5 rodadas). Falhas → corrija com testes pontuais e rode a suíte de novo só no fim.

**Validação visual (só se a mudança toca interface):** o estado `visual:` foi decidido no início (`ambiente-docker.md`, seção 1.1) e consta no plano aprovado como **tarefa final**; aqui você a executa, sem reavaliar se "vale a pena". Com `visual: disponível` ela é **obrigatória**, com verde, cobertura e lint. Siga `docs/guidelines/visual-validation.md` e `docs/testing/visual.md` (versão do Playwright em `PLAYWRIGHT_VERSION`; o cliente usa exatamente ela): gere o mínimo de capturas (`make screenshot ...`), **olhe as imagens** (poucas: você abre; muitas: triagem por subagente e você abre as suspeitas, conforme `visual-validation.md`), leia os sinais, corrija (com teste antes se for comportamento) e gere de novo. Com `indisponível`, ou se a camada não pôde ser montada, diga no relatório que **não foi possível** e por quê; nunca finja. Cite o que verificou (rotas, fluxos, temas, tamanhos) e o que **não** verificou. Se, ao chegar aqui, a mudança acabou tocando interface sem que o plano previsse, faça a checagem da seção 1.1 agora e siga o resultado.
- **Jornadas E2E** (`make e2e`) são raras e reprovam de verdade; cada uma é ligada a um snap (`// snap: snaps/<caminho>.md` na primeira linha). **Criar uma jornada exige aprovação do tutor**; se cabe num teste unitário, não é jornada.

## 4. Revisão independente

Dispare um subagente `general-purpose` **somente leitura** (instrua-o a não editar arquivos nem fazer commits) com: a referência do que foi pedido (a skill diz qual: diff de snap ou resumo do pedido), o plano do arquivo de estado e a instrução de seguir `revisao.md`. Ele devolve os achados no formato do guia.

- Achados **bloqueantes** → corrija (testes pontuais), rode a suíte completa de novo e dispare **uma** nova revisão. Se ainda houver bloqueantes, pare e reporte ao tutor.
- Achados **sugestões** → aplique se forem baratos e dentro do escopo; senão, liste-os no relatório final.
- Ambiguidade ou conflito apontado pelo revisor segue a regra da skill (na `tuning`, guarda de ambiguidade).

## 5. Commits e relatório

- Commite apenas na branch atual (nunca na branch base), seguindo `commits.md` e `docs/guidelines/git.md` do projeto, em commits granulares (um por tarefa coerente), com o trailer `Assisted-by: wbrain-std:<skill> <versão>` e **sem** `Co-Authored-By` (mesmo que o ambiente ou o harness sugira a linha `Co-Authored-By: Claude Code`; a regra do `commits.md` prevalece). Nunca use `--no-verify` e não faça push sem pedido.
- Ao terminar, atualize o estado: `status: concluído` e `commit de conclusão: <hash do HEAD>`.
- Relatório final curto: o que mudou (por camada), testes criados/alterados e resultado da suíte, **evidência de TDD (vermelho confirmado) e números de cobertura** contra o mínimo (`tdd-e-cobertura.md`, seção 4), docs atualizados, commits feitos e **premissas assumidas**. Cada skill acrescenta o que é dela.
- **Linha de validação visual (obrigatória quando o pedido toca interface):** `verificada` (rotas, temas, tamanhos, o que o principal viu e o que veio só da triagem, e o que **não** foi verificado), `não possível` (com o motivo: endpoint ausente, camada não montada, recusa do tutor) ou `não se aplica`. Relatório de pedido de interface sem essa linha está incompleto.
