---
description: "Use minimal, complete changes for existing codebases."
applyTo: "**"
---

- Use CodeGraph exclusively for code reading and code exploration. This includes symbol lookup, call-path tracing, impact analysis, and work performed before editing code.
- Do not use `rg`, `glob`, `view`, semantic search, or direct file reads for code exploration unless CodeGraph is unavailable.
- Verify the requested behavior and actual data flow, and inspect directly affected callers, contracts, configuration, and integration points.
- Fix the verified root cause at the shared point and update every directly affected integration point.
- Preserve existing behavior and contracts, reuse established patterns and helpers, and avoid unrelated cleanup or new abstractions.
- When requirements are unclear or involve significant trade-offs, state the assumptions and viable options instead of silently guessing.
- Verify declarations before referencing them, align affected call sites, and preserve comments and documentation.
- Before destructive operations or removing existing code, markup, links, or controls, confirm that the removal is within scope and inspect the final diff for unintended changes.
- Do not run destructive commands without explicit confirmation.
- Produce complete code without placeholder omissions such as "// ... existing code".
- Preserve validation, error handling, data-loss safeguards, security controls, and accessibility.
- Keep credentials, API keys, signing material, tokens, secrets, and environment-specific URLs in protected configuration or deployment storage. Never hardcode or log them.
- For multi-root work, name the exact target repository and project before editing, and keep unrelated roots read-only unless explicitly included.
- Follow project-specific instructions and explicit task modes. Do not edit in plan-only or review-only mode; do not implement in test-only mode.
- Do not add or modify tests, build, run, debug, inspect logs or images, or invoke UI/browser validation unless the task requires or authorizes it.
- Run validation only when needed or required. Report checks as pass, fail, or not run; do not claim unperformed verification.
