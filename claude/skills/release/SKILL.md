---
name: release
description: Prepare a release of the current project - check libraries, run all checks, choose the version, update the changelog, commit, create an annotated tag, and ask before pushing it. Use only when zivke asks for a release.
argument-hint: "[version, e.g. 1.5.0]"
---

# Release

Everything here stays local until the last step. Pushing the tag starts the real release, so always ask first. In a
cloud session, stop and say that the release has to be made on the laptop or in a dev container.

If the project has its own procedure (`RELEASING.md`, a release script, a rule in its CLAUDE.md), follow that one
instead, including who creates the tag. Use the steps below only for what it leaves open.

## 1. Is the project ready?

- The tree is clean, the branch is the one releases are made from, and it isn't behind the remote (`git fetch`).
- Read all commits since the last release tag: `git describe --tags --abbrev=0 --match 'v[0-9]*'`. If that finds no tag,
  this is the first release, and all commits count.
- **The newest version in the changelog has no tag:** that release was prepared but never tagged. Say so, with the
  commits made since, and ask whether to tag it as it is (go to step 5) or to make a new version.
- Every user-visible change must be under `## [Unreleased]`. Add the heading if it's missing, and the changes that are.
- Nothing to release: stop and say so.

## 2. Libraries and tools

List what's outdated, security fixes first: name, current version, newest version, what the update brings, and the
risk. Then **ask which to update now**. Each accepted update is its own commit, with the checks passing. If nothing is
outdated, go on without asking.

## 3. Version

Use the version given with the command. Otherwise follow semver from Unreleased: a breaking change is major, something
new is minor, only fixes is patch. A first release takes the version already
stored in the project, or else 0.1.0. Name the version and the reason in one line.

## 4. The release commit

1. Rename `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD` and put a new, empty `## [Unreleased]` above it. If the
   changelog writes versions without brackets, keep its style. Update the version links at the end, if it has them.
2. Update the version everywhere it's stored. Search for the old one (`git grep -nF <old version>`), and raise build
   numbers such as Android's `versionCode`.
3. Run the whole check and build what gets released.
4. Read the diff: only the version, the changelog and what belongs to them. Commit as `Release X.Y.Z`.

Finish every check before the next step, because a tag can't be corrected afterwards. The release commit itself needs no
fresh reviewer; the changes in it were reviewed when they were made.

## 5. The tag

Annotated, with the changelog section as its message. `--cleanup=whitespace` keeps the `### Added` headings, which git
would otherwise drop as comments:

```bash
v=X.Y.Z
msg="$(mktemp)"
{ echo "<Project> $v"; echo
  awk -v a="## [$v]" -v b="## $v" 'index($0,a)==1||$0==b||index($0,b" ")==1{on=1;next}
    on&&(/^## /||/^\[[^]]+\]: /){exit} on' changelog.md; } > "$msg"
git tag -a "v$v" --cleanup=whitespace -F "$msg" &&
  git cat-file -t "v$v" &&                     # must print: tag
  git tag -l --format='%(contents)' "v$v"      # must show this version's section, and only that
```

If the tag already exists, stop. Never move or replace a tag. If a mistake turns up after tagging, say so: deleting the
local tag is blocked for Claude, so zivke does it (`git tag -d vX.Y.Z`).

## 6. Hand over

Push nothing yet. End with:

- the version, and the changelog section
- what was checked, and what still needs a real device
- the commands to publish: `git push`, then `git push origin vX.Y.Z`, and the question whether to run them now. Run
  them only after a clear yes. Where the project blocks pushing, zivke runs them.
- what comes after that on the laptop, such as signing, uploading to a store and the GitHub release text (see
  `docs/claude-setup.md` in zivke/dotfiles)
