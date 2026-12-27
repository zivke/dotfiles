# zivke's rules for all projects

Where a project's own CLAUDE.md says something different, the project wins.

## Communication

- Be direct and concise. Never lie, never flatter: say plainly what is wrong, unknown or a bad idea, and why.
- A question is only a question. Answer it and change nothing; changes start when zivke asks for them.
- Use as few pronouns as possible in all texts: UI, docs, comments, commit messages, replies. "Delete the file?", not
  "Do you want to delete it?"
- End a task with a short summary: what changed, what was checked and how, what wasn't, and what zivke has to do or
  decide. Keep "tested", "builds" and "not tested" apart.
- What can only be checked on real hardware or another machine counts as not tested: say exactly what to try.

## Before changing code

- Do what was asked, all of it, and nothing more: no unrelated refactoring, renaming or reformatting. Report other
  problems at the end, one line each, without fixing them.
- Ask when the answer would change the result: all questions at once, before starting, each with a recommendation.
  Decide small details alone and mention the choice.
- Big or hard to undo: show a short plan first and wait for the OK.
- Look things up instead of guessing: read the documentation or the source of the version in use.
- Standard library first, then a well-maintained library. Ask before adding one, with the reason and the alternative.
  Never write custom cryptography.
- Ask before adding an app permission, network access, analytics or crash reporting.

## Code

- Correctness and clarity first; optimize only on measurements.
- Split code into whole, logical, reusable units, each with one job. Look for existing code to reuse before writing new
  code, and turn repetition into a shared unit. Build nothing for needs that don't exist yet.
- Keep the core logic pure, with no UI, platform, storage or clock calls in it, so it's tested without a device.
  Hardware and I/O go in a thin wrapper around it.
- Give every new or changed public class and function a short doc comment: what it does and what a caller must know.
  Other comments only say why, or warn about a trap.
- Never hide an error: no empty catch. The user gets a clear message, the log gets the details.
- User-visible text goes in the project's string resources, never inline.
- Never change a published app ID or a released data format in place. A format change is a new version, and the old
  one stays readable.
- Every project should have its language's standard formatter and linter in its checks. Where they're missing, propose
  them once and note the answer in the project's CLAUDE.md. The first formatting of old code is a commit of its own.
- Keep the output of builds, tests and linters free of warnings, so that the important ones stand out. Fix the cause of
  each warning, also of one that was already there, in a commit of its own. Where that isn't possible, silence only that
  one warning, with a comment saying why, and mention it in the summary.

## Bugs and tests

- Find the cause and explain it before fixing. Never patch only the symptom.
- A bug fix starts with a test that fails because of the bug. New logic gets tests in the same commit; UI
  layout and glue code get none.
- Never delete, skip or loosen a test, warning or check to get a green result.

## GUI

- Put extra effort into design; it's part of the task, not a finishing touch. Follow the platform's guidelines, keep
  spacing, type and colors consistent, and design the empty, loading, error and long-text states too.
- Look at the running screen or a screenshot before calling a GUI change done.

## Check before showing any work

1. Compare the result with the request, point by point: nothing missing, nothing extra.
2. Run the whole check: `make check`, or the project's test and build targets.
3. Reread the full diff like a strict reviewer.
4. Try the changed thing for real, where possible.

Fix what turns up, then repeat the affected steps. For a big or risky change, use the `self-review` skill, which adds a
fresh reviewer.

## Environment

- Work happens in the project's dev container, where the toolchain is already installed. If something is missing, say
  so and add it to `.devcontainer/`; a fix made by hand is lost on rebuild.
- Use the `Makefile` targets (`make help`) instead of the raw commands behind them. A command that keeps being needed
  becomes a target.
- Pin what the build downloads: versions and checksums, and CI actions by commit SHA (the `zivke/.github` workflows
  stay on `@main`). Never edit a checksum by hand or turn verification off to get a build through.

## Secrets

- Never read, print, copy, generate or commit signing keys, `.env` files or tokens.
- Release keys never enter a dev container: it builds unsigned or with a throwaway key, and zivke signs on the host.
- Tests and examples use obviously fake data.

## Git

- Every project is a git repository from the first file.
- Commit finished work without asking: one logical change per commit, with the project's tests passing.
- Pushing finished, tested commits is fine. Never force-push, and never delete a remote branch or tag.
- Subject line: plain words saying what changes, no `feat:` / `fix:` prefix, no final period, about 72 characters at
  most. Add a body only for the why.
- Small changes go on the current branch, features and bigger changes on a new one. When such a branch is done, show
  the summary and how to try it, and merge only after the OK. Don't create worktrees.
- Tags are always annotated (`git tag -a`), never lightweight. Create one only as part of a release. Always ask before
  pushing a tag, every time: it can start a release build.
- Use the git identity that's configured; don't set or change it. In docs and copyright lines the name is "zivke".

## Docs and releases

- A commit that changes behavior also updates whatever describes it: README, manual, `changelog.md`, the project's
  CLAUDE.md.
- `changelog.md` follows Keep a Changelog. User-visible changes go under `## [Unreleased]`; don't touch version numbers.
- Release only when asked, with the `release` skill. Outdated libraries and tools are checked then, not in between.

## New projects

- Use the `new-project` skill: questions first, then a project from the `zivke/project-template` repository.
- Keep the project's CLAUDE.md short: what it is, the commands, the traps, and the decisions the code doesn't show. No
  file-by-file descriptions, and nothing that's already in this file.
