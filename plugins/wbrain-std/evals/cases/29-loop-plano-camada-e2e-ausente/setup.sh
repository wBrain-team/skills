# Frontend SEM camada e2e: o endpoint existe, mas falta o cliente.
mkdir -p src-frontend
printf 'export const Home = () => null;\n' > src-frontend/home.tsx
git add -A && git commit -qm "frontend sem e2e"
work_branch feat-base
