# Acceptance Criteria: sonarqube-quality-fixer

## Purpose

Verify that the skill drives an existing SonarQube project from project discovery
through baseline scan, root-cause fixes, rescan, and final Quality Gate reporting.

## 1. Project and Credential Discovery

### Correct

- Identifies the exact repository and project key.
- Reuses existing Sonar binding, scanner, build, and CI configuration.
- Reads Sonar host URL and token from environment variables or an approved secret store.
- Resolves the exact server branch or pull-request scope; a local branch name is not assumed.
- Verifies the build toolchain and scanner prerequisites before `begin`.
- If a .NET build fails after scanner `begin`, does not call `end` or upload/claim a partial rescan.
- Stops and reports missing configuration instead of guessing a project key.
- Stops at the requested scope: diagnosis-only does not require a rescan, and
  rescan-only does not require broad code triage.

### Incorrect

- Hardcodes or prints a server token.
- Commits credentials or secret files.
- Runs a scan against an unrelated repository or guessed project.

## 2. Complete Issue Retrieval

### Correct

- Retrieves open, confirmed, and reopened issues from the server or bound Sonar project tools.
- Reads every issue page rather than only the first result page.
- Retrieves Security Hotspots separately because ordinary issue search excludes some hotspots.
- Retrieves project measures and Quality Gate conditions.
- Handles hotspot responses that omit `total` or `paging` without false completeness.
- Records duplicated line/block, coverage, project metadata, and analysis task status.
- Retrieves the latest analysis and respects the exact branch or pull-request scope.
- Records issue key, rule, severity, category, file, and line.
- Separates Bugs, Vulnerabilities, Code Smells, Security Hotspots, and Duplications.

### Incorrect

- Infers server findings from local build output only.
- Reports a count based on an incomplete first page.
- Stops after issues search and skips Security Hotspots, measures, or the Quality Gate.
- Merges findings from multiple branches or unrelated projects.
- Treats a server finding as fixed without a rescan.

## 3. Triage and Fixing

### Correct

- Prioritizes Blocker/Critical and Vulnerability/Bug risks first.
- Traces root cause through the actual caller, model, service, or API path.
- Preserves public contracts and existing architecture.
- Uses the smallest existing test/build validation.
- Adds tests or packages only when the fix genuinely requires them.

### Incorrect

- Stops after a proposed code patch.
- Edits unrelated files or broadens the refactor.
- Suppresses findings with `NOSONAR`.
- Disables rules or excludes files to hide issues.
- Lowers or changes the Quality Gate to obtain a pass.

## 4. Rescan and Verification

### Correct

- Uses the project-supported scanner again after fixes.
- Waits for SonarQube processing and compares issue keys.
- Reports final counts and Quality Gate status.
- Iterates while fixable issues remain.
- Explains genuine blockers and residual risk.

### Incorrect

- Claims success after a local build only.
- Marks unresolved issues as resolved.
- Stops after the first rescan while fixable issues remain.
- Reports success-shaped output with a failed Quality Gate.
- Calls scanner `end` after a failed build and treats it as a valid rescan.

## 5. Final Report

The result must include:

- Target repository and project key
- Branch or commit
- Baseline and final issue counts
- Counts by severity/category
- Root causes fixed and files changed
- Rescan result
- Quality Gate status
- Remaining issues and explicit residual risk
- Pass/fail/not-run validation outcomes
