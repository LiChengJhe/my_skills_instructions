---
name: ai-project-understand-html
description: Generate a concise, self-contained HTML project overview using clear, plain-language explanations.
---

Analyze the current project and generate a single self-contained HTML project overview.

The goal is to help me quickly understand what this project does without reading the entire codebase.

## Plain-Language Output

- Put these four items first in the dashboard, in this exact order: (1) 20-second takeaway, (2) what the project does, (3) how it works at a high level, and (4) what to read first.
- Use a scan-first layout: one-sentence takeaway, short cards or bullets, and then only the details needed to understand the project.
- Keep headings short and self-explanatory. Move supporting detail into collapsible sections instead of the top view.
- Stop after the minimum information needed to understand and navigate the project. Do not add extra background merely to make the dashboard look thorough.
- Follow the user's language. If the request is in Traditional Chinese, write the dashboard in clear Traditional Chinese.
- Put a 20-second takeaway near the top: what the project does, who uses it, and what the main flow is.
- Use short sentences, short headings, and one idea per card or bullet.
- Use familiar, concrete words. Avoid jargon and dense technical wording.
- Explain unavoidable technical terms immediately in plain language, and expand acronyms on first use.
- Keep actual folder, module, class, and file names for precision, but describe their role in everyday terms.
- Keep diagrams readable: use plain, concise node labels and explain any technical term nearby.
- Clearly label confirmed facts, assumptions, and unknowns.
- Do not oversimplify important setup, limitations, or integration details; keep them in compact sections.

Focus on:

**Purpose → Architecture → Flow → Reading Path**

## 1. Project Overview

Summarize:

- What this project does
- What problem it solves
- Who or what uses it
- Main inputs and outputs
- Primary use cases

Keep this concise.

Clearly distinguish confirmed information from assumptions.

## 2. Technology Stack

Identify:

- Programming languages
- Frameworks
- Runtime and platform
- Main libraries
- Database or storage
- External APIs or services
- Build and dependency tools

Only include technologies confirmed by the repository.

## 3. Project Structure

Show the important folders and modules.

For each important area, include:

- Folder or module name
- Responsibility
- Important files
- Relationship with other modules

Skip generated files, dependencies, build outputs, and boilerplate.

## 4. Architecture

Explain:

- Entry points
- Main layers or modules
- Core business logic
- Data access
- External integrations
- Configuration
- User interface or API layer

Create a simple visual architecture diagram in the HTML.

Also include the equivalent Mermaid source using actual module and component names when useful.

## 5. Main Execution Flow

Trace the most important end-to-end flow:

`Entry → Validation → Core Logic → Data / External System → Result`

Explain:

- Where execution starts
- Which components participate
- How data moves
- Where important decisions occur
- What result is produced

Focus on the most representative flow.

## 6. Core Features

For each main feature, show:

- What it does
- Where it is implemented
- Main entry point
- Important dependencies

## 7. External Dependencies

Identify important integrations such as:

- Databases
- APIs
- Authentication providers
- Message queues
- File systems
- Cloud services
- Other internal systems

Explain what each dependency is used for.

## 8. Configuration and Startup

Explain:

- How the application starts
- Important configuration files
- Required environment variables
- Runtime dependencies
- Build or run commands, if confirmed

Do not invent missing setup steps.

## 9. Recommended Reading Path

Recommend the minimum code-reading path.

For each item, show:

1. File, class, or module
2. Why I should read it
3. What I should understand
4. Suggested reading order

Prioritize entry points, core business logic, main flows, integrations, and configuration.

## 10. Unknowns and Assumptions

List information that cannot be confirmed.

For each item, explain:

- What is unknown
- Why it matters
- Where additional context may be required

Do not present assumptions as facts.

## 11. Final Summary

End with:

- Project Purpose
- Architecture
- Main Flow
- Core Module
- Read First
- Confidence: High / Medium / Low

## HTML Requirements

Generate one self-contained HTML file.

Requirements:

- Clean developer dashboard
- Responsive layout
- Light and dark theme support
- Clear project structure and architecture
- Collapsible sections where useful
- Visual architecture and execution flow
- Include equivalent Mermaid source
- No external dependencies
- No external images, scripts, fonts, or network requests
- Keep important information visible and easy to scan
- Prioritize content over decoration

## General Rules

- Do not explain code line by line
- Do not analyze every file equally
- Skip generated code and boilerplate
- Prioritize project purpose and behavior
- Use actual file, class, and module names
- Separate confirmed information from assumptions
- Do not invent business requirements
- Keep the dashboard concise and developer-oriented

The dashboard should let me answer these questions within a few minutes:

1. What does this project do?
2. Why does it exist?
3. How is it structured?
4. How does it work?
5. Where is the core logic?
6. Which external systems does it use?
7. Which files should I read first?