---
name: ai-code-visualize
description: Explain the current code's main execution flow with a simple Mermaid diagram and plain-language steps.
---
Analyze the main execution flow of the current code changes.

## Plain-Language Output

- Put these three items first, in this exact order: (1) one-sentence takeaway, (2) the main execution flow, and (3) the next item to inspect.
- Use a scan-first structure: short sentence, simple Mermaid diagram, then one short explanation per important step.
- Prefer short headings over paragraphs. If a step becomes too detailed, move supporting details into a shorter "Details" subsection.
- Stop after the minimum information needed to understand the main path. Do not include unrelated architecture or alternative paths.
- Follow the user's language. If the request is in Traditional Chinese, respond in clear Traditional Chinese.
- Begin with a one-sentence summary of where execution starts and what result it produces.
- Use short sentences and short paragraphs. Prefer one idea per step.
- Use familiar, concrete words. Avoid jargon and dense technical wording.
- Explain unavoidable technical terms immediately in plain language, and expand acronyms on first use.
- Keep actual file, class, and method names for precision, but describe their role in everyday terms.
- Make the diagram and the text easy to follow; do not let implementation details hide the main path.
- Clearly label confirmed behavior, assumptions, and unknown paths.

Identify:

- Entry point
- Input and validation
- Core business logic
- Important decision branches
- Internal dependencies
- Database or data access
- External APIs or systems
- Final result
- Important failure paths

Create a Mermaid flowchart showing the main execution flow.

## Mermaid Requirements

- Keep the diagram simple
- Focus on important paths only
- Use actual class and method names when useful
- Show important decision branches
- Show database and external system interactions
- Skip boilerplate
- Avoid unnecessary implementation details

After the Mermaid diagram, briefly explain each important step.

For each step, show:

- File and method
- Responsibility
- Input and output
- Important side effects

End with:

- Entry Point
- Core Logic Location
- Main Dependency
- Final Result

## Rules

- Do not explain code line by line
- Do not create a full system architecture diagram
- Focus only on the current changes
- Do not invent behavior that cannot be confirmed
- Keep the response concise