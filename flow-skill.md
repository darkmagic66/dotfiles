# Meta-skills flow

How the skill set runs a development task.

**Legend:** `auto` = model-invoke, fires when relevant (eligible, not guaranteed) · `@name` = user-invoke, you type it · `{sub}` = background subagent.

## Ownership: one owner per job

- **Superpowers — the process backbone.** Brainstorm → plan → execute/orchestrate → worktrees → verify → finish → receive review. It does not own implementation discipline.
- **Mattpocock — implementation discipline + design.** `tdd`, `diagnosing-bugs`, `code-review`, `codebase-design`, `domain-modeling`, `to-spec`/`to-tickets`, `research`, `wizard`.
- **Pstack — quality/rigor.** `engineering-principles` auto, plus explicit commands: `how`/`why`, `unslop`, `correct`, `blast-radius`, `arena`/`swarm`, verification skills.
- **Tstack — PR lifecycle.** Deferred; ship is manual for now.
- `using-superpowers` (the "invoke a skill before ANY response" rule) is intentionally not installed: too noisy with this many skills.

```mermaid
flowchart TD
  R[Request] --> Q{What kind?}

  Q -->|"build something new"| B[brainstorming auto]
  Q -->|"plan/design to stress"| G["@grilling or @grill-with-docs"]
  Q -->|"something is broken"| D[diagnosing-bugs auto]
  Q -->|"explain existing code"| H["@how / @why"]
  Q -->|"is this safe?"| BR["@blast-radius"]

  B --> S[to-spec auto]
  G --> S
  S --> TK[to-tickets auto]
  TK --> P["writing-plans auto<br/>or @wayfinder for multi-session work"]
  H --> P
  BR --> P

  P --> W[using-git-worktrees auto]
  W --> X["executing-plans auto<br/>or subagent-driven-development"]
  D --> T["tdd auto<br/>or @tdd-bugfix"]

  X --> I[implementation]
  T --> I
  I --> PR[engineering-principles auto<br/>subtract · laziness · root cause · types · reader load]
  PR --> TDD[tdd auto]
  TDD --> V{Prove it}

  V --> VB[verification-before-completion auto]
  V --> CV["@create-verification-skill"]
  V --> FV["@create-formal-verification-skill / @statechart"]
  VB --> CR[code-review auto]
  CV --> CR
  FV --> CR

  CR --> RC[receiving-code-review auto]
  RC --> NC["@no-comments"]
  RC --> ICA["@improve-codebase-architecture"]
  RC --> SHIP[Ship]
  SHIP --> REF["@reflect · @handoff · @retro"]

  X -.-> AR["@arena / @swarm {sub}"]
  AR -.-> I
```

## The one-line version

```
frame → to-spec → to-tickets → writing-plans → worktree
  → execute + tdd + principles
  → verify (proof, not "it compiles")
  → code-review → receiving-code-review
  → ship → @reflect
```

## Stage by stage

| # | Stage | Auto | You invoke when you want |
|---|---|---|---|
| 1 | **Frame** | `brainstorming`, `research` | `@grilling`, `@grill-with-docs`, `@how`, `@why`, `@blast-radius` |
| 2 | **Spec** | `to-spec` → `to-tickets` | `@implement`, `@implement-spec`, `@wayfinder` (huge work), `@setup-matt-pocock-skills` (once per repo) |
| 3 | **Plan & isolate** | `writing-plans`, `using-git-worktrees` | — |
| 4 | **Build** | `executing-plans`, `subagent-driven-development`, `tdd`, `engineering-principles`, `diagnosing-bugs` | `@architect`, `@prototype`, `@tdd-bugfix`, `@arena`, `@swarm`, `@wizard` |
| 5 | **Verify** | `verification-before-completion` | `@create-verification-skill`, `@maintain-verification-skill`, `@create-formal-verification-skill`, `@maintain-formal-verification-skill`, `@statechart`, `@show-me-your-work` |
| 6 | **Review** | `code-review`, `receiving-code-review` | `@no-comments`, `@improve-codebase-architecture` |
| 7 | **Ship** | — (tstack deferred; manual commit / PR) | — |
| 8 | **Close** | — | `@reflect`, `@retro`, `@handoff` |

## When developing something

You type **one sentence**. Example: `add CSV export to the settings page`.

Then, without typing anything else:

| Step | Fires | What it does |
|---|---|---|
| 1 | `brainstorming` **auto** | asks the 2–3 questions that matter (format, scope, empty state) |
| 2 | `to-spec` → `to-tickets` **auto** | writes the spec + tickets |
| 3 | `writing-plans` **auto** | turns tickets into an ordered plan |
| 4 | `using-git-worktrees` **auto** | isolates the work if the repo is busy |
| 5 | `executing-plans` **auto** | works through the plan |
| 6 | `tdd` + `engineering-principles` **auto** | red→green; subtract-before-add, root causes, types |
| 7 | `verification-before-completion` **auto** | proves it by running the thing, not "it compiles" |
| 8 | `code-review` **auto** | standards + spec review of the diff |
| 9 | `receiving-code-review` **auto** | applies real findings, rejects nits |
| 10 | — | you merge / commit |

**What you actually type: the one sentence.**

- **Auto-invoke = eligible, not guaranteed.** The model sees the description and decides. If a step matters, type `@name` to force it.
- Run `@setup-matt-pocock-skills` once per repo before the first `to-spec` / `to-tickets`.

### Bug-fix flow

```
You: checkout crashes when the cart is empty
```

Auto: `diagnosing-bugs` → `tdd` → `verification-before-completion` → `code-review` → `receiving-code-review`.

Add when needed: `@tdd-bugfix` (force failing-test-first), `@blast-radius` (fear it broke something else), `@why` (why is it built this way).

## When to invoke yourself

| You want | Type |
|---|---|
| Run a task end to end with one interview | `@yuki-mode` |
| Stress-test the plan before coding | `@grilling` or `@grill-with-docs` |
| Understand existing code first | `@how` / `@why` |
| Know what a change might break | `@blast-radius` |
| Force a regression test first | `@tdd-bugfix` |
| Design the interface before code | `@architect` |
| Parallel candidates | `@arena` |
| Parallel coverage / races | `@swarm` |
| Project-specific proof | `@create-verification-skill` |
| Unattended run with a decision trail | `@show-me-your-work` |
| Clean up comments | `@no-comments` |
| Architecture deepening | `@improve-codebase-architecture` |
| Plain explanation | `@teach-system`, `@bro` |
| Docs / RFC / PR prose | `@technical-writing`, `@unslop` |
| End-of-session learning | `@reflect`, `@retro`, `@handoff` |

## Subagents

| Subagent | Spawned by | Model |
|---|---|---|
| `explore` | `@how` (read-only walkthrough) | session default |
| `pstack-worker` | `@arena`, `@swarm` | `opencode-go/deepseek-v4.1-flash` |
| `pstack-judge` | `@arena`, `@show-me-your-work` | `opencode-go/glm-5.3-flash` |
| `comment-sicko` | `@no-comments` | `opencode-go/deepseek-v4.1-flash` |
| `web-search` | `@deep-research` | `opencode-go/kimi-k3.1-pro` |
| `general` | `to-spec`, `code-review`, `research` | session default |

## Notes

- `tstack` (PR lifecycle) is ignored for now; ship is manual commit / PR.
- `engineering-principles` is the only pstack skill that auto-invokes (digest of 8 rules + full 24 in `references/principles.md`). Everything else from pstack is `@`-invoked.
