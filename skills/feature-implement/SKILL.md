---
name: Feature Implementer
description: Implement a planned feature or GitHub issue in small increments and commit with concise Conventional Commit messages
---

## Workflow
1. **Load Context**: If an issue number is given, run `gh issue view <number>`. Load `@modern-web-guidance` when touching frontend, HTML, CSS, or TypeScript code.
2. **Branch Check**: Ensure you are NOT on `main`/`master`. If you are, create a branch:
   ```bash
   git checkout -b feat/<issue-number>-<short-slug>
   ```
3. **Implement Incrementally**:
   - Keep changes strictly scoped to the acceptance criteria—no drive-by refactors.
   - Run the project's typecheck/linter after each logical file group.
4. **Atomic Commits**: Stage only related files and commit using Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`).
   - Subject line: imperative mood, <= 72 chars, no trailing period.
   - Body (only if needed): 1–2 bullets explaining *why*, referencing `Refs #<issue>`.
   ```bash
   git commit -m "feat(<scope>): <concise imperative summary>"
   ```
