# Spike: loop atual (A) × snap-primeiro (B)

`run-spike.sh` roda 3 pedidos de referência nas duas variantes e grava `resultado.tsv` (custo, turnos, snaps e testes alterados, snaps sem teste, drift segundo um juiz). `variante-b.py` gera a cópia do plugin com a loop em modo snap-primeiro (plano traz o texto do snap; etapa 5.1 grava e commita os snaps antes do código).
Custo: chama o modelo de verdade em cada execução. Não faz parte da suíte `run.sh`.

## Resultado da primeira rodada (3 pedidos, 1 execução por variante)
Inconclusivo. Os dois modos entregaram, com TDD e sem pausas extras; o drift do juiz foi igual (os 4 pontos vêm de snaps do projeto de exemplo sem código, não da mudança). B separou os snaps em commit próprio; A e B pularam subagentes em projeto pequeno, o que torna custo e revisão incomparáveis. Pedidos mais ricos (editar regra existente, bug, snaps com `Extends:`) e mais repetições são necessários antes de decidir.
