#!/usr/bin/env bash
set -euo pipefail

# Installs this fork's picked skills at user level, for every harness on the
# machine that reads one of these directories:
#   - ~/.claude/skills: Claude Code
#   - ~/.agents/skills: OpenCode, Codex, Antigravity CLI in a terminal, and
#     other Agent Skills harnesses
#   - ~/.gemini/config/skills: Antigravity CLI started by T3 Code, which does
#     not see ~/.agents/skills. Only where ~/.gemini/config exists.
#
# Each entry is a symlink into this checkout, so `git pull` here updates the
# installed skills. The picked set is scripts/personal-skills.txt.
#
# Unlike link-skills.sh, this script never deletes a real directory: a name
# that is taken by something else is reported and left alone. It does remove
# its own stale links, the ones that point into this checkout for a skill that
# is no longer picked.
#
#   scripts/install-personal.sh              link the picked skills
#   scripts/install-personal.sh --dry-run    print what would change
#   scripts/install-personal.sh --uninstall  remove every link into this checkout

REPO="$(cd "$(dirname "$0")/.." && pwd -P)"
LIST="$REPO/scripts/personal-skills.txt"
DESTS=("$HOME/.claude/skills" "$HOME/.agents/skills")
[ -d "$HOME/.gemini/config" ] && DESTS+=("$HOME/.gemini/config/skills")

dry_run=false
uninstall=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=true ;;
    --uninstall) uninstall=true ;;
    *)
      echo "usage: $0 [--dry-run] [--uninstall]" >&2
      exit 2
      ;;
  esac
done

# A linked worktree is temporary. Links into one break when it is removed, so
# install only from the main checkout.
git_dir="$(git -C "$REPO" rev-parse --absolute-git-dir)"
common_dir="$(cd "$REPO" && cd "$(git rev-parse --git-common-dir)" && pwd -P)"
if [ "$git_dir" != "$common_dir" ]; then
  echo "error: $REPO is a linked worktree. Run this from the main checkout." >&2
  exit 1
fi

run() {
  if $dry_run; then
    echo "would: $*"
  else
    "$@"
  fi
}

names=()
srcs=()
if ! $uninstall; then
  while IFS= read -r line; do
    name="${line%%#*}"
    name="${name//[[:space:]]/}"
    [ -n "$name" ] || continue

    matches=()
    for candidate in "$REPO"/skills/*/"$name"; do
      case "$candidate" in */deprecated/*) continue ;; esac
      [ -f "$candidate/SKILL.md" ] && matches+=("$candidate")
    done
    if [ "${#matches[@]}" -ne 1 ]; then
      echo "error: '$name' matches ${#matches[@]} skills under $REPO/skills, expected 1." >&2
      exit 1
    fi
    names+=("$name")
    srcs+=("${matches[0]}")
  done <"$LIST"
fi

failed=false
for dest in "${DESTS[@]}"; do
  run mkdir -p "$dest"

  # Drop this checkout's links that are no longer picked.
  if [ -d "$dest" ]; then
    for link in "$dest"/*; do
      [ -L "$link" ] || continue
      case "$(readlink "$link")" in "$REPO"/skills/*) ;; *) continue ;; esac
      keep=false
      for name in "${names[@]:-}"; do
        [ "$(basename "$link")" = "$name" ] && keep=true
      done
      if ! $keep; then
        run rm "$link"
        $dry_run || echo "removed $link"
      fi
    done
  fi

  for i in "${!names[@]}"; do
    target="$dest/${names[$i]}"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "skipped $target: it exists and is not a symlink." >&2
      failed=true
      continue
    fi
    if [ -L "$target" ]; then
      case "$(readlink "$target")" in
        "$REPO"/skills/*) ;;
        *)
          echo "skipped $target: it links somewhere else ($(readlink "$target"))." >&2
          failed=true
          continue
          ;;
      esac
    fi
    run ln -sfn "${srcs[$i]}" "$target"
    $dry_run || echo "linked $target -> ${srcs[$i]}"
  done
done

if $failed; then
  exit 1
fi
