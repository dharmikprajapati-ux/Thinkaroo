# Working with AI agents

Research reviewed 2026-12-12. Use this guide when assigning work or improving a repeated process. The example below is ready for the next planning session.

## Example task to give Codex

> Verify the 2026–27 Katy ISD Grade 1 math unit for the relevant grading period. Start with docs/CURRICULUM_STRATEGY.md and the next step in docs/PROGRESS.md. Use dated district evidence and official TEA standards. Update the curriculum notes and handoff only. Keep this a planning task with original fictional examples. Finish with the source, school year, skill, number range, one original example and any uncertainty. If the district sequence cannot be verified, record the gap and label the example family-selected. Check the arithmetic and links before reporting completion.

## How to work on a change

1. State the intended outcome, relevant files, constraints and observable completion checks. For a complex task, identify assumptions and the smallest useful milestone first. See [OpenAI's Codex guidance](https://developers.openai.com/codex/learn/best-practices/).
2. Keep standing instructions short. Find the specific section that answers the question. Link to the authoritative project note instead of copying it into every task. [OpenAI's repository guidance](https://openai.com/index/harness-engineering/) explains this approach.
3. Reuse a verified example or test fixture. Ask for a counterexample that could reveal a false pass. For example, a coached 5 after an initial 8 must never increase first-try accuracy. Vary context and clock in the same fixture.
4. Check the actual output against the original request. For research, distinguish dated evidence from inference. For future code, run the narrowest useful test first, then the broader checks in [REUSE.md](REUSE.md). Never count a planned check as passed.
5. Leave a short handoff with changed files, checks run, remaining uncertainty and the next useful action. Replace stale status and preserve dated decisions. See [Anthropic's work on multi-session agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).

## Repositories worth keeping

| Repository | When to consult | What to take |
|---|---|---|
| [agentsmd/agents.md](https://github.com/agentsmd/agents.md) | When project instructions grow | Examples for organizing instructions. Keep one root guide while scope is small |
| [flutter/agent-plugins](https://github.com/flutter/agent-plugins) | Before the first authorized Flutter implementation | Review Flutter team guidance for the exact task. Check agent compatibility, platform assumptions and any bundled tools before enabling |
| [openai/plugins](https://github.com/openai/plugins) | When the same manual workflow keeps recurring | Examples for packaging a focused workflow such as question-family review. The [older skills catalog](https://github.com/openai/skills#readme) is deprecated |
| [github/spec-kit](https://github.com/github/spec-kit) | When a feature spans several concerns, such as graded-paper import | Borrow the sequence of specification, plan and testable tasks. Keep existing project documents as the source of truth |

These are references. Before adding external code or tools, review the exact revision, license, scripts, permissions and data access. Use fictional fixtures only. Avoid sending student records or school papers to development agents.

## Check whether a workflow helps

For two comparable tasks, record accepted outputs, rework, elapsed time and token use if visible. Compare cost per accepted output with the same quality checks. Keep passing logs out of prompts. Include the failing case and relevant error when debugging. If a mistake repeats, add one example or automated check in the relevant file. Adopt a plugin only if its benefit justifies ongoing configuration and review.

## Opinionated tools for smaller changes

Reviewed 2026-12-12. Pick one tool for an observed problem. These examples describe practices we can use without installation.

| Problem | Repository and recommendation | Thinkaroo trial |
|---|---|---|
| Agent builds too much | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) is the first choice. Its Codex plugin uses two lifecycle hooks. The root guide adopts the simplicity rule only | A second take-away story should use the existing schema. Check for new Dart files, dependencies and lost coverage |
| Requirements are vague | [Matt Pocock’s grill-with-docs](https://github.com/mattpocock/skills/blob/main/skills/engineering/grill-with-docs/SKILL.md) for decisions that affect scope | Resolve what makes two school scores comparable from existing notes first. Ask only about remaining consequential ambiguity |
| Tests miss the real bug | [Matt Pocock’s TDD](https://github.com/mattpocock/skills/blob/main/skills/engineering/tdd/SKILL.md) for one observable behavior at a time | After implementation approval, first reproduce a coached retry wrongly counted as independent. Confirm the test fails for that reason, fix it, then rerun |
| Git and test output fills the context | [RTK](https://github.com/rtk-ai/rtk) for command output filtering. First CLI to benchmark once builds exist | Compare raw and filtered output on the same deliberate failure. Require matching exit status, failed test, expected and actual values and source location. Flutter-specific benefit unverified |
| Large logs need repeated searches | [Context Mode](https://github.com/mksglu/context-mode) for local processing and search | Consider only if targeted output still loses important details. Review local retention before use. Keep student information out |
| Agent replies are verbose | [Caveman](https://github.com/JuliusBrussee/caveman) for concise output ideas | Prefer a simple request for changed files, checks and blockers. Preserve natural language for lessons, accessibility and parent reports |
| Multi-file changes repeatedly regress | [Superpowers](https://github.com/obra/superpowers) for structured planning, debugging and verification | Borrow a debugging checklist for session recovery. Avoid a full workflow on routine content edits |

### Example request for a future implementation session

> Add one new take-away story using the current family. Inspect the schema and nearest fixture first. Keep scoring unchanged. If a schema change is necessary, explain which constraint blocks reuse. Verify the answer, distractors, hint timing and print key. Return the changed files, checks and any unresolved issue.

Compare cost per accepted change with the same model, task scope and checks. Track context read, response size and rework separately where visible. Vendor benchmarks do not establish savings here.
