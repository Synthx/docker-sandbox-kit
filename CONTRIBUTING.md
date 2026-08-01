# Contributing

## Changing a skill or agent

Skills and agents live twice: the canonical copy in `.apm/{skills,agents}/`, and
a mirror under each kit's mounted agent config dir
(`kit/files/home/.claude/{skills,agents}/`). The mirror is what actually gets
mounted into the sandbox, and `sbx` fetches the kit over a `git+` URL — so the
mirror is committed, not gitignored.

1. Edit the file under `.apm/skills/` or `.apm/agents/`.
2. Mirror it into every kit. There is no sync script; copy explicitly and remove
   the old directories first so deleted files don't linger:

   ```bash
   rm -rf kit/files/home/.claude/skills kit/files/home/.claude/agents
   cp -R .apm/skills .apm/agents kit/files/home/.claude/
   ```

3. `npm run format` — CI gates on formatting.
4. Commit the canonical file **and** the regenerated mirror together.

`diff -rq .apm/skills kit/files/home/.claude/skills` should be silent; the copy
is byte-for-byte, with no per-kit substitution.

Note that `apm compile` deploys to `.claude/` at the repo root, not into the
kit — its output is local tooling config and is gitignored.

Skills and agents are Markdown with YAML frontmatter (`name`, `description`,
optionally `license` / `metadata`) followed by the prompt/instruction body —
match the shape of the existing files.

## Adding a new kit

1. Create `<kit>/spec.yaml` with a `name` (by convention `<something>-extended`,
   e.g. `claude-extended`).
2. Place mounted files under `<kit>/files/<target-path>/`.
3. Mirror `.apm/` into the new kit's agent config dir as above.

The directory name under `files/` is a literal path prefix. For example,
`kit/files/home/.claude/skills/foo/SKILL.md` is placed at
`home/.claude/skills/foo/SKILL.md` (i.e. `/home/agent/.claude/skills/foo/SKILL.md`)
inside the sandbox.

## `spec.yaml` manifest

| Field                   | Description                                                     |
| ----------------------- | --------------------------------------------------------------- |
| `schemaVersion`         | Manifest schema version (`"1"`)                                 |
| `kind`                  | Always `mixin`                                                  |
| `name`                  | Kit name (by convention `<something>-extended`)                 |
| `displayName`           | Human-facing name                                               |
| `description`           | Human-facing description                                        |
| `environment.variables` | Env vars injected into the sandbox                              |
| `commands.install`      | Ordered `{ command, description, user }` list run at build time |
| `commands.startup`      | Ordered commands run each time the sandbox starts               |

`user: "1000"` runs a command as the non-root sandbox user.

## Formatting

```bash
npm run format        # format all files with Prettier
npm run format:check  # check formatting without writing
```

`npm test` is a placeholder that exits 1 — there is no test framework. CI
(`.github/workflows/ci.yml`) runs only `npm run format:check`.
