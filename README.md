# dotfiles

One place for how Claude Code behaves in all my projects. On the laptop it's in `~/Projects/dotfiles`, but any
folder without spaces in its path works. Run `./install.sh`, and again after each `git pull` or after moving the folder.

| Path | What it is |
|---|---|
| `CLAUDE.md` | Instructions for every project |
| `claude/10-rules.json` | What Claude must never do, and what it must ask about; applies everywhere |
| `claude/20-container.json` | No permission prompts; installed only inside dev containers |
| `claude/skills/` | Skills available in every project: `/new-project`, `/fix-bug`, `/self-review`, `/release`, `/expert-board` |
| `claude/statusline.sh` | The status line |
| `bin/protect-branches` | Makes GitHub refuse force pushes to, and deletion of, each repository's default branch |
| `bin/ciq-package` | Builds a signed Garmin store package on the laptop, where the key is |

The rules go to `/etc/claude-code/managed-settings.d/`, so no project setting can loosen them. They match command text:
`bash -c '…'` or a script gets around them. That's what `bin/protect-branches` is for.

## VS Code

In the laptop's user settings (`Preferences: Open User Settings (JSON)`):

```json
"dotfiles.repository": "zivke/dotfiles",
"dotfiles.targetPath": "~/dotfiles",
"dotfiles.installCommand": "install.sh",
"dev.containers.defaultExtensions": [
  "anthropic.claude-code",
  "eamodio.gitlens",
  "github.vscode-pull-request-github"
]
```

Every new or rebuilt dev container then gets these files and extensions: `targetPath` is where its own copy goes, inside
the container. In one that's already running, use
`git -C ~/dotfiles pull && ~/dotfiles/install.sh`.

## Signing keys

They live in `~/.keys/` on the laptop, which Claude can't read with its file tools, and never enter a dev container.

## Related

- [zivke/devcontainers](https://github.com/zivke/devcontainers): shared dev container images
- [zivke/project-template](https://github.com/zivke/project-template): the start of a new project
- [zivke/.github](https://github.com/zivke/.github): the shared CI workflow and the donation links
