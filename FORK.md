# This fork

A personal fork of [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). It installs a picked subset of the skills at user level and adapts a few of them. Everything not listed here is upstream's, unchanged, and the rest of the repo (README, `docs/`, the plugin manifests, the changelog) still describes upstream.

## What differs from upstream

- [scripts/personal-skills.txt](./scripts/personal-skills.txt): the skills this fork installs.
- [scripts/install-personal.sh](./scripts/install-personal.sh): links them into `~/.claude/skills`, `~/.agents/skills` and, where Antigravity is installed, `~/.gemini/config/skills`.
- [grilling](./skills/productivity/grilling/SKILL.md): where the harness has an `AskUserQuestion` tool, rounds and the closing confirmation go through it. The prose format stays as the fallback.
- [improve-codebase-architecture](./skills/engineering/improve-codebase-architecture/SKILL.md): honours settled records beyond ADRs when the repo's agent docs name them, writes the report to the session's scratchpad when there is one, and shows it inline in T3 Code (see [HTML-REPORT.md](./skills/engineering/improve-codebase-architecture/HTML-REPORT.md)). A wide scan uses several explorers, and each card carries its dependency category and the tests the deepening would delete.
- [codebase-design](./skills/engineering/codebase-design/DESIGN-IT-TWICE.md): "design it twice" writes interfaces in the repo's own language, asks for the tests at the interface, respects a cap on concurrent sub-agents, and in T3 Code gives each design to a different model.
- [domain-modeling](./skills/engineering/domain-modeling/SKILL.md): where the repo's agent docs name other files as the glossary or the record of decisions, it writes there, and new entries take the form the existing ones have.

The layout is upstream's on purpose and nothing is deleted, so `git merge upstream/main` conflicts only where upstream edits the same paragraphs of the changed files. Changes to a skill are added as their own paragraphs, next to upstream's text and not inside it, for the same reason.

## Install

From the main checkout (not a linked worktree):

```bash
scripts/install-personal.sh
```

Each installed skill is a symlink into the checkout, so whatever is checked out there is live and `git pull` updates it. Re-run the script after changing the list. `--dry-run` prints what would change, and `--uninstall` removes the links.

A project that carries its own copy of one of these skills gets a name clash, and the two harnesses settle it in opposite directions: Claude Code runs the user-level skill, Antigravity runs the project's. So no project keeps a copy. A change to how a skill behaves goes into this fork; a project's agent docs (`AGENTS.md`, `docs/agents/domain.md`) hold only facts about that project, such as which file is its glossary.

Antigravity documents only `name` and `description` in a skill's frontmatter, so do not count on it honouring `disable-model-invocation`: there the model may reach for a user-invoked skill unprompted.

## Update from upstream

```bash
git fetch upstream
git merge upstream/main
```

Upstream's release tooling (changesets, the plugin version, the GitHub workflows) is not used here. Leave Actions disabled on the fork.
