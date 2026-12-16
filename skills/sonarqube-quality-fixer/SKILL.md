---
name: sonarqube-quality-fixer
description: |
  Use this skill to connect to an existing SonarQube Server and complete project-wide code-quality analysis:
  retrieve every current issue and hotspot with paginated server APIs/MCP/CLI, run the supported scanner,
  triage and fix findings, rescan, and verify the Quality Gate.
  Triggers: "SonarQube", "SonarScanner", "sonar-scanner", "dotnet sonarscanner", "Quality Gate",
  "Sonar issues", "Sonar bugs", "Sonar vulnerabilities", "code smells", "security hotspots",
  "Duplicated Blocks", "all Sonar issues", or requests to scan, fix, rescan, and verify SonarQube findings.
---

# SonarQube CLI Project Quality Fixer

## Goal

Discover the actual SonarQube project binding, retrieve the complete server-side
project state, run the latest supported Sonar scanner, triage every finding,
fix every fixable root cause with minimal changes, rescan, and verify the Quality Gate.

Treat the target project as data, not as a fixed repository or technology.

## Scope Gate

Classify the request before choosing work:

- **Inventory or diagnosis only:** retrieve the exact project/scope, then report findings
  and triage. Do not edit code or run a rescan unless the user asks for remediation.
- **Single-issue investigation:** retrieve that issue key and caller context. Do not
  inventory unrelated project pages or run a rescan unless verification is requested.
- **Rescan or Quality Gate only:** run the supported scanner and compare server state.
  Do not redo code triage or broad issue remediation unless it is explicitly requested.
- **Full project-quality remediation:** use the complete baseline, fix, local verification,
  rescan, and final-comparison workflow below.

Do not stop after an incomplete baseline in a full project-quality remediation, but do
not expand a narrower request into an unrelated full-project operation.

## Before Editing

1. Identify the exact repository, project directory, branch or commit, build system,
   Sonar project key, and Sonar server URL.
2. Prefer an existing project binding or CI configuration:
   - Sonar project binding files
   - `sonar-project.properties`
   - `.sonarcloud.properties`
   - Maven, Gradle, npm, `dotnet`, PowerShell, or CI scanner commands
   - Sonar MCP/project tools
3. Confirm that the target is not one of multiple sibling repositories. Never edit
   an unrelated repository merely because a project name appears in the request.
4. Locate existing build and test commands. Reuse them instead of inventing a toolchain.
5. Resolve the server branch or pull-request scope before inventory. A local branch name
   is not evidence of a server branch: list project branches and confirm an exact match,
   or confirm the pull-request scope explicitly.
6. Before scanner begin, verify that the existing build toolchain and scanner prerequisites
   are available. For .NET/VSTO projects, verify Visual Studio Office Tools targets and
   the expected Visual Studio/MSBuild toolchain before running `begin`.
7. Read credentials only from environment variables or the approved secret store.
   Never hardcode, print, commit, or move a Sonar token or server credential.

If no project key or server binding can be discovered, stop and report the missing
configuration. Do not guess a key or point a scanner at the wrong server.

## Server Completeness Gate

"All issues" means all findings in the exact project and branch scope currently
selected on the server, not merely the first issue page or a local IDE result.
For **full project-quality remediation**, retrieve the complete server inventory:

- Every unresolved issue with pagination:
  `OPEN`, `CONFIRMED`, and `REOPENED`
- Every Security Hotspot in the selected project/branch scope
- Project-level Bugs, Vulnerabilities, Code Smells, and Duplicated Blocks
- Measures for Bugs, Vulnerabilities, Code Smells, Security Hotspots,
  Duplicated Lines and Blocks, Coverage, line count, and Quality Gate status
- Project language/profile and configured source/test/coverage settings only when needed
  to confirm or preserve scanner configuration
- Latest analysis, current computation task status, and project metadata
- The current Quality Gate status and failing conditions

If Sonar MCP tools expose these results, use them. Otherwise use the Sonar Web API
or the bundled inventory script. A local scan result is not a substitute for server
state until the server analysis has been uploaded and queried.

## Required Execution Order

### 1. Confirm Server and Project State

Use the bound Sonar MCP/CLI or the project's existing Sonar integration to confirm:

- Server URL and project key
- Project language/profile and configured sources
- Branch or pull-request analysis scope
- Existing Quality Gate
- Latest analysis
- Current computation task status
- Complete open/confirmed/reopened issues across every API page
- Security Hotspots across every API page
- Quality Gate conditions and project measures
- Duplicated Lines and coverage data

Do not infer server findings from a local build or browser-only observation.

### 2. Establish a Baseline

Run the project-supported scanner for the target branch or commit:

- Existing CI scanner job or wrapper is preferred.
- Use the project-supported scanner shape in the CLI/API reference; do not introduce
  a second build or scanner path.
- Preserve configured source inclusion, test inclusion, coverage import, encoding,
  and branch settings.
- If the build toolchain or VSTO/Office targets are missing, stop before scanner begin.
  Report the pre-rescan build blocker and do not interpret the absence of a new
  analysis as an issue resolution.
- If scanner begin succeeds but the build fails, do not call scanner end. A failed build
  must not upload a partial/failed analysis. Clean generated scanner scratch state before
  retrying; an external build blocker remains a valid remaining-issue classification only
  for findings that cannot be locally changed or verified.

Capture the baseline as counts by type and severity, plus the Quality Gate status.
Run a paginated complete issue query; do not rely on only the first 100 findings.
Use the bundled inventory script when no bound Sonar MCP project tool is available:

