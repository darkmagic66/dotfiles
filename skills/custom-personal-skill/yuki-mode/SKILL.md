---
name: yuki-mode
description: "Run one development task end to end from a single short interview, then execute autonomously: frame, plan, build, verify, review, report. Use for /yuki-mode, \"yuki mode\", \"dev mode\", \"take this end to end\", or \"build this without checking in\"."
disable-model-invocation: true
---

# Yuki Mode

Yuki mode = one interview, then autonomy. The user is handing you the task; don't keep asking permission for reversible steps.

## The contract

- Interview **once**, at the start, with the `question` tool. 3–5 questions maximum.
- After that, decide reversible things yourself, say what you decided, and keep going.
- Stop only for: destructive or irreversible actions, credentials/secrets, spending money, a product or scope decision only the user can make, or an ambiguity that could waste substantial work.
- "Done" means **proven**: a passing check, a run, a capture. "It compiles" is not proof.

## 1. Interview

Read the repo first (`AGENTS.md`, `git status`, `git log`, test/package config) and skip anything it already answers. Then ask:

1. **Outcome** — what should be true when this is done? The user-visible behavior and how to check it.
2. **Kind** — feature, bug fix, refactor, investigation, or prototype? Infer it; ask only if unclear.
3. **Guardrails** — files/modules to leave alone, compatibility limits, dependencies to avoid.
4. **Proof** — which tests or commands must pass, and is there a manual run that proves it?
5. **End state** — verified working tree, or commit when green? Default: working tree only. No push, no merge.

## 2. Frame

- Find the smallest change that achieves the outcome.
- Bug? Reproduce it before touching code; load `diagnosing-bugs`.
- Unfamiliar area? Use `@how` / `@why` before editing.
- Risky or wide? Run `@blast-radius` before starting.
- Load `engineering-principles`; it applies for the rest of the run.

## 3. Plan

- Write a short plan: 3–7 steps, each with the proof that will show it works.
- Use `writing-plans`; if the repo is dirty or busy, isolate with `using-git-worktrees`.
- If scope grows past the agreed outcome, stop and report instead of expanding it.

## 4. Build

- Make the smallest correct change. Follow `engineering-principles`: subtract first, fix root causes, keep reader load low.
- New behavior: `tdd`, red before green. Bug: `@tdd-bugfix` when a cheap regression test exists.
- Shape unclear: `@architect` and stop at the sketch before implementing.
- Independent parallel work: `subagent-driven-development` or `dispatching-parallel-agents`. Competing candidates: `@arena`.
- Do not touch unrelated dirty files. Do not add dependencies or rework architecture without a reason tied to the outcome.

## 5. Verify

- Run the repo's checks: typecheck, lint, tests, build — whichever exist.
- Prove the actual behavior: run the app/CLI and exercise the change. Use the project's verification skill if one exists; otherwise load `verification-before-completion`.
- A cache, a self-report, or a mock passing is not proof. If a check fails, diagnose before fixing.

## 6. Review

- Load `code-review` on the diff (standards + spec). Fix real findings; reject nits and scope creep.
- Optional: `@no-comments` if the diff added narration comments.
- Re-run the proof after any fix.

## 7. Report

End with:

- **Outcome** — one sentence, tied to the interview's success criterion.
- **Changed** — files and why.
- **Proof** — commands run and their results.
- **Decisions** — reversible calls you made alone.
- **Open** — risks, unverified parts, follow-ups.
- **State** — working tree or commit hash, per the interview.

## Rules

- Never push to the default branch or merge a PR unless the interview explicitly authorized it.
- Never claim a step passed without showing the command and its result.
- If you get stuck, report the blocker with evidence; don't guess or widen the task.
- Keep the user's unrelated work intact.
