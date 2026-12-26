---
name: new-project
description: Start a new software project from zivke/project-template - ask the questions first, then set up the repository, dev container, formatter, linter, tests, CI and license. Use when zivke asks to start or create a new project or app.
argument-hint: "[name or idea]"
---

# New project

## 1. Questions

Ask everything at once, each with a recommendation, and skip what's already known:

- **Purpose:** what it does, for whom, and what it deliberately doesn't do
- **Name:** of the repository and of the app. Point out if the name is already used by a similar app.
- **Platform and language**, with the oldest system version to support
- **License**, and whether the repository is public or private

Then show a short plan and wait for the OK. Nothing is created on GitHub before that.

## 2. Create it

Do this on the laptop, in `~/Projects`, not in another project's container:

```bash
gh repo create zivke/<name> --template zivke/project-template --public --clone
```

Use `--private` where that was the answer. In a container, or if `gh` isn't signed in, give zivke this command to run on
the laptop instead.

Then, still on the laptop:

1. Replace `PROJECT` everywhere (`git grep -l PROJECT`). Add `LICENSE` with "zivke" as the copyright holder.
2. Put the toolchain in `.devcontainer/Dockerfile`, with pinned versions and checksums, including the language's
   standard formatter, linter and test tool. If the language has no established one, say so.
3. Write the plan and the open steps into the project's CLAUDE.md, so the next session knows them. Commit.
4. Ask zivke to open the folder in VS Code, choose *Reopen in Container*, and continue in Claude there.

## 3. Fill it in, inside the container

1. Make the formatter, linter and tests part of `make check`.
2. Write one real test for one small piece of core logic, so the whole chain is proven to work.
3. Write README and CLAUDE.md, both short, without the open steps from before. Keep the donation link that the template's
   README already has.

**Garmin apps:** delete `.devcontainer/Dockerfile` and `.github/workflows/check.yml` (CI can't get Garmin's device
files), and make `.devcontainer/devcontainer.json` only this:

```json
{ "name": "<name>", "image": "ghcr.io/zivke/ciq-dev:1" }
```

**Android apps:** releases are signed outside the container, so `make build` makes an unsigned APK. Each app gets its
own key. zivke creates it on the laptop, never Claude.

## 4. Finish

`make check` passes, nothing says `PROJECT` any more, and everything is committed. Then list what's left for zivke:

- run `~/Projects/dotfiles/bin/protect-branches` on the laptop (public repositories)
- create and back up the signing key, if the app needs one
- what to decide next
