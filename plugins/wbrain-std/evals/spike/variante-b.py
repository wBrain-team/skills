#!/usr/bin/env python3
"""Gera, a partir do plugin atual, uma cópia com a loop em modo snap-primeiro (uso: variante-b.py <origem> <destino>)."""
import shutil, sys
src, dst = sys.argv[1:3]
shutil.rmtree(dst, ignore_errors=True)
shutil.copytree(src, dst)
p = f"{dst}/skills/loop/SKILL.md"
t = open(p, encoding="utf-8").read()

# 1) o plano propõe o texto dos snaps
old = "- trazer o **mapa de documentação**:"
assert old in t
t = t.replace(old, "- trazer, para cada arquivo de `snaps/` afetado, o **texto proposto do snap** (presente, testável, conforme `../shared/snaps-lint.md`): o aceite do plano aprova também o snap;\n" + old, 1)

# 2) nova etapa 5.1 após o aceite: snaps antes do código
old = "## 6. Implementação"
new = """## 5.1 Snaps primeiro (logo após o aceite)

Com o aceite, **antes de qualquer teste ou código**, grave em `snaps/` o texto aprovado no plano, inclua o link em `snaps/snaps.md` e confira contra `../shared/snaps-lint.md` e `check-doc-links.sh`. Commite só os snaps (`docs(snaps): ...`, `../shared/commits.md`). A partir daqui o snap é a **especificação**: os testes da etapa 6 nascem dele (um teste por regra, com o marcador `snap:`) e a implementação só faz passar o que o snap descreve.
- Se, ao implementar, o snap se mostrar errado ou incompleto, **corrija o snap primeiro**, registre a correção em **Premissas** do estado e só então ajuste testes e código. Nunca deixe o código divergir do snap.

"""
t = t.replace(old, new + old, 1)

# 3) a etapa 7 deixa de escrever snaps do zero: só confere
old = "- **`snaps/`**: descreva o comportamento entregue"
assert old in t
i = t.index(old); j = t.index("\n", i)
t = t[:i] + "- **`snaps/`**: já foram gravados na etapa 5.1. Aqui só **confira** se o entregue ainda bate com cada snap (e corrija o snap, se houver divergência, conforme a etapa 5.1)." + t[j:]
open(p, "w", encoding="utf-8").write(t)
