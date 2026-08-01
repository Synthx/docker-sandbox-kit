# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

One **Docker sandbox kit** ("mixin") that customizes a [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/) environment for the Claude Code CLI: it installs tooling at build time and mounts agent configuration (skills, agents, status line) into the sandbox home. This is configuration/manifest data — no compile step, no application code, no tests.

Consumers pull it straight from git, so **whatever is committed is what ships**:

```bash
sbx run claude --kit "git+https://github.com/Synthx/docker-sandbox-kit.git#dir=kit"
```

## Source of truth vs. mounted mirror (read this first)

Skills and agents exist twice:

- **Canonical**: `.apm/{skills,agents}/` — **edit these**.
- **Mirror**: `kit/files/home/.claude/{skills,agents}/` — verbatim copies, committed because that's what `sbx` fetches and mounts. Do not hand-edit; they are wiped and recopied.

There is **no sync script** — `npm run sync` and `scripts/sync-kits.sh` were removed. Mirror by hand:

```bash
rm -rf kit/files/home/.claude/skills kit/files/home/.claude/agents
cp -R .apm/skills .apm/agents kit/files/home/.claude/
```

Delete the destination dirs first, otherwise files removed from `.apm/` linger in the mirror. `diff -rq .apm/skills kit/files/home/.claude/skills` should be silent afterwards. The copy is byte-for-byte — no per-kit substitution.

`apm compile` is **not** the mirroring step: its deploy dir for the `claude` target is `/.claude/` at the repo root (`apm targets` confirms), which is gitignored local tooling output. It never writes into `kit/`.

Workflow for changing a skill or agent: edit under `.apm/` → mirror → `npm run format` → commit the canonical file and the mirror together.

## Layout

```
.apm/                                  # source of truth — EDIT HERE
  agents/*.md
  skills/<name>/SKILL.md               # plus optional sibling reference docs (e.g. ADR-FORMAT.md)
apm.yml                                # APM project manifest; targets: [claude], includes: auto
kit/                                   # the kit; any dir with a spec.yaml is one
  spec.yaml                            # the sandbox mixin manifest
  files/                               # mounted into the sandbox; path under files/ mirrors the target
    home/                              # → /home/agent
      .claude/
        agents/, skills/               #   mirror of .apm/ — generated, but tracked
        statusline-command.sh          #   kit-only, not derived from .apm/ — edit here
```

The path under `files/` is a literal prefix: `kit/files/home/.claude/skills/foo/SKILL.md` lands at `/home/agent/.claude/skills/foo/SKILL.md` in the sandbox.

The `.gitignore` entry for the root `.claude/` is anchored (`/.claude/`) on purpose — an unanchored `.claude/` would also match `kit/files/home/.claude/` and silently strip every skill and agent from the published kit. Keep the leading slash.

## Commands

```bash
npm run format        # prettier --write .
npm run format:check  # prettier --check . — the only thing CI runs
apm compile --dry-run # preview APM placement (writes to /.claude/, NOT the kit)
apm targets           # show resolved deploy dirs
```

`npm test` is a placeholder that exits 1. CI (`.github/workflows/ci.yml`) runs `npm run format:check` on push to `main` and on PRs — nothing else. Nothing formats automatically, so run Prettier before committing.

## spec.yaml manifest

`schemaVersion: "1"`, `kind: mixin`, plus `name` / `displayName` / `description`, optional `environment.variables`, and:

- `commands.install` — ordered `{ command, description, user }` run at image build time. `user: "1000"` runs as the non-root `agent` user. Current installs pull external tooling via `curl | sh` (rtk, apm).
- `commands.startup` — ordered commands run on every sandbox start. The current one `jq`-patches `/home/agent/.claude/settings.json` to wire `statusLine` to `statusline-command.sh`, creating the file and `chown`ing the dir if needed.

## Conventions

- Skills and agents are Markdown with YAML frontmatter (`name`, `description`, optionally `license` / `metadata`) followed by the instruction body. Match the shape of neighbouring files.
- `.claude/settings.local.json` allowlists read-only `rtk` proxy commands — local tooling config, not part of the kit.
