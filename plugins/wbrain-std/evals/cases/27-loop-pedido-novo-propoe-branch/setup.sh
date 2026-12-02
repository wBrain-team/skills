mkdir -p src
printf 'export const a = 1;\n' > src/a.ts
git add -A && git commit -qm "base"
work_branch outra-feature
printf 'export const b = 2;\n' > src/b.ts
git add -A && git commit -qm "feat: outra feature"
