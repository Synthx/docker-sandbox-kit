# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A collection of **Docker sandbox kits** ("mixins") that customize sandbox environments for AI CLI agents (Gemini, Claude, etc.). Each kit installs tools and mounts agent configuration (skills, agents, settings) into the sandbox workspace. This is configuration/manifest data — there is no build step, application code, or test suite.

## Kit structure

Each top-level directory (e.g. `gemini/`, `claude/`) is one kit and follows this convention:

```
<kit-name>/
  spec.yaml                 # the mixin manifest — kit metadata, env vars, install commands
  files/                    # files mounted into the sandbox; path under files/ mirrors the target path
    home/                   # → the sandbox home mount (/home/agent)
      .<agent>/             # agent config dir (.gemini/ or .claude/), holding:
        agents/*.md         #   agent definitions (frontmatter: name, description + system prompt body)
        skills/<name>/SKILL.md   # skill definitions (frontmatter: name, description + instructions body)
        statusline-command.sh    # optional status-line script
```

The directory name under `files/` is a literal path prefix: `files/home/.gemini/skills/foo/SKILL.md` is placed at `home/.gemini/skills/foo/SKILL.md` (i.e. `/home/agent/.gemini/skills/foo/SKILL.md`) inside the sandbox.

## spec.yaml manifest

- `schemaVersion: "1"`, `kind: mixin`
- `name` — kit name, by convention the directory name with an `-extended` suffix (e.g. `gemini-extended`); `displayName`, `description` are human-facing
- `environment.variables` — env vars injected into the sandbox
- `commands.install` — ordered list of `{ command, description, user }` run at build time. `user: "1000"` runs as the non-root sandbox user. Install commands here pull tooling from external installers (rtk, caveman) via `curl | sh` or, for Gemini, `gemini extensions install`.
- `commands.startup` — ordered commands run each time the sandbox starts (e.g. the Claude kit wires up a custom status line).

## Working conventions

- Skills and agents are Markdown with YAML frontmatter (`name`, `description`) followed by the prompt/instruction body. When adding one, match the frontmatter shape of the existing files.
- Adding a new kit means: create `<kit>/spec.yaml` with a `name` (by convention `<kit>-extended`), then place mounted files under `<kit>/files/<target-path>/`.
- `.claude/settings.local.json` only allowlists read-only `rtk` proxy commands — it is local tooling config, not part of any kit.
