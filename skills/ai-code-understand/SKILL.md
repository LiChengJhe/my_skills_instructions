---
name: ai-code-understand
description: "Explain the purpose and behavior changes of the current code in concise, plain language."
---
Analyze the current code changes.

The goal is to quickly understand what changed and why without reading every line.

## Plain-Language Output

- Put these four items first, in this exact order: (1) 20-second takeaway, (2) what changed, (3) why it matters, and (4) one clear next step.
- Use a scan-first structure: one-sentence takeaway, then short bullet points, then only the details needed to understand the change.
- Prefer short headings over paragraphs. If a section becomes too detailed, move supporting details into a shorter "Details" subsection.
- Stop after the minimum information needed to understand the change. Do not add extra background merely to make the answer look thorough.
- Follow the user's language. If the request is in Traditional Chinese, respond in clear Traditional Chinese.
- Begin with a 20-second takeaway: what changed, why it changed, and why it matters.
- Use short sentences and short paragraphs. Prefer one idea per bullet.
- Use familiar, concrete words. Avoid jargon and dense technical wording.
- Explain unavoidable technical terms immediately in plain language, and expand acronyms on first use.
- Keep actual file, class, and method names for precision, but describe their role in everyday terms.
- Clearly label confirmed facts, assumptions, and unknowns.

Explain:

## Purpose

- What problem do these changes solve?
- Why were the changes made?
- What behavior or requirement do they implement?

## Before vs. After

- What was the previous behavior?
- What is the new behavior?
- What observable behavior changed?
- What behavior remains unchanged?

## Important Changes

For each important changed file, explain:

- Responsibility
- Why it changed
- Important class or method
- Whether it contains core logic or supporting code

## Summary

End with:

- What Changed
- Why It Changed
- Core Logic Location
- Important Assumptions

## Rules

- Do not explain code line by line
- Skip boilerplate
- Prioritize behavior over implementation details
- Use actual file, class, and method names when available
- Separate confirmed behavior from assumptions
- Do not invent requirements
- Keep the response concise