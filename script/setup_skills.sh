#!/usr/bin/env bash
# setup_skills.sh - install agent skills via symlinks from ~/dotfiles/skills/ to each agent's discovery dir.
#
# Usage:
#   bash setup_skills.sh            # init submodules + create symlinks (idempotent)
#   bash setup_skills.sh --update   # pull latest in submodules first, then re-symlink
#
# Env:
#   SKIP_UNUSED_SUBMODULES=1        # clone only the sources this script selects
#   SKIP_SUBMODULES=1               # skip submodule init entirely
#   DOTFILES_DIR=/path/to/dotfiles  # default: ~/dotfiles
#
# Cross-OS: works on Linux, macOS, and Windows (Git Bash / WSL / Developer Mode required for symlinks).

set -euo pipefail


DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
SKILLS_DIR="$DOTFILES_DIR/skills"

# --- Skill selection --------------------------------------------------------
# Each entry: "<relative path under skills/>" — the folder containing SKILL.md.
# Use "all" for a source to install every skill/<name>/ under that submodule.

# obra/superpowers — the process backbone: brainstorm, plan, execute,
# orchestrate, isolate, verify, finish, receive review. It does not own
# implementation discipline: mattpocock supplies tdd, diagnosing-bugs and
# code-review (better references, no duplicate auto-triggers). The
# skill-first meta rule (using-superpowers) stays out on purpose.
SUPERPOWERS_SKILLS=(
  brainstorming
  writing-plans
  executing-plans
  subagent-driven-development
  dispatching-parallel-agents
  using-git-worktrees
  verification-before-completion
  receiving-code-review
  finishing-a-development-branch
)

# mattpocock/skills — implementation + design owner. Auto-invoke ones first,
# then the user-invoke command skins (they carry disable-model-invocation).
MATTP0COCK_SKILLS=(
  # model-invoke
  productivity/grilling
  productivity/writing-for-agents
  engineering/tdd
  engineering/code-review
  engineering/codebase-design
  engineering/diagnosing-bugs
  engineering/domain-modeling
  engineering/prototype
  engineering/research
  engineering/wizard
  # user-invoke
  productivity/grill-me
  productivity/handoff
  productivity/teach
  engineering/grill-with-docs
  engineering/implement
  engineering/wayfinder
  engineering/improve-codebase-architecture
  engineering/retro
)

CavEMAN_SKILLS=(all)                     # juliusbrussee/caveman — take all (caveman, cavecrew, caveman-commit, etc.)

SKILL_TISSUE_SKILLS=(cvmn)               # skill-tissue/skills — cvmn only (backseat is a custom copy below)

# Plain folders (always installed, no submodule)

# Written by you, no upstream — globbed, so adding or moving one needs no edit here.
CUSTOM_SKILLS_DIR="$SKILLS_DIR/custom-personal-skill"

# Vendored from upstream and adapted — provenance lives in each folder
# (LICENSE.txt / OPENCODE-PORT.md). Listed explicitly so a moved or renamed
# one fails loudly instead of silently dropping out of every agent.
ADAPTED_SKILLS=(frontend-design mcp-builder skill-creator herdr feel-lab)

# Vendored collections: one folder containing sibling skills, each installed
# individually. deep-research's main skill was renamed from `research` to avoid
# colliding with mattpocock's `research` (see its OPENCODE-PORT.md).
# pstack-skills: 21 adapted from cursor/plugins pstack. All user-invoke except
# engineering-principles; see its OPENCODE-PORT.md.
SKILL_COLLECTIONS=(deep-research pstack-skills)

# --- Agent skill discovery dirs --------------------------------------------
# Edit this list to add/remove agents. Each agent will get symlinks to every skill.
AGENT_SKILL_DIRS=(
  "$HOME/.config/opencode/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.agents/skills"
)

# --- OS detection -----------------------------------------------------------
is_windows() {
  [[ "${OSTYPE:-}" == msys* || "${OSTYPE:-}" == cygwin* || "${OS:-}" == "Windows_NT" ]]
}

link_skill() {
  local src="$1" dest="$2"
  if is_windows; then
    # Windows: use mklink /D for directory junction (needs Developer Mode or admin)
    cmd //c rmdir "$dest" 2>/dev/null || true
    cmd //c mklink //J "$dest" "$src" >/dev/null
  else
    ln -sfn "$src" "$dest"
  fi
}

# --- Update submodules if requested ----------------------------------------
if [[ "${1:-}" == "--update" ]]; then
  echo "Updating skill submodules to latest upstream..."
  git -C "$DOTFILES_DIR" submodule update --remote --merge
  echo "Submodules updated. Remember to commit + push the new pinned commits."
  echo
fi

# --- Init submodules (idempotent) ------------------------------------------
# Restricted/company networks: SKIP_UNUSED_SUBMODULES=1 initializes only the
# sources this script selects (skips vercel-skills, agent-browser, luxor).
# SKIP_SUBMODULES=1 skips submodule init entirely (already-cloned sources only).
if [[ "${SKIP_SUBMODULES:-0}" == "1" ]]; then
  echo "Skipping submodule init (SKIP_SUBMODULES=1)."
elif [[ "${SKIP_UNUSED_SUBMODULES:-0}" == "1" ]]; then
  echo "Initializing only the submodules this script selects..."
  git -C "$DOTFILES_DIR" submodule update --init --recursive \
    skills/superpowers \
    skills/mattpocock-skills \
    skills/caveman \
    skills/skill-tissue-skills \
    skills/understand-anything
else
  echo "Initializing skill submodules..."
  git -C "$DOTFILES_DIR" submodule update --init --recursive
fi

# --- Collect skill paths to install ----------------------------------------
declare -a SKILL_PATHS=()

expand_source() {
  local submodule_dir="$1"
  local skill_list=("${@:2}")
  local base="$SKILLS_DIR/$submodule_dir"
  if [[ ! -d "$base" ]]; then
    echo "  warning: $base not found, skipping"
    return
  fi
  for entry in "${skill_list[@]}"; do
    if [[ "$entry" == "all" ]]; then
      # Find every folder containing a SKILL.md under skills/<submodule>/skills/*/
      local found_dir
      for found_dir in "$base"/skills/*/; do
        [[ -d "$found_dir" ]] || continue
        # Skip if it's a nested category folder (matt has engineering/, productivity/, etc.)
        # Heuristic: nested category = no SKILL.md directly inside, but has subfolders with SKILL.md
        if [[ -f "$found_dir/SKILL.md" ]]; then
          SKILL_PATHS+=("$found_dir")
        else
          # Nested category — recurse one level
          local nested
          for nested in "$found_dir"*/; do
            [[ -d "$nested" && -f "$nested/SKILL.md" ]] && SKILL_PATHS+=("$nested")
          done
        fi
      done
    else
      # Specific path like "productivity/grill-me"
      local target="$base/skills/$entry"
      if [[ -d "$target" && -f "$target/SKILL.md" ]]; then
        SKILL_PATHS+=("$target/")
      else
        echo "  warning: $target not found or missing SKILL.md, skipping"
      fi
    fi
  done
}

echo "Collecting skills..."
expand_source "superpowers"        "${SUPERPOWERS_SKILLS[@]}"
expand_source "mattpocock-skills" "${MATTP0COCK_SKILLS[@]}"
expand_source "caveman"           "${CavEMAN_SKILLS[@]}"
expand_source "skill-tissue-skills" "${SKILL_TISSUE_SKILLS[@]}"

# understand-anything (Egonex-AI) — skills sit one level deeper, under
# understand-anything-plugin/skills/, so expand_source can't reach them.
expand_source_deep() {
  local root="$1"
  if [[ ! -d "$root/skills" ]]; then
    echo "  warning: $root/skills not found, skipping"
    return
  fi
  local d
  for d in "$root"/skills/*/; do
    [[ -f "$d/SKILL.md" ]] && SKILL_PATHS+=("$d")
  done
  # understand-dashboard resolves its dashboard app through the universal
  # plugin-root symlink; create it once, like the official installer does.
  if [[ ! -e "$HOME/.understand-anything-plugin" ]]; then
    ln -s "$root" "$HOME/.understand-anything-plugin"
    echo "  linked $HOME/.understand-anything-plugin → $root"
  fi
}
expand_source_deep "$SKILLS_DIR/understand-anything/understand-anything-plugin"

# Custom skills written by you — auto-discovered from the folder.
if [[ -d "$CUSTOM_SKILLS_DIR" ]]; then
  for skill_dir in "$CUSTOM_SKILLS_DIR"/*/; do
    [[ -f "$skill_dir/SKILL.md" ]] && SKILL_PATHS+=("$skill_dir")
  done
else
  echo "  warning: $CUSTOM_SKILLS_DIR not found, skipping"
fi

# Adapted from upstream — explicit list.
for name in "${ADAPTED_SKILLS[@]}"; do
  local_dir="$SKILLS_DIR/$name"
  if [[ -d "$local_dir" && -f "$local_dir/SKILL.md" ]]; then
    SKILL_PATHS+=("$local_dir/")
  else
    echo "  warning: $local_dir not found or missing SKILL.md, skipping"
  fi
done

# Vendored collections — every child folder holding a SKILL.md.
for name in "${SKILL_COLLECTIONS[@]}"; do
  coll_dir="$SKILLS_DIR/$name"
  if [[ -d "$coll_dir" ]]; then
    for skill_dir in "$coll_dir"/*/; do
      [[ -f "$skill_dir/SKILL.md" ]] && SKILL_PATHS+=("$skill_dir")
    done
  else
    echo "  warning: $coll_dir not found, skipping"
  fi
done

echo "Found ${#SKILL_PATHS[@]} skills to install."

# --- Create symlinks for each agent ----------------------------------------
for agent_dir in "${AGENT_SKILL_DIRS[@]}"; do
  echo "Installing to: $agent_dir"
  mkdir -p "$agent_dir"
  for skill_path in "${SKILL_PATHS[@]}"; do
    skill_name="$(basename "$skill_path")"
    dest="$agent_dir/$skill_name"
    link_skill "$skill_path" "$dest"
  done
done

echo
echo "Done. Installed ${#SKILL_PATHS[@]} skills to ${#AGENT_SKILL_DIRS[@]} agent dirs."

# --- Copilot CLI custom agents ---------------------------------------------
# Symlinked separately from skills: Copilot CLI reads personal agents from
# ~/.copilot/agents (or $COPILOT_HOME/agents), not from the skill dirs. The
# agent files omit `model` so Copilot's model selection (fusion) chooses it.
COPILOT_AGENTS_SRC="$DOTFILES_DIR/copilot/agents"
COPILOT_AGENTS_DIR="${COPILOT_HOME:-$HOME/.copilot}/agents"
if [[ -d "$COPILOT_AGENTS_SRC" ]]; then
  mkdir -p "$COPILOT_AGENTS_DIR"
  for agent_file in "$COPILOT_AGENTS_SRC"/*.agent.md; do
    [[ -f "$agent_file" ]] || continue
    ln -sfn "$agent_file" "$COPILOT_AGENTS_DIR/$(basename "$agent_file")"
  done
  echo "Linked Copilot CLI agents to: $COPILOT_AGENTS_DIR"
fi

echo
echo "To update skills later:   bash $DOTFILES_DIR/script/setup_skills.sh --update"
echo "To add a new skill:       see $SKILLS_DIR/README.md"
