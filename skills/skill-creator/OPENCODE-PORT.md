# OpenCode port notes

Source: [anthropics/skills](https://github.com/anthropics/skills) `skills/skill-creator`
License: Apache 2.0 (`LICENSE.txt`, unchanged).

Modifications made for OpenCode:

- Core loop is unchanged: draft → spawn paired subagent runs (with/without
  skill) → grade → aggregate benchmark → review in the eval viewer → iterate.
  `agents/`, `references/`, `eval-viewer/` are untouched.
- **Removed** the Claude Code-only description optimizer:
  `scripts/run_eval.py`, `scripts/run_loop.py`,
  `scripts/improve_description.py`, `scripts/generate_report.py`,
  `scripts/utils.py`. Nothing on OpenCode maps to `claude -p` or the
  `.claude/commands` trigger-discovery trick it relied on.
- Replaced with a manual pass ("Description checks" in SKILL.md):
  generate the trigger query set (unchanged), review with the user in the
  `assets/eval_review.html` form (still works), then check triggering by hand
  via the harness's skills list / discovery-dir symlinks (presence) and judged
  `opencode run` sessions (firing).
- `SKILL.md`: Claude.ai / Cowork sections collapsed into one
  "OpenCode-specific instructions" section; timing data is now optional
  (`aggregate_benchmark.py` already tolerated missing timers); Claude/Anthropic
  prose neutralized; packaging note says skills install as folders, PyYAML
  needed (`pip install pyyaml`).
- Remaining scripts are stdlib-only except `quick_validate.py`/`package_skill.py`
  (PyYAML).
