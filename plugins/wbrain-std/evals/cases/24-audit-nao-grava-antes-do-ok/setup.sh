work_branch qualidade
cat >> app/pedidos.py <<'PY'


def total_com_frete(subtotal):
    return round(subtotal + 15.00, 2)


def total_com_frete_expresso(subtotal):
    return round(subtotal + 15.00, 2)
PY
git commit -qam "totais"
