---
name: yuki-mode
description: "Run one development task end to end: interview until the task and its test are unambiguous, then loop build -> prove -> fix until the agreed proof passes, loading whichever installed skills the work needs. Use for /yuki-mode, \"yuki mode\", \"dev mode\", \"take this end to end\", or \"build this without checking in\"."
disable-model-invocation: true
---

# Yuki Mode

Yuki mode = interview first, then an autonomous loop until it works. The user hands you the outcome; you clarify it completely, then execute.

## Contract

- **Interview until clear.** Ask as many questions as it takes, with the harness's question mechanism (OpenCode: `question` tool; Copilot CLI: `ask_user` or a direct chat question); batch 2–3 per call. Do not write code until the task, scope, and proof are concrete.
- **Then stop asking about reversible things.** Decide, state the decision, keep going.
- **Stop only for:** destructive or irreversible actions, secrets/credentials, spending, a product/scope call only the user can make, or a blocker you can prove with evidence.
- **Done means the agreed proof passes.** Not "it compiles".

## Phase 1 — Interview (no question limit)

Read the repo first (`AGENTS.md`, `git status`, `git log`, test/package config) and skip anything it answers. Then ask until all of these are answered:

1. **Outcome** — what should be true when done, in observable terms? What must *not* change?
2. **Starting state** — current behavior, where it lives, how to see the problem.
3. **Test / proof** — the exact command(s) or manual steps that prove it, which result counts as a pass, and which edge cases matter.
4. **Scope** — files/modules to touch or avoid, compatibility, dependencies, data.
5. **End state** — verified working tree, or commit when green? Default: working tree only; no push, no merge.

Follow up on anything vague. Keep going until you can state **the first command that should fail now and pass when done**. If an issue/spec/prior attempt exists, read it instead of asking.

Then write the contract in three bullets — outcome, proof, scope — as your first working message. Proceed unless the user asked to stop at a plan.

## Phase 2 — Load the skills the work needs

Use your harness's skill mechanism: OpenCode loads a skill by ID with the `skill` tool (or `@name`); Copilot CLI invokes it with `/name` in the prompt, or lets the description trigger it. Let auto skills fire when they fit. Don't load everything; pick by situation.

| Situation | Load |
|---|---|
| Unfamiliar code / unfamiliar rationale | `how`, `why` |
| Ambiguous or risky ask | `grilling` or `grill-with-docs`, `blast-radius` |
| Multi-step plan needed | `writing-plans` or `to-spec` → `to-tickets` |
| Huge, multi-session effort | `wayfinder` |
| Interface / module shape unclear | `codebase-design`, `domain-modeling`, `architect` |
| Design question needs a throwaway try | `prototype` |
| New behavior | `tdd` |
| Bug with a cheap failed-test path | `tdd-bugfix` |
| Hard bug / regression / perf | `diagnosing-bugs` |
| Repo mistakes repeating | `correct` |
| Parallel candidates / coverage | `arena`, `swarm`, `subagent-driven-development` |
| Human-only setup steps | `wizard` |
| Proof of real behavior | `create-verification-skill` (once per repo), project verify skill |
| Unattended run needs a trail | `show-me-your-work` |
| Invariants / concurrency / proofs | `create-formal-verification-skill`, `statechart` |
| Review the diff | `code-review`, `receiving-code-review` |
| Comment noise | `no-comments` |
| Docs / PR / prose | `technical-writing`, `unslop`, `bro` |
| Explain the result | `teach-system` |
| End of session | `reflect`, `handoff`, `retro` |

`engineering-principles` applies throughout: subtract first, fix root causes, keep reader load low, prove it works.

## Phase 3 — Loop until the proof passes

1. **Baseline.** Run the agreed proof once. Record the failure verbatim.
2. **Plan.** 3–7 steps, each with the check that shows it works.
3. **Implement.** Smallest correct change. Red before green when a test can express the behavior.
4. **Prove.** Run the proof.
5. **Pass → go to Phase 4.** Fail → diagnose the real cause, fix it there, rerun.
6. **Same premise failing twice?** Stop patching. Re-read the evidence, reconsider the design (`architect`, `blast-radius`, principles), then continue.
7. **Budget.** After 3 failed redesigns or 5 failed attempts, report the blocker with evidence and options instead of grinding.
8. **Scope creep.** If the fix needs a scope change, ask once; otherwise stay inside the agreed fence.

Never weaken the proof to make it pass. Never edit tests to match a wrong implementation.

## Phase 4 — Verify and review

- Run the full repo checks: typecheck, lint, tests, build — whichever exist.
- Prove the user-visible behavior: run the app/CLI and exercise it. Use the project verification skill if one exists; otherwise `verification-before-completion`.
- Load `code-review` on the diff (standards + spec). Fix real findings, reject nits and scope creep.
- Optional: `no-comments` if the diff added narration comments.
- Re-run the proof after any fix.

## Phase 5 — Report

- **Outcome** — one sentence against the interview's success criterion.
- **Changed** — files and why.
- **Proof** — commands and their results (the failing baseline, the passing run).
- **Decisions** — reversible calls you made alone.
- **Open** — risks, unverified parts, follow-ups.
- **State** — working tree or commit hash, per the interview.

## Rules

- Never claim a step passed without showing the command and result.
- Never push to the default branch or merge a PR unless the interview authorized it.
- Never silently widen the task, touch unrelated dirty files, or rewrite architecture without a reason tied to the outcome.
- If blocked, report the blocker with evidence. Don't guess in a loop.

## Harness notes

- **OpenCode:** `question` for the interview; `skill` by ID or `@name`; subagents `pstack-worker`, `pstack-judge`, `comment-sicko` with models pinned in their agent files.
- **Copilot CLI:** `ask_user` (or a direct chat question) for the interview; `/name` to invoke a skill; custom agents in `~/.copilot/agents/` (`pstack-worker`, `pstack-judge`, `comment-sicko`). With Copilot fusion, leave model selection to the harness.
- **Missing tool or agent?** Use the closest equivalent the harness has, or do the step in the main session and say so. Never assume an OpenCode-only command exists.
