description: "Keep CodeGraph exploration direct and use Context Mode only for large or repetitive output from other tools."
applyTo: "**"
---

- Keep CodeGraph MCP results direct for code exploration, including symbol lookup, call relationships, dependencies, data flow, architecture, and change impact.
- Do not send, copy, index, or summarize CodeGraph MCP results through Context Mode. Do not use Context Mode retrieval as a substitute for a CodeGraph call.
- Use Context Mode only for supported large or repetitive output from tools other than CodeGraph, such as shell commands, logs, test runs, web/API responses, or other MCP tools.
- Select tools and parameters from their actual descriptions and schemas; do not invent integrations or arguments.
- Source tools acquire and refresh source data. Context Mode manages captured output and does not make it automatically current.
- Before relying on captured content, confirm the relevant source scope and, when available, its version or observation time. Do not assume it is complete or updated automatically.
- Index a large result only through a supported capture workflow that preserves access to required details. Do not assume any MCP result was captured or indexed.
- Retrieve task-relevant passages first, expand retrieval as needed, and consult the original source for missing, stale, or incomplete evidence. No search match is not proof of absence.
- Use the original tool for small, precise results or direct actions. Avoid unnecessary indexing, repeated calls, and processing.
- If CodeGraph is unavailable, fails, or lacks needed evidence, use appropriate direct source tools. Do not retry an unchanged failed call.
- For exact counts, complete dependency coverage, impact analysis, API contracts, security checks, or exhaustive validation, obtain all necessary evidence from CodeGraph or the original source.
- Treat captured observations as historical when the source may have changed, and refresh only the data needed to establish current state.
- Prioritize correctness over nominal token savings. Report material gaps, stale evidence, or unverified completeness, and do not claim measured savings without before-and-after measurements.
