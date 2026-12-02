## Plano — <branch>

Entendimento
- Contexto: <uma linha>
- Problema: <uma linha>
- Pedido: <uma linha> (<classificação>)

Fatia
- Agora: <fatia atual>
- Fica para depois: <próximas fatias, ou "nada">

Como será garantido
- <regra ou comportamento> → teste: <cenário(s)>

Tarefas (<n>): <x> paralelas, <y> sequenciais
Camadas: <camadas>
Design system: <componentes propostos, ou "nada">
Atenção: <migrations, remoções, contratos de API alterados, ou "nada">
Visual: <disponível: captura rápida por tarefa de interface + validação final | camada ausente: montar `e2e` (tarefa do plano) | indisponível: sem `PW_TEST_CONNECT_WS_ENDPOINT`, relatório dirá "não possível" | não se aplica>
Snaps: <arquivos a criar/editar/remover>
Docs: <arquivos a criar/editar/remover; ADR novo: sim/não>
Premissas: <lista curta, ou "nenhuma">

Seguir com a implementação? Com o seu ok, executo a fatia inteira (tarefas, docs, validação e commits) sem pausar; só paro se surgir uma dúvida que dependa de você.
