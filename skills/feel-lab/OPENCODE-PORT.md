# Provenance / OpenCode port notes

Source: gist [narze/3ec45dc0f608d0e1bde6ca217119f256](https://gist.github.com/narze/3ec45dc0f608d0e1bde6ca217119f256)
Author: Teepagorn Champ Wuttipitayamongkol (`narze`) — "Feel-lab Agent Skill"
License: none stated in the gist.

## Changes

- Trigger text made harness-neutral: `@feel-lab` (OpenCode) / `/feel-lab` (Copilot CLI).
- Last line adjusted because the gist contains only `SKILL.md` — no `feellab.html`
  demo file is bundled; the skill now offers to build one instead of pointing at it.
- `disable-model-invocation: true` kept: user-invoke in OpenCode. Copilot CLI
  ignores that field, so it may auto-trigger there.
- Content of the 41-technique catalogue is otherwise unchanged.
