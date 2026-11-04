# OpenCode port notes

Source: [anthropics/skills](https://github.com/anthropics/skills) `skills/mcp-builder`
License: Apache 2.0 (`LICENSE.txt`, unchanged).

Modifications made for OpenCode:

- `scripts/evaluation.py` rewritten to run through `opencode run --format json`
  instead of the Anthropic Messages API. OpenCode performs the tool loop against
  the server under test; the server is injected via a temporary project
  `opencode.json` so your global config is untouched. Default model:
  `opencode-go/glm-5.3-flash` (override with `OPENCODE_EVAL_MODEL` or `--model`;
  any `provider/model` from `opencode models` works).
- `scripts/connections.py` kept for the optional direct-connection preflight
  (`pip install -r scripts/requirements.txt`; needs only the `mcp` package now).
- `requirements.txt`: dropped `anthropic`.
- `SKILL.md` + `reference/`: tool names are OpenCode's (`webfetch`, `websearch`),
  transports reduced to `stdio | http`, API-key setup removed, CLI help updated.
- `reference/node_mcp_server*.md`, `reference/mcp_best_practices.md`: unchanged.
