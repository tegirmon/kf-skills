---
name: Feature Planner
description: Scope a feature, write a technical plan document, and create a structured GitHub issue using gh CLI
---

## Workflow
1. **Inspect Context**: Read `AGENTS.md`, `package.json` (or build manifest), and existing modules related to the request. Do NOT modify application code.
2. **Clarify Ambiguities**: If requirements have multiple valid interpretations, list 2–3 concise questions before writing files.
3. **Write Spec**: Save a concise plan to `docs/plans/<kebab-slug>.md` containing:
   - **Goal & Non-Goals**
   - **Acceptance Criteria** (testable checklist)
   - **Files to Create / Modify**
   - **Edge Cases & Rollback Notes**
4. **Create GitHub Issue**: Check `gh auth status`. Create the issue from the plan:
   ```bash
   gh issue create --title "<type>: <concise summary>" --body-file docs/plans/<kebab-slug>.md
   ```
5. **Handoff**: Report the created issue number, URL, and the exact `@feature-implement` command to start work.
