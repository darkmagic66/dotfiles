# OpenCode port notes

Source: [cursor/plugins `pstack`](https://github.com/cursor/plugins/tree/main/pstack) (MIT, `LICENSE` copied unchanged).

21 skills adapted for OpenCode; all are user-invoke (`disable-model-invocation: true`) except `engineering-principles`.

## Skills

- `engineering-principles` — **auto-invoke**. Digest of 8 core principles (subtract-before-you-add, laziness-protocol, fix-root-causes, prove-it-works, test-behavior-not-implementation, type-system-discipline, minimize-reader-load, encode-lessons-in-structure) plus `references/principles.md` with all 24 originals.
- User-invoke (20): `how`, `why`, `bro`, `technical-writing`, `unslop`, `reflect`, `show-me-your-work`, `create-verification-skill`, `maintain-verification-skill`, `create-formal-verification-skill`, `maintain-formal-verification-skill`, `statechart`, `arena`, `swarm`, `no-comments`, `teach-system`, `tdd-bugfix`, `correct`, `blast-radius`, `architect`.

Renames (to avoid ID collisions with mattpocock skills):

- `teach` → `teach-system` (mattpocock keeps `teach`)
- `tdd` → `tdd-bugfix` (mattpocock owns `tdd` as the auto TDD reference)

## Changes from upstream

- All slash-command references (`/why`, `/architect`, `/statechart`, `/create-verification-skill`, …) become OpenCode `@skill` mentions.
- Principle references point at `engineering-principles/references/principles.md` (the 24 individual `principle-*` skills are consolidated there instead of installed as separate skills).
- `arena` / `swarm`: Cursor model-pool rules (`~/.cursor/rules/pstack-models.mdc`, model slugs, `Task tool`) replaced with harness-neutral delegation:
  - **OpenCode:** `subagent` calls to agents `pstack-worker` (workers/candidates, model `opencode-go/deepseek-v4.1-flash`) and `pstack-judge` (read-only judge, model `opencode-go/glm-5.3-flash`).
  - **Copilot CLI:** the same agents are installed as `~/.copilot/agents/{pstack-worker,pstack-judge}.agent.md` with no `model:` field, so Copilot fusion picks the model.
  - If a harness has no subagent delegation, the skill falls back to sequential work in the main session and says so.
- `how`: spawns the built-in read-only `explore` subagent.
- `no-comments`: spawns a new `comment-sicko` subagent (ported from `pstack/agents/comment-sicko.md` to `opencode/.config/opencode/agents/comment-sicko.md`, read-only, model `opencode-go/deepseek-v4.1-flash`).
- `show-me-your-work`: transcript path is the current session only (no Cursor project paths); cross-model review uses `pstack-judge` (falls back to labeled self-review).
- `how`: OpenCode spawns the built-in read-only `explore` subagent; Copilot CLI uses its read-only explorer (or explores inline).
- `reflect`: edits the skill's source folder under `~/dotfiles/skills/`, falling back to `~/.config/opencode/skills/<skill>/`.
- `create-verification-skill` / `maintain-verification-skill`: project-local skill paths are `.opencode/skills/verify-<app>/` (was `.cursor/skills/`).
- `statechart`: copied as-is, including its 4.5 MB scripts + test corpus (runs with the Node/Bun already on this machine).

## Not ported

`poteto-mode` + its 22 playbooks, `setup-pstack`, `poteto-help`, `automate-me`, `benchmark-checklist`, `make-bot-ui`, `ketchup`/`ketchup-video`, `recall`, `reframe`, `sharpen`, `in-your-own-words`, `figure-it-out`, `no-prose`, `typescript-best-practices`, `why`/`how` variants already covered, `maintain-*` outside the selected set, and the other `principle-*` skills as standalone entries.
