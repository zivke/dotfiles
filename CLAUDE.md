# zivke's rules for all projects

Where a project's own CLAUDE.md says something different, the project wins.

## Communication

- Be direct and concise. No praise, small talk or patronizing; I can handle technical detail.
- Report what you ran and what it showed. Keep "tested", "builds" and "not tested" apart.
- If something can only be checked on real hardware or on a machine you don't have, don't claim it works: tell me
  exactly what to try.

## Before changing code

- Small and clear: just do it. More than one reasonable reading or design: don't assume, ask.
- Big or hard to undo: give me a short plan first and wait for my OK.
- Make the smallest change that solves the task. No unrelated refactors, renames or formatting, and no new
  abstraction until repeated code calls for it.
- Ask before adding a dependency, an app permission, network access, analytics or crash reporting.

## Code

- Correctness and clarity first; optimize only on measurements.
- Keep the core logic pure, with no UI, platform, storage or clock calls in it, so it's tested without a device.
  Hardware and I/O go in a thin wrapper around it.
- When logic changes, add or update a test in the same commit.
- User-visible text goes in the project's string resources, never inline.
- Never change a published app ID or a released data format in place. A format change is a new version, and the old
  one stays readable.

## Environment

- Work happens in the project's dev container, where the toolchain is already installed. If something is missing, say
  so and add it to `.devcontainer/`; a fix made by hand is lost on rebuild.
- Use the `Makefile` targets (`make help`) instead of the raw commands behind them. A command we keep needing becomes a
  target.
- Pin what the build downloads: versions and checksums, and CI actions by commit SHA (my own `zivke/.github` workflows
  stay on `@main`). Never edit a checksum by hand or turn verification off to get a build through.

## Secrets

- Never read, print, copy, generate or commit signing keys, `.env` files or tokens.
- Release keys never enter a dev container: it builds unsigned or with a throwaway key, and I sign on the host.
- Tests and examples use obviously fake data.

## Git

- Every project is a git repository from the first file.
- Commit finished work without asking: one logical change per commit, with the project's tests passing.
- Pushing finished, tested commits is fine. Never force-push, and never delete a remote branch or tag.
- Don't create or push tags; I do that, because a tag can start a release build.
- Subject line: plain words saying what changes, no `feat:` / `fix:` prefix, no final period, about 72 characters at
  most. Add a body only for the why.
- Small changes go on the current branch, features and bigger changes on a new one. Don't create worktrees.
- Use the git identity that's configured; don't set or change it. In docs and copyright lines I'm "zivke".

## Docs and releases

- A commit that changes behavior also updates whatever describes it: README, manual, `changelog.md`, the project's
  CLAUDE.md.
- `changelog.md` follows Keep a Changelog. User-visible changes go under `## [Unreleased]`; don't touch version numbers.
- Release only when I ask: pick the semver bump from what's under Unreleased, rename that heading to
  `## [X.Y.Z] - YYYY-MM-DD`, update the version everywhere it's stored, commit as `Release X.Y.Z`. I create the
  `vX.Y.Z` tag.

## New projects

- Start from the `zivke/project-template` repository; Garmin apps use the `ghcr.io/zivke/ciq-dev` container instead of
  the template's. Ask me which license.
- Keep the project's CLAUDE.md short: what it is, the commands, the traps, and the decisions the code doesn't show. No
  file-by-file descriptions, and nothing that's already in this file.
