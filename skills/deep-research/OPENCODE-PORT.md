# OpenCode port notes

Source: [Weizhena/Deep-Research-skills](https://github.com/Weizhena/Deep-Research-skills)
License: MIT (`LICENSE`, unchanged).
Vendored variant: `skills/research-en` only (English, non-Codex).

Modifications made for OpenCode:

- **Main skill renamed `research` → `deep-research`** (folder + frontmatter
  name) so it does not collide with mattpocock's `research` skill, which owns
  that ID. The other four keep their upstream names.
- Frontmatter trimmed to `name` + `description`. `user-invocable` and
  `allowed-tools` are Claude Code fields; OpenCode does not interpret them, and
  `allowed-tools` listed Claude tool names that do not exist here.
- Slash-command triggers (`/research`, `/research-deep`, …) are now OpenCode
  skill mentions (`@deep-research`, `@research-deep`, …).
- `AskUserQuestion` → the `question` tool.
- `web-search-agent` → the `web-search` subagent (installed below).
- The validation command now points at
  `~/.config/opencode/skills/deep-research/validate_json.py` (was
  `~/.claude/skills/research/...`) and runs through
  `uv run --with pyyaml`, because PyYAML is not installed in the system
  Python. `uv` is already on PATH via mise.
- "Disable task output" instructions removed: OpenCode subagents always run in
  the background and their chat output is not the deliverable — each item's
  JSON file is. The prompts now say so explicitly.

Supporting agent (outside the skill folder, part of the same package):

- `opencode/.config/opencode/agents/web-search.md` — ported from
  `agents/web-search-opencode.md`. Rewritten for OpenCode V2 agent config:
  legacy `tools:` and `temperature:` replaced with `permissions:` rules
  (no edit/glob/grep/nested subagents), and `model:` pinned to
  `opencode-go/kimi-k3.1-pro` instead of `openai/gpt-5.4`.
- `opencode/.config/opencode/web-search-modules/` — unchanged strategy
  modules loaded on demand by the agent.
- `OPENCODE_ENABLE_EXA=1` added to `zsh/.zshrc`; without it OpenCode exposes no
  websearch, and the workflow degrades to webfetch only.

Not ported: the `research-zh`, `research-codex-en`, and `research-codex-zh`
variants, the Claude Code agent variant, and the repo's install scripts.
