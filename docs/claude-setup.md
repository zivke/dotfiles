# Claude Code setup: how it works and how it got here

Written on 24 December 2026, after setting this up with Claude on 22–24 December. It covers zivke's public projects.

**The idea:** how Claude behaves, what it may do, and what the dev containers contain is defined once, instead of being
copied into every repository.

## Where everything lives

| What | Where |
|---|---|
| Instructions, permissions, skills, status line, helper scripts | [zivke/dotfiles](https://github.com/zivke/dotfiles), on the laptop in `~/Projects/dotfiles` |
| Dev container of the Garmin projects | [zivke/devcontainers](https://github.com/zivke/devcontainers), published as `ghcr.io/zivke/ciq-dev:1` |
| Starting point for new projects | [zivke/project-template](https://github.com/zivke/project-template) |
| Shared CI workflow (and the donation links) | [zivke/.github](https://github.com/zivke/.github), file `.github/workflows/make.yml` |
| Signing keys | `~/.keys`, only on the laptop, plus a backup elsewhere (see [Signing keys](#signing-keys)) |
| What is specific to one project | that project's own `CLAUDE.md` |

### Inside dotfiles

| File | What it does |
|---|---|
| `CLAUDE.md` | Rules for every project: communication, code, git, releases |
| `claude/10-rules.json` | What Claude must never do, and what it must ask about |
| `claude/20-container.json` | Turns off permission prompts; installed only in dev containers |
| `claude/skills/` | Skills for every project (see [Skills](#skills)) |
| `claude/statusline.sh` | The status line |
| `bin/protect-branches` | Makes GitHub refuse force pushes to, and deletion of, default branches |
| `bin/ciq-package` | Builds a signed Garmin store package on the laptop |
| `install.sh` | Puts all of this in place |

### Skills

| Skill | What it does |
|---|---|
| `/new-project` | Asks the questions first, then sets up a project from the template |
| `/fix-bug` | Reproduce, find the cause, failing test, fix, look for the same mistake elsewhere |
| `/self-review` | Checks finished work before zivke sees it, with a fresh reviewer for big changes |
| `/release` | Checks libraries, picks the version, updates the changelog, commits, creates an annotated tag; asks before pushing |
| `/expert-board` | Big review of a whole project by several experts |

### Signing keys

| App | Key | Alias |
|---|---|---|
| `seedtag` | `~/.keys/seedtag/seedtag-signing.jks` | `seedtag-signing` |
| `luxtheme`, from 1.4.1 | `~/.keys/luxtheme/luxtheme-signing.jks` | `luxtheme-signing` |
| All Garmin apps | `~/.keys/garmin/developer_key.der` | none |

`luxtheme` up to 1.4.0 was signed with the key that is now only `seedtag`'s. It got its own on 25 December 2026, so
anyone updating from 1.4.0 or older has to uninstall it once.

To check that a file is `seedtag`'s key, compare its fingerprint with `tools/release-cert.sha256` in that repository:

```bash
keytool -list -v -keystore ~/.keys/seedtag/seedtag-signing.jks | sed -n 's/.*SHA256: //p' | tr -d ':' | tr A-F a-f
```

## How it reaches Claude

- **Laptop:** `~/Projects/dotfiles/install.sh` imports `CLAUDE.md` into `~/.claude/CLAUDE.md`, links the skills, and
  copies the rules to `/etc/claude-code/managed-settings.d/`. No project setting can loosen the rules there.
- **Dev containers:** VS Code clones dotfiles from GitHub into each new or rebuilt container (to `~/dotfiles` inside it)
  and runs `install.sh`. That's done by these settings in the laptop's VS Code user settings:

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

- **Claude Code cloud sessions:** they don't see the laptop's files. Put this in the environment's setup script:

  ```bash
  git clone https://github.com/zivke/dotfiles ~/dotfiles && bash ~/dotfiles/install.sh --instructions-only
  ```

## What Claude may do

| | Commands |
|---|---|
| **Runs without asking** (in containers) | everything not listed below, including commits and normal pushes |
| **Must ask first** | pushing tags, `git reset --hard`, `git clean`, `git restore`, `git checkout -- file`, `git stash drop`, `git rebase`, deleting Docker volumes |
| **Blocked** | force pushes in any spelling, deleting branches or tags (local or remote), rewriting history, `gh repo delete`, `gh release delete`, `sudo rm`, reading `.env`, keystores, `~/.keys` and `~/.ssh` |

On the laptop the same "ask" and "blocked" lists apply, but the usual permission prompts stay on.

## How do I...

### Change a rule for all projects

Edit it in `~/Projects/dotfiles`, commit, then:

```bash
~/Projects/dotfiles/install.sh && git -C ~/Projects/dotfiles push
```

A rebuilt container picks it up by itself. In one that's already running:

```bash
git -C ~/dotfiles pull && ~/dotfiles/install.sh
```

### Release a Garmin app

1. Run `/release` in Claude. It makes the release commit and a local annotated tag, then asks whether to push them.
2. Answer yes, or push by hand: `git push`, then for example `git push origin v1.4.2`.
3. On the laptop, not in a container:

   ```bash
   ~/Projects/dotfiles/bin/ciq-package zivke/SimpTemp v1.4.2 ~/.keys/garmin/developer_key.der
   ```

4. Upload the resulting `SimpTemp-v1.4.2.iq` to the store.

It needs all of the app's devices downloaded (`make all-devices` in the container). `make package` in a container only
checks that the store build compiles: it's signed with a throwaway key, and the store rejects it.

### Release luxtheme

1. Run `/release` in Claude, then push the commit and the tag, as above.
2. Download `luxtheme-unsigned.apk` from the tag's `check` run on GitHub (under Artifacts).
3. Sign it on the laptop:

   ```bash
   apksigner sign --ks ~/.keys/luxtheme/luxtheme-signing.jks --out luxtheme.apk luxtheme-unsigned.apk
   apksigner verify --print-certs luxtheme.apk
   ```

For testing, use `make run-debug` in the container. It installs `app.luxtheme.debug`, a separate app next to the real
one. Enable the switch in only one of them.

### Start a new project

Run `/new-project` in Claude and answer the questions. By hand:

1. On GitHub, open `project-template` and choose *Use this template*.
2. Replace `PROJECT` everywhere (`git grep -l PROJECT` finds it) and add a `LICENSE`.
3. Add the toolchain to `.devcontainer/Dockerfile`, and a formatter, a linter and a first test to `make check`. For a
   Garmin app, delete that file and make `devcontainer.json`:

   ```json
   { "name": "myapp", "image": "ghcr.io/zivke/ciq-dev:1" }
   ```

   Also remove `.github/workflows/check.yml`: the shared CI needs a Dockerfile, and Garmin's device files need a login.
4. Run `~/Projects/dotfiles/bin/protect-branches`.

### Change the Garmin container

Edit `images/ciq/.devcontainer/` in `devcontainers` and push to `main`. GitHub builds and publishes the image, and also
rebuilds it once a month. To use the new one, run `docker pull ghcr.io/zivke/ciq-dev:1` and rebuild the container.

### Rewrite `main` when it's really necessary

GitHub refuses it because of `protect-branches`. In the repository, go to Settings › Rules › Rulesets ›
"protect default branch", set it to disabled, force-push, and enable it again.

### Set up a new laptop

1. Clone dotfiles into `~/Projects/dotfiles` and run its `install.sh`.
2. Paste the VS Code settings above.
3. Restore `~/.keys` from the backup.
4. Open a Garmin project in its container and do the one-time SDK setup from the `devcontainers` README.

## What changed in each repository

| Repository | Change |
|---|---|
| `SimpTemp`, `SimpDepth`, `SimpScore`, `SimpNap` | Four copies of the same container became one shared image. The container has a throwaway key instead of the store key. Their own Claude settings are gone. |
| `luxtheme` | `make build` makes an unsigned APK, and signing moved to the laptop. Added `make debug` and `make run-debug`, and CI. Dropped the rule to raise the version on every visible change. |
| `seedtag` | Its Claude settings now contain only a ban on all pushes, kept on purpose. This is on `develop`, not yet on `main`. |
| `seedcoy` | The `expert-board` skill moved to dotfiles. |
| `docker-volume-maker` | Removed its general rules (now in dotfiles) and an outdated description from `CLAUDE.md`; removed its Claude settings. |
| `.github` | Added the shared CI workflow. The donation files are unchanged. |

`seedtag` and `seedcoy` keep their own CI, so their releases don't depend on another repository.

## Why it's done this way

- **One file instead of copies.** Eight repositories had their own `CLAUDE.md`, and the general rules in them had
  already drifted apart.
- **No prompts, but only in containers.** The container limits the damage. The old `Bash(*)` rule wasn't enough, because
  Claude's auto mode ignores it.
- **Only destructive pushes are blocked.** A normal push only adds commits. It is public at once, though, so a pushed
  secret counts as leaked.
- **"Ask" rather than "block" for local commands such as `git reset --hard`.** They are sometimes exactly what's wanted,
  but uncommitted work they delete can't be recovered. The price: an unattended session stops and waits.
- **Claude creates release tags, but always asks before pushing one.** A pushed tag can start a release build. All tags
  are annotated, because those store who made them, when and why. `seedtag` and `seedcoy` have their own signed-tag
  script.
- **The rules in `CLAUDE.md` come from an interview on 26 December 2026.** The biggest annoyances were Claude doing more
  than asked and guessing instead of asking, so those rules come first. Procedures went into skills, which are loaded
  only when needed.
- **Each Android app has its own signing key,** so a lost or leaked key affects one app. An app that's already published
  should keep its key, because Android won't install an update signed with another one.
- **Signing keys stay out of containers.** Claude works there without prompts and with internet access, so a script
  could read a key in spite of the rules.

## Limits to remember

- The rules match the text of a command. `bash -c '…'` or a script gets around them. For the default branch,
  `protect-branches` covers that gap.
- The "ask" rules for tags recognize `--tags`, `--follow-tags`, `tags/...`, names that start with `v`, and
  `gh release create`, which makes a tag on GitHub. For a tag with another name, only `CLAUDE.md` says to ask.
- `protect-branches` skips private, forked and archived repositories and the `sabljaton` organization, and protects only
  the default branch. In `seedtag`, `develop` isn't protected.
- A "blocked" rule in any project wins over dotfiles. That's why `seedtag` still can't push.
- Every rebuilt container gets this setup, private projects included.

## Status on 24 December 2026

Done and checked on GitHub: the three new repositories exist, and the changes to the nine existing ones are pushed.

Tested by Claude, but not on the real laptop, phone or watch: the rules against the real Claude Code program, the
installer, the luxtheme build, and the shared container on a stand-in base image.

Still to confirm (tick off when done):

- [x] The `ciq` run in `devcontainers` and the `check` run in `luxtheme` are green
- [x] `docker logout ghcr.io && docker pull ghcr.io/zivke/ciq-dev:1` works, so the image is public
- [x] The three key files listed under [Signing keys](#signing-keys) exist, and there's a backup off the laptop
- [x] `seedtag`'s key has the right fingerprint (the command is under [Signing keys](#signing-keys))
- [x] `install.sh` has run on the laptop, and the VS Code settings are in place
- [x] A rebuilt Garmin container lists `10-rules.json`, `20-container.json` and `30-ciq.json` in
      `/etc/claude-code/managed-settings.d`
- [x] `protect-branches` has run
- [x] `ciq-package` works with an existing tag, such as `SimpTemp` `v1.4.1`
- [ ] `make run-debug` works in `luxtheme` with a phone connected
- [x] After a real release with the copied keys: delete `~/Projects/luxtheme/.env`, then
      `docker volume rm ciq-keys android-keys`

## Undoing it

- **One repository:** find its commits from 22–24 December with `git log` and `git revert` them. That doesn't bring
  back the old signing setup: its Docker volumes are deleted. The keys are in `~/.keys` (see
  [Signing keys](#signing-keys)).
- **The rules on the laptop:** `sudo rm -r /etc/claude-code/managed-settings.d`, and remove the `dotfiles` line from
  `~/.claude/CLAUDE.md`.
- **The rules in containers:** remove the `dotfiles.*` settings from VS Code and rebuild. The `CLAUDE.md` import and
  skill links stay in the container's Claude volume until you delete them from `~/.claude`.
