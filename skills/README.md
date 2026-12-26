# Skills

Single source of truth for agent skills. Each subfolder is either a git submodule (tracking an upstream skill repo) or a plain folder (your custom skills).

`script/setup_skills.sh` symlinks every skill into each agent's discovery dir so the same skill works in opencode, Claude Code, Codex, and any other `.agents/`-compatible tool.

## Layout

```
skills/
├── superpowers/           (submodule: obra/superpowers, pinned to release tag)
├── mattpocock-skills/     (submodule: mattpocock/skills)
├── caveman/               (submodule: juliusbrussee/caveman)
├── skill-tissue-skills/   (submodule: skill-tissue/skills — cvmn)
├── understand-anything/   (submodule: Egonex-AI/Understand-Anything — understand, understand-dashboard, etc.)
├── custom-personal-skill/ (plain folders you wrote or edited — globbed, installed automatically)
│   ├── backseat/
│   ├── explaining-concepts/
│   ├── karpathy-guidelines/
│   ├── mental-sweat/
│   ├── real-workout/
│   ├── review-ubiquitous-language/
│   ├── write-type-safe-typescript/
│   └── writing-process-reports/
├── frontend-design/       (plain folder, vendored from anthropics/skills, Apache 2.0)
├── mcp-builder/           (plain folder, vendored from anthropics/skills, adapted for OpenCode)
├── skill-creator/         (plain folder, vendored from anthropics/skills, adapted for OpenCode)
├── feel-lab/              (plain folder, vendored from gist by narze, adapted for OpenCode — 41 perceived-performance techniques)
├── deep-research/         (plain folder, vendored from Weizhena/Deep-Research-skills, MIT, adapted — 5 skills; user-invoke, needs the web-search agent)
├── pstack-skills/         (plain folder collection, adapted from cursor/plugins pstack, MIT — 21 skills: engineering-principles auto + 20 user-invoke; see OPENCODE-PORT.md)
│
│   -- kept for later: cloned by setup, but NOT added to setup_skills.sh yet --
├── vercel-skills/         (submodule: vercel-labs/skills — find-skills)
├── agent-browser/         (submodule: vercel-labs/agent-browser — agent-browser; also needs npm i -g agent-browser + agent-browser install)
└── luxor-claude-marketplace/ (submodule: manutej/luxor-claude-marketplace — playwright-visual-testing)
```

### Skills kept but not installed

`vercel-skills`, `agent-browser`, and `luxor-claude-marketplace` are submodules on
purpose: `setup_skills.sh` does not select any skill from them, so they are cloned
but never symlinked or advertised. To enable one later:

- **find-skills** — add `VERCEL_SKILLS=(find-skills)` and
  `expand_source "vercel-skills" "${VERCEL_SKILLS[@]}"`.
- **agent-browser** — same pattern, plus install its runtime
  (`npm i -g agent-browser && agent-browser install`).
- **playwright-visual-testing** — its SKILL.md sits at
  `plugins/luxor-specialized-tools/skills/playwright-visual-testing/`, so
  `expand_source` cannot reach it; add its folder path directly. It also expects
  a Playwright MCP server.

## Cross-harness notes

- Skills are symlinked to `~/.agents/skills` among the four agent dirs; GitHub
  Copilot CLI also reads `~/.agents/skills`, so the same skills load there
  (invoke with `/skill-name` in a prompt). Copilot CLI ignores
  `disable-model-invocation`, so user-invoke skills may auto-trigger there.
- `setup_skills.sh` also links `copilot/agents/*.agent.md` to
  `~/.copilot/agents/` for Copilot CLI custom subagents
  (`pstack-worker`, `pstack-judge`, `comment-sicko`). They omit `model`, so
  Copilot fusion selects it. OpenCode equivalents live in
  `opencode/.config/opencode/agents/`.

## Setup on a new machine

After cloning the dotfiles repo:

```bash
bash ~/dotfiles/script/setup_skills.sh
```

This inits the submodules and symlinks every selected skill into:
- `~/.config/opencode/skills/`
- `~/.claude/skills/`
- `~/.codex/skills/`
- `~/.agents/skills/`

It also links `copilot/agents/*.agent.md` into `~/.copilot/agents/`.

### Company / restricted network

`bootstrap ai` runs extra installers (graphify, ocr, pi, rtk); for skills only,
run `script/setup_skills.sh` directly.

- Clone over HTTPS if SSH is blocked:
  `git clone https://github.com/darkmagic66/dotfiles.git ~/dotfiles`
- Skip the unused submodules (vercel-skills, agent-browser, luxor):
  `SKIP_UNUSED_SUBMODULES=1 bash ~/dotfiles/script/setup_skills.sh`
