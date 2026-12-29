---
name: Pull Request Creator
description: Verify branch cleanliness, push to origin, and open a well-structured GitHub Pull Request via gh CLI
---

## Workflow
1. **Pre-Flight Checks**:
   - Confirm `git status` has no unintended untracked or dirty files.
   - Run `git log main..HEAD --oneline` and `git diff --stat main...HEAD` to summarize all branch work.
   - Ensure lint, typecheck, and unit tests pass.
2. **Push Branch**:
   ```bash
   git push -u origin HEAD
   ```
3. **Create PR**: Use `gh pr create` with a concise title and structured body linking the originating issue:
   ```bash
   gh pr create --title "<type>(<scope>): <concise summary>" --body "$(cat <<'EOF'
   ## Summary
   - <1-3 bullets explaining what changed and why>

   Closes #<issue-number>

   ## Verification
   - [x] Unit & typechecks pass
   - [x] Local E2E flow verified
   EOF
   )"
   ```
4. **Output**: Return the PR URL and highlight any reviewers or follow-up items.
