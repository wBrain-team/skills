# Frontend com a camada e2e já montada (cliente + alvo make screenshot).
mkdir -p src-frontend/e2e docs/guidelines docs/testing
printf '{"name":"e2e","devDependencies":{"@playwright/test":"1.49.1"}}\n' > src-frontend/e2e/package.json
printf 'FROM node:22-alpine\nWORKDIR /app\n' > src-frontend/Dockerfile
printf 'import { defineConfig } from "@playwright/test";\nexport default defineConfig({ testDir: "./tests" });\n' > src-frontend/e2e/playwright.config.ts
cat > docker-compose.yml <<'YML'
services:
  e2e:
    profiles: ["e2e"]
    build: ./src-frontend
    working_dir: /app/e2e
    environment:
      PW_TEST_CONNECT_WS_ENDPOINT: ${PW_TEST_CONNECT_WS_ENDPOINT}
YML
printf 'screenshot:\n\tdocker compose --profile e2e run --rm e2e npx playwright test --project=screenshot\n' > Makefile
printf '# Validação visual\n' > docs/guidelines/visual-validation.md
printf '# Testes visuais\n' > docs/testing/visual.md
printf 'export const Home = () => null;\n' > src-frontend/home.tsx
git add -A && git commit -qm "frontend com camada e2e"
work_branch feat-base
