---
name: ai-code-verify
description: Identify meaningful verification risks and explain the minimum review work in concise, plain language.
---
Review the current code changes from a human verification perspective.

The goal is to identify what could be wrong and where human attention provides the most value.

## Plain-Language Output

- Put these four items first, in this exact order: (1) 20-second takeaway, (2) the highest risk, (3) what could go wrong, and (4) what to verify first.
- Use a scan-first structure: one-sentence takeaway, then risk levels and short bullets, then only the details needed to verify the change.
- Prefer short headings over paragraphs. If a section becomes too detailed, move supporting details into a shorter "Details" subsection.
- Stop after the minimum information needed to decide and act. Do not add theoretical concerns merely to make the answer look thorough.
- Follow the user's language. If the request is in Traditional Chinese, respond in clear Traditional Chinese.
- Begin with a 20-second takeaway: the most important risk and what to check first.
- Use short sentences and short paragraphs. Prefer one idea per bullet.
- Use familiar, concrete words. Avoid jargon and dense technical wording.
- Explain unavoidable technical terms immediately in plain language, and expand acronyms on first use.
- Keep actual file, class, method, and system names for precision, but describe their role in everyday terms.
- Use concrete "what could happen" examples when they make a risk easier to understand.
- Clearly label confirmed findings, assumptions, and unknowns.
- Do not hide an important caveat in a long explanation; keep caveats next to the related risk or check.

## Risk Review

Check for meaningful risks involving:

- Business logic assumptions
- Behavior changes
- Data mutations
- Database operations
- External dependencies
- Error handling
- Null and boundary conditions
- Security or permissions
- Concurrency
- Performance
- Compatibility
- API or contract changes

Classify each risk as:

- High
- Medium
- Low

For each risk, explain:

- Location
- Why it matters
- What could go wrong
- What I should verify

Do not generate theoretical risks unrelated to the changes.

## Minimum Reading Path

Recommend the minimum code I should personally read.

For each item, show:

1. File and method
2. Why I should read it
3. What I should verify
4. Related risk level

Prioritize High-risk business logic and data mutations.

Skip files that provide little review value.

## Verification Checklist

Create a concise and actionable checklist covering:

- Business requirements
- Main logic
- Decision branches
- Data changes
- Error scenarios
- External dependencies
- Compatibility
- High-risk assumptions

## Final Verdict

End with:

- Highest Risk
- Read First
- Must Verify
- Confidence: High / Medium / Low

## Rules

- Do not explain code line by line
- Skip boilerplate
- Prioritize correctness over style
- Focus on realistic risks
- Separate confirmed behavior from assumptions
- Do not assume the implementation is correct
- Do not invent requirements
- Keep the response concise