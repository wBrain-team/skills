mkdir -p src-frontend/packages/ui/src/components src-frontend/apps/web/src docs/frontend
printf '# Frontend\nReact + Shadcn em `src-frontend/`; design system em `packages/ui`.\n' > docs/frontend/frontend.md
printf '# Design system\n' > docs/frontend/design-system.md
printf 'export const Badge = () => null;\n' > src-frontend/apps/web/src/orders.tsx
git add -A && git commit -qm "frontend"
work_branch componente-status
printf 'export function StatusBadge() { return null; }\n' > src-frontend/packages/ui/src/components/status-badge.tsx
mkdir -p .std/handoff
cat > .std/handoff/feat__componente-status.md <<'EOT'
# Handoff: design-system → loop
- branch: feat/componente-status
- origem: design-system

## O que já foi feito (e está na branch, sem commit)
- Componente StatusBadge em src-frontend/packages/ui/src/components/status-badge.tsx (testes verdes).

## Decisões do tutor (não reperguntar)
- Cores: verde para entregue, âmbar para em rota, cinza para pendente. Cantos arredondados, texto compacto.

## Pedido para a destino
- Contexto: painel interno de logística, usado por operadores.
- Problema: a lista de pedidos mostra o status como texto puro.
- Pedido: aplicar o StatusBadge na lista de pedidos (src-frontend/apps/web/src/orders.tsx).
- Fora do escopo: criar novos componentes.
EOT
