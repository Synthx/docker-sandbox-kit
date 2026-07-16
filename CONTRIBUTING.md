# Contributing

## Adding a new kit

1. Create `<kit>/spec.yaml` with a `name` (by convention the directory name with
   an `-extended` suffix, e.g. `gemini-extended`).
2. Place mounted files under `<kit>/files/<target-path>/`.

The directory name under `files/` is a literal path prefix. For example,
`gemini/files/home/.gemini/skills/foo/SKILL.md` is placed at
`home/.gemini/skills/foo/SKILL.md` (i.e. `/home/agent/.gemini/skills/foo/SKILL.md`)
inside the sandbox.

Skills and agents are Markdown with YAML frontmatter (`name`, `description`)
followed by the prompt/instruction body — match the shape of the existing files.

## `spec.yaml` manifest

| Field                   | Description                                                     |
| ----------------------- | --------------------------------------------------------------- |
| `schemaVersion`         | Manifest schema version (`"1"`)                                 |
| `kind`                  | Always `mixin`                                                  |
| `name`                  | Kit name (by convention `<dir>-extended`)                       |
| `displayName`           | Human-facing name                                               |
| `description`           | Human-facing description                                        |
| `environment.variables` | Env vars injected into the sandbox                              |
| `commands.install`      | Ordered `{ command, description, user }` list run at build time |
| `commands.startup`      | Ordered commands run each time the sandbox starts               |

`user: "1000"` runs an install command as the non-root sandbox user.

## Formatting

```bash
npm run format        # format all files with Prettier
npm run format:check  # check formatting without writing
```
