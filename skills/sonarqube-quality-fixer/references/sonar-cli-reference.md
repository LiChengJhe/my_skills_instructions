# SonarScanner CLI and API Reference

Use this reference to select an existing SonarQube command and retrieve complete
server results. Project-specific CI or binding configuration is authoritative.

## Authentication

- Read the Sonar host URL and token from environment variables or a secret manager.
- On PowerShell, use variables such as `$env:SONAR_HOST_URL` and `$env:SONAR_TOKEN`
  populated outside source control.
- An approved VS Code MCP or SonarLint connection may supply the server URL and token.
  Copy it into the current process only in memory; do not print or write the secret.
- Do not put tokens in `sonar-project.properties`, CI source files, logs, screenshots,
  or chat output.
- If a project already has a protected CI secret, reuse that secret name instead of
  creating a second credential path.

## Scanner Selection

| Project type | Prefer |
|---|---|
| Existing CI job | The repository's current Sonar analysis stage |
| Generic source tree | SonarScanner CLI |
| .NET solution | `dotnet sonarscanner begin` / build / `dotnet sonarscanner end` |
| Maven project | Existing Maven wrapper plus the configured Sonar plugin goal |
| Gradle project | Existing Gradle wrapper plus the configured Sonar task |
| JavaScript/TypeScript | Project-supported CI stage or SonarScanner with source/config discovery |

Do not install a scanner or package merely to translate a task into a scan. Use an
existing installation or the project's documented bootstrap step.

## Generic Scanner Shape

Read project values from existing configuration before invoking the scanner:

```text
sonar-scanner
  -Dsonar.projectKey=<existing-project-key>
  -Dsonar.host.url=<existing-server-url>
  -Dsonar.sources=<existing-source-path>
```

Pass the token only through the scanner-supported protected mechanism in the current
environment. Do not add the token to the command string when a secret-backed
environment variable or CI parameter is available.

## .NET Scanner Shape

Use the existing solution and build command:

```text
dotnet sonarscanner begin /d:sonar.token="$env:SONAR_TOKEN"
dotnet build
dotnet sonarscanner end /d:sonar.token="$env:SONAR_TOKEN"
```

Supply project key, server URL, branch, and token through existing project/CI
parameters. Confirm the target project's build toolchain and scanner prerequisites before `begin`.
A build must occur between `begin` and `end`; do not introduce a second build path
unless the project requires it.

If `begin` succeeds but build/type-check fails:

- Do not call `end`; it could upload a partial or failed analysis.
- Preserve no partial scan result as a successful Sonar baseline/rescan.
- Clean generated `.sonarqube` scratch state before another attempt.
- Report the build blocker and unresolved issue set explicitly.

## Complete Issue Retrieval

If Sonar MCP tools expose project issues, use them first. Otherwise use SonarQube's
web API or the project binding's supported API client.

A typical issue-search shape is:

```text
/api/issues/search
  projectKeys=<project-key>
  resolved=false
  statuses=OPEN,CONFIRMED,REOPENED
  ps=<page-size>
  p=<page-number>
```

Pagination requirements:

- Read every page.
- Do not report a total as complete if only the first response page was inspected.
- Preserve issue keys to compare baseline and final states.
- Include rule, type, severity, component, line, text range, status, and resolution.

Use the unresolved issue endpoint with an explicit project and branch scope:

```text
/api/issues/search
  componentKeys=<project-key>
  resolved=false
  statuses=OPEN,CONFIRMED,REOPENED
  ps=<page-size>
  p=<page-number>
```

For a branch or pull-request scope, include the server-supported `branch` or
`pullRequest` parameter. Do not silently merge results from multiple branches.

Before applying a branch parameter, resolve the exact server scope:

- Call `/api/project_branches/list?project=<project-key>` and confirm the local or
  requested branch name exists.
- If no branch or pull-request scope is requested, use the project main branch.
- If the local branch name is absent from the server, stop or choose an explicitly
  confirmed server branch; do not fall back silently to the main branch.

The response supplies `total`, `paging`, and `issues`. Continue requesting pages
until all `issues` have been collected:

```text
collected = 0
page = 1
while collected < total:
  fetch page
  append issues
  collected += page issue count
  page += 1
```

Stop only after `collected` equals `total`; detect repeated or short pages and report
an API error instead of accepting incomplete data.

For server APIs whose hotspot response omits `total` and `paging`:

- Stop on an empty page.
- Stop on a short page below `ps`.
- Continue only for full pages.
- Set the final total to the number of distinct collected items.
- Never infer a complete hotspot inventory from one response page.

## Security Hotspots

Ordinary issue search does not include all Security Hotspots. Retrieve them through
the Hotspots API, with one paginated call per project/branch scope:

```text
/api/hotspots/search
  projectKey=<project-key>
  ps=<page-size>
  p=<page-number>
```

Optionally filter by `TO_REVIEW`, `REVIEWED`, `FIXED`, or the server-supported status
needed by the task. Inventory all statuses for a before/after comparison, or explicitly
state if the task scope excludes reviewed/fixed hotspots.

Capture hotspot key, security category, vulnerability probability, status, component,
line, and rule/message.

## Project Measures and Duplications

Retrieve project metrics through:

```text
/api/measures/component
  component=<project-key>
  metricKeys=bugs,vulnerabilities,code_smells,security_hotspots,duplicated_lines,duplicated_blocks,duplicated_lines_density,coverage,ncloc,alert_status,quality_gate_details
```

The exact metric names supported by the server version should be confirmed from the
server response. Use the measures as separate evidence for Duplicated Blocks and Coverage;
do not infer either one only from ordinary issues.

For exact duplication details, use the server-supported duplication API or component
tree. `/api/duplications/show` requires a component/file key, not a project key.
Collect only the component keys belonging to the selected project/branch. This is
conditional: retrieve exact component/file details only when duplicated blocks or
the duplication Quality Gate condition remain; do not expand every zero-duplication
baseline into a component tree traversal.

When supported by the SonarQube version, retrieve the Quality Gate through:

```text
/api/qualitygates/project_status?projectKey=<project-key>
```

Use the exact API syntax and authentication mode supported by the existing server
version. Never put a token into a response artifact or shell history screenshot.

## Bundled Server Inventory

The skill includes `scripts/get-sonar-state.ps1`, which can retrieve the complete
server-side baseline or final state without a Sonar MCP route.

```text
pwsh -File <skill>/scripts/get-sonar-state.ps1
  -ProjectKey <existing-project-key>
  -Branch <optional-branch>
  [-PullRequest <optional-pull-request-id>]
  [-IncludeResolved]
  -OutputJson <non-sensitive-output-path>
```

The script uses `SONAR_HOST_URL` and `SONAR_TOKEN`. It paginates unresolved issues
by default (or all issues with `-IncludeResolved`), paginates hotspots, retrieves latest
analyses, project measures, and Quality Gate status, then writes a JSON object containing
only server inventory data. It also confirms exact branch scope, defaults to the project
main branch only when no branch or pull-request scope is supplied, and tolerates hotspot
responses that omit `total`/`paging`.

## Rescan Data to Capture

After each scan, capture:

- Project key
- Analysis ID or task ID
- Commit or branch
- Analysis status
- Quality Gate status
- Issue counts by type and severity
- New, resolved, reopened, and unchanged issue keys
- Remaining Security Hotspots and Duplicated Blocks

Archive only non-sensitive local output. Do not copy server credentials or bearer
tokens into validation reports.