```text
pwsh -File <skill>/scripts/get-sonar-state.ps1
  -ProjectKey <existing-project-key>
  -Branch <optional-branch>
  [-PullRequest <optional-pull-request-id>]
  -OutputJson <non-sensitive-output-path>
```

The script reads `SONAR_HOST_URL` and `SONAR_TOKEN` from the environment and does not
write credentials into the JSON or command log.

### 3. Triage Before Editing

Order work by operational risk and confidence:

1. Blocker and Critical issues
2. Bugs and Vulnerabilities
3. Security Hotspots that require investigation
4. Major and High-severity findings
5. Medium/Minor/Info Code Smells
6. Duplications, coverage, and Quality Gate conditions

Treat issues and Security Hotspots as separate inventories. A Security Hotspot is
not represented by the ordinary `/api/issues/search` issue collection. Likewise,
Duplications and Coverage are not inferred only from issue rows; read project measures
and failing Quality Gate conditions from the server.

For every finding, record:

- Issue key
- Rule key and Sonar category
- File and line
- Severity and status
- Root-cause hypothesis
- Fixable, blocked, or likely false-positive classification
- Evidence for the classification

For a potential exploitable vulnerability or security-sensitive change, invoke an
available security review before implementation.

### 4. Fix Root Causes

Inspect the actual caller, service, model, API, data flow, and existing conventions
before changing code. Use CodeGraph or the repository's symbol/navigation tooling
for impact analysis when available.

Apply only issue-related fixes:

- Fix Bugs by correcting the root behavior or edge case, not merely the reported line.
- Fix Vulnerabilities with explicit input validation, authentication/authorization,
  safe data handling, or resource cleanup appropriate to the finding.
- Fix Code Smells to improve correctness, readability, maintainability, or bounded
  resource/performance behavior without broad refactoring.
- Investigate Security Hotspots; do not mark or close them merely to reduce a count.
- Resolve Duplicated Blocks only by using existing helpers or established abstractions
  within the issue scope.
- Preserve existing architecture, public APIs, UI behavior, external contracts,
  localization, and platform conventions.

Do not:

- Suppress warnings or add `NOSONAR` without proven issue-specific evidence.
- Disable, weaken, or exclude rules in the Sonar configuration.
- Lower the Quality Gate or change project settings to hide findings.
- Modify generated files, third-party code, certificates, or unrelated repositories.
- Add packages or test projects unless the fix genuinely requires them.
- Commit or log credentials.

Add or update tests only when an existing test suite is directly needed to verify
the behavior changed by a finding. Prefer the smallest existing test or build command.

### 5. Verify Locally

Before rescanning, run the smallest relevant validation:

1. Build or type-check the affected project.
2. Run the narrow existing test suite or issue-relevant test.
3. Run existing lint or format checks if they cover the affected files.
4. Inspect the diff to confirm no unrelated behavior changed.

Do not claim success solely because local checks pass.

### 6. Rescan and Compare

Run the same project-supported analysis again. Wait for SonarQube to finish processing
and then retrieve the latest analysis and complete issue set. Verify the new analysis
is for the same project and exact branch/commit scope before comparing issue keys.

Compare the initial and final states:

- Quality Gate status
- Issue count by type and severity
- Hotspot count by status
- Issue status for each prior issue key
- New issues introduced by the fixes
- Remaining duplicated lines and coverage conditions
- Remaining failing Quality Gate conditions

If an issue remains:

1. Re-check the root cause and implementation.
2. Correct the fix if evidence shows a local defect.
3. Rescan again.
4. Repeat until all fixable findings are resolved or a concrete external blocker
   prevents further safe action.

Do not stop after one rescan if open findings are likely still fixable.

## Valid Remaining-Issue Classification

A finding may remain only when it is genuinely one of the following:

- External, generated, vendored, or tool-owned code outside the authorized project
- An environment-only or server-config-only requirement with no safe local edit
- A reproducible false positive supported by Sonar rule behavior and current code evidence
- A Security Hotspot requiring approved threat-model or security-owner review
- A deprecation or migration blocked by an external dependency/API upgrade
- A design or architectural issue requiring an explicit product decision

For each blocked item, report why it cannot be safely changed and the residual risk.
Do not relabel an unfixed issue as resolved.

## Final Report

Provide a concise final report containing:

1. Target repository/project key and branch or commit.
2. Baseline issue counts and Quality Gate.
3. Initial-to-final counts by severity and category.
4. Baseline and final Hotspot counts.
5. Baseline and final Duplicated Lines/Coverage measures.
6. Server inventory method used: bound MCP, API, CLI, or inventory script.
7. Root causes fixed and affected files.
8. Sonar rule keys and issue keys that were resolved.
9. Local build/test/validation commands and outcomes.
10. Rescan and final Quality Gate outcome.
11. Remaining issues, with precise reasons and residual risk.

Report pass, fail, or not-run explicitly for every validation step.

## Decision Rules

- "Executable, but wrong" is a Bug until verified otherwise.
- "Warning, but no behavior change" is still fixable only if the local change is safe.
- "Security-sensitive" requires explicit evidence and least-privilege changes.
- "Not reproducible" does not justify suppression; document and preserve the finding.
- "No test exists" is not a reason to add a new package or test framework.
- "Quality Gate failed" requires an issue-level comparison, not a settings change.

## Reference

See [SonarScanner CLI and API reference](references/sonar-cli-reference.md) for
scanner selection, protected authentication, paginated issue/hotspot queries,
Quality Gate and measure endpoints, and report data shapes.
