# docker-sandbox-kit

A **Docker sandbox kit** ("mixin") that customizes a sandbox environment for the
Claude Code CLI. It installs tools and mounts agent configuration — skills,
agents, and a status line — into the sandbox workspace.

This repo is configuration/manifest data: there is no build step or application
code.

## Before starting

AI CLI agents can run arbitrary commands and edit files autonomously. Running
them directly on your machine puts your filesystem, credentials, and network at
risk from mistakes or prompt injection. Running them inside an **isolated
container** contains that blast radius: the agent operates in a disposable
sandbox with a scoped workspace instead of your host.

This kit is built for [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/),
so you'll need the sandbox CLI (`sbx`) installed first. See the
[Docker Sandboxes docs](https://docs.docker.com/ai/sandboxes/) for setup.

## Repo structure

```
.apm/                                # canonical skills & agents — edit here
  agents/*.md                        #   agent definitions
  skills/<name>/SKILL.md             #   skill definitions
kit/                                 # the kit; any dir with a spec.yaml is one
  spec.yaml                          # the mixin manifest — metadata, env vars, install commands
  files/                             # files mounted into the sandbox (path mirrors the target)
    home/                            # → the sandbox home mount (/home/agent)
      .claude/                       # agent config dir
        agents/, skills/             #   mirrored from .apm/ — do not hand-edit
        statusline-command.sh        #   status-line script, edited in place
```

The mirrored copies under `kit/files/` are committed on purpose: `sbx` fetches
the kit over a `git+` URL, so anything not in git is not in the sandbox.

## Usage

Point the `sbx` CLI at the kit with `--kit`, using a `git+` URL and a `#dir=`
fragment to select the kit directory within the repo:

```bash
sbx run claude --kit "git+https://github.com/Synthx/docker-sandbox-kit.git#dir=kit"
```

The mounted agents and skills then become available to Claude Code running
inside the sandbox.

## What the kit provides

`kit/` (manifest name `claude-extended`) installs
[rtk](https://github.com/rtk-ai/rtk) and
[apm](https://github.com/danielmeppiel/apm), adds a custom status line, and
mounts a commit-organizer agent plus the `code-review`, `domain-modeling`,
`grill-me`, `grill-me-with-docs`, `karpathy-guidelines`, and `to-spec` skills.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the kit and `spec.yaml` conventions,
how to change a skill or agent, and formatting commands.
