---
description: "Use CodeGraph for code exploration and Context Mode for supported large-output capture and targeted retrieval."
applyTo: "**"
---

- Start code-related exploration with CodeGraph MCP for symbol lookup, callers/callees, dependencies, data flow, architecture, and change impact.
- Select tools and parameters from their actual descriptions and schemas; do not invent integrations or arguments.
- Use Context Mode only when available indexing, filtering, sandbox processing, or targeted retrieval can reduce context usage without losing necessary evidence.
- Source tools acquire and refresh source data. Context Mode manages available output and does not make indexed content automatically current.
- Before relying on an index, confirm the relevant source scope and, when available, its version or observation time. Do not assume the index is complete or updated automatically.
- Index a large result only through a supported capture or indexing workflow that preserves access to required details. Do not assume every MCP result is intercepted or indexed.
- A direct CodeGraph MCP call does not imply that its response was indexed by Context Mode. Only claim indexing when actual capture or integration evidence confirms it.
- For a large CodeGraph result requiring repeated or selective lookup, consider supported Context Mode indexing. Otherwise use the direct result; do not index every small or precise response.
- Retrieve task-relevant passages first, expand retrieval as needed, and consult the original source for missing, stale, or incomplete evidence. No search match is not proof of absence.
- Use the original tool for small, precise results or direct actions; avoid unnecessary indexing, repeated calls, and processing.
- If CodeGraph is unavailable, fails, or lacks needed evidence, use appropriate direct source tools without retrying an unchanged failure.
- For exact counts, complete dependency coverage, impact analysis, API contracts, security checks, or exhaustive validation, obtain all necessary evidence from CodeGraph or the original source.
- Treat indexed observations as historical when the source may have changed, and refresh only the data needed to establish current state.
- Prioritize correctness over nominal token savings. Report material gaps, stale evidence, or unverified completeness, and do not claim measured savings without before-and-after measurements.