- Skip submodule init entirely (sources already present):
  `SKIP_SUBMODULES=1 bash ~/dotfiles/script/setup_skills.sh`

Submodules are public HTTPS repos, so they need GitHub access but no SSH key.
If a selected source is missing, the script warns and continues with the rest.

## Update skills to latest upstream

```bash
bash ~/dotfiles/script/setup_skills.sh --update
cd ~/dotfiles && git add skills/ && git commit -m "update skill submodules"
git push
```

Pull on other machines and rerun `setup_skills.sh` to apply the new pinned commits.

## Pin a submodule to a release tag

Superpowers ships tagged releases. To pin to a specific version:

```bash
cd ~/dotfiles/skills/superpowers
git fetch --tags
git checkout v6.2.0
cd ~/dotfiles
git add skills/superpowers
git commit -m "pin superpowers to v6.2.0"
git push
```

## Add a new skill from a mattpocock repo

1. Edit `MATTP0COCK_SKILLS` array in `~/dotfiles/script/setup_skills.sh`
2. Add the relative path under `skills/` (e.g. `engineering/improve-codebase-architecture`)
3. Rerun:

```bash
bash ~/dotfiles/script/setup_skills.sh
git add script/setup_skills.sh
git commit -m "add improve-codebase-architecture skill"
git push
```

## Add a skill from a new upstream repo

1. Add it as a submodule:

```bash
cd ~/dotfiles
git submodule add https://github.com/<owner>/<repo>.git skills/<name>
git commit -m "add <name> skill submodule"
```

2. Edit `script/setup_skills.sh`:
   - Add a new array (e.g. `NEWREPO_SKILLS=(all)` or list specific skill paths)
   - Add an `expand_source "<name>" "${NEWREPO_SKILLS[@]}"` line in the collection section

3. Rerun `setup_skills.sh`, commit, push.

## Add a custom skill you wrote

1. Create the folder + SKILL.md under `custom-personal-skill/`:

```bash
mkdir -p ~/dotfiles/skills/custom-personal-skill/<my-skill>
$EDITOR ~/dotfiles/skills/custom-personal-skill/<my-skill>/SKILL.md
```

2. SKILL.md must start with YAML frontmatter:

```yaml
---
name: my-skill
description: One-line description of what this skill does and when to use it.
---
```

Rules for `name`:
- 1-64 chars, lowercase alphanumeric + single hyphens
- Must match the folder name

3. Rerun `setup_skills.sh` — the folder is discovered by glob, so there is
   nothing to add to the script. Commit and push.

To vendor a skill from upstream and adapt it, put it at `skills/<name>/` and add
`<name>` to `ADAPTED_SKILLS` in `script/setup_skills.sh` so a rename fails loudly
instead of silently dropping it.

## Add a new agent to symlink to

Edit `AGENT_SKILL_DIRS` in `script/setup_skills.sh`:

```bash
AGENT_SKILL_DIRS=(
  "$HOME/.config/opencode/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.agents/skills"
  "$HOME/.config/some-new-agent/skills"   # add here
)
```

Rerun `setup_skills.sh`.

## What gets installed where

| Agent | Discovery path | Source |
|---|---|---|
| opencode | `~/.config/opencode/skills/<name>/SKILL.md` | symlink → `~/dotfiles/skills/<src>/...` |
| Claude Code | `~/.claude/skills/<name>/SKILL.md` | symlink → `~/dotfiles/skills/<src>/...` |
| Codex | `~/.codex/skills/<name>/SKILL.md` | symlink → `~/dotfiles/skills/<src>/...` |
| Generic `.agents/` | `~/.agents/skills/<name>/SKILL.md` | symlink → `~/dotfiles/skills/<src>/...` |

## Cross-OS notes

- **Linux/macOS**: `ln -sfn` for symlinks
- **Windows**: `mklink /J` for directory junctions (requires Developer Mode enabled or admin)
  - Enable Developer Mode: Settings → Update & Security → For Developers
- WSL: works like Linux

## Notes on rtk

If you use `rtk` (the AI-friendly shell wrapper from rtk-ai/rtk), note that `rtk find` does not support compound predicates (`-not`, `-exec`, `-delete`, etc.). For complex find operations, use `/usr/bin/find` directly. rtk is fine for basic commands like `rtk ls`, `rtk cat`, `rtk grep`.

## Removing a skill

1. Remove it from the corresponding array in `script/setup_skills.sh`
2. Rerun `setup_skills.sh` (existing symlinks for removed skills will be stale — delete them manually or run `setup_skills.sh --clean`)
3. For submodules you no longer want:

```bash
cd ~/dotfiles
git submodule deinit -f skills/<name>
git rm skills/<name>
git commit -m "remove <name> skill submodule"
```