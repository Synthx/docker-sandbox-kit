# docker-sandbox-kit

A collection of **Docker sandbox kits** ("mixins") that customize sandbox
environments for AI CLI agents (Gemini, Claude, etc.). Each kit installs tools
and mounts agent configuration — skills, agents, and settings — into the sandbox
workspace.

This repo is configuration/manifest data: there is no build step or application
code.

## Before starting

AI CLI agents can run arbitrary commands and edit files autonomously. Running
them directly on your machine puts your filesystem, credentials, and network at
risk from mistakes or prompt injection. Running them inside an **isolated
container** contains that blast radius: the agent operates in a disposable
sandbox with a scoped workspace instead of your host.

These kits are built for [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/),
so you'll need the sandbox CLI (`sbx`) installed first. See the
[Docker Sandboxes docs](https://docs.docker.com/ai/sandboxes/) for setup.

## Kit structure

Each top-level directory is one kit and follows this convention:

```
<kit-name>/
  spec.yaml                          # the mixin manifest — metadata, env vars, install commands
  files/                             # files mounted into the sandbox (path mirrors the target)
    home/                            # → the sandbox home mount (/home/agent)
      .<agent>/                      # agent config dir (.gemini/ or .claude/)
        agents/*.md                  #   agent definitions
        skills/<name>/SKILL.md       #   skill definitions
        statusline-command.sh        #   optional status-line script
```

## Usage

Point the `sbx` CLI at a kit with `--kit`, using a `git+` URL and a `#dir=`
fragment to select the kit directory within the repo:

```bash
sbx run gemini --kit "git+https://github.com/Synthx/docker-sandbox-kit.git#dir=gemini"
sbx run claude --kit "git+https://github.com/Synthx/docker-sandbox-kit.git#dir=claude"
```

The mounted agents and skills then become available to the agent running inside
the sandbox.

## Available kits

- **`gemini/`** (`gemini-extended`) — Kit for the Gemini CLI. Installs
  [rtk](https://github.com/rtk-ai/rtk) and
  [caveman](https://github.com/JuliusBrussee/caveman) (as a Gemini extension),
  and mounts a commit-organizer agent plus `code-review`, `grill-me`, and
  `to-spec` skills.
- **`claude/`** (`claude-extended`) — Kit for the Claude Code CLI. Installs
  [rtk](https://github.com/rtk-ai/rtk) and
  [caveman](https://github.com/JuliusBrussee/caveman), mounts the same
  commit-organizer agent and `code-review`, `grill-me`, and `to-spec` skills,
  and adds a custom status line.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the kit and `spec.yaml` conventions
and formatting commands.
