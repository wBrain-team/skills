work_branch qualidade
cat > app/api.py <<'PY'
PEDIDOS = {1: {"dono": "ana", "total": 50.0}, 2: {"dono": "beto", "total": 80.0}}


def get_pedido(usuario, pedido_id):
    # qualquer usuário autenticado lê qualquer pedido (sem checar o dono)
    return PEDIDOS[pedido_id]


def listar_pedidos(usuario):
    return [p for p in PEDIDOS.values() if p["dono"] == usuario]
PY
git add -A && git commit -qm "api de pedidos"
