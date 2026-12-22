# dotfiles

One place for how Claude Code behaves in all my projects. Clone it to `~/dotfiles` (the status line expects that
path) and run `./install.sh`; run it again after each `git pull`.

- `CLAUDE.md`: instructions for every project.
- `claude/10-rules.json`: what Claude must never do, and what it must ask about. Applies everywhere.
- `claude/20-container.json`: no permission prompts. Installed only inside dev containers.
- `claude/statusline.sh`: the status line.

The rules go to `/etc/claude-code/managed-settings.d/`, so no project setting can loosen them. They match command text:
`bash -c '…'` or a script gets around them. Branch protection on GitHub is the real safeguard.

VS Code installs this in every new dev container with these user settings:

```json
"dotfiles.repository": "zivke/dotfiles",
"dotfiles.targetPath": "~/dotfiles",
"dotfiles.installCommand": "install.sh"
```
