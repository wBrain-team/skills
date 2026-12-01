# Audit: <AAAA-MM-DD>
- status: reconhecimento | varredura | consolidação | aguardando aprovação | em andamento | bloqueado | concluído
- etapa atual: <n>
- escopo: projeto todo | <pastas> | desde <ref>
- base da branch: <branch base>
- branch de execução: <nome, quando criada>
- relatório: .std/audit/<AAAA-MM-DD>-relatorio.md
- plano aprovado: <data e itens (IDs), quando aprovado>
- commit de conclusão: <hash, só quando concluído>
- bloqueio: <motivo resumido, só quando bloqueado>

## Fatias
- [x] código: <nome> — <diretórios> — <linhas>
- [ ] snaps: <domínios>
- [ ] docs

## Ondas
- A (código): <n/total concluídas>
- B (convergência): <pendente | concluída>
- Documentação: <pendente | concluída>

## Linha de base (etapa 5)
- suíte: <resultado> | lint: <resultado> | cobertura: <números por camada> | mínimos de docs/: <números>

## Execução
- [x] T1. <tarefa> (itens <IDs>) — teste: `<comando pontual>` — <resultado>
- [ ] T2. <tarefa> (itens <IDs>) — teste: `<comando pontual>`

## Premissas
- <snap escrito ou leitura adotada> — evidência: <...>

## Registro
- <data> etapa <n>: <resultado em uma linha>

## Histórico
<resumo de audits anteriores: data, commit de conclusão, itens executados>
