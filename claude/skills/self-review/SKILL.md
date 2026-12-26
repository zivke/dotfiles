---
name: self-review
description: Check finished work before showing it to zivke - compare it with the request, run all checks, reread the diff, try it for real, and for big or risky changes have a fresh agent review it. Use before presenting a new feature, a change of more than about 200 lines, or any change to security, data formats, money, signing or release scripts.
argument-hint: "[what to review; default: the current work]"
---

# Self-review

The goal is to find mistakes before zivke does. `/expert-board` is the much bigger review of a whole project; don't
start one from here.

## 1. Against the request

Reread the original request and later corrections. List every single thing asked for, and mark each one done or not
done. Then look the other way: remove whatever nobody asked for.

## 2. The whole check

Run `make check`, or all test, lint and build targets, on the final code, not on an earlier state of it.

## 3. The full diff

Read every changed line since the work began (`git diff <start>`, plus new files) as if someone else wrote it:

- wrong or missing cases: empty, zero, very long, offline, interrupted, run twice
- errors that are hidden or unclear
- repetition, or code that already exists elsewhere in the project
- leftovers: debug output, dead code, TODOs, commented-out lines
- tests that would also pass without the change
- text: missing string resources, needless pronouns, outdated docs, changelog

## 4. For real

Run the app, simulator or command and use the changed part, including one thing that should fail. For a GUI, look at a
screenshot. Where that's impossible, write down exactly what zivke has to try.

## 5. A fresh reviewer, for big or risky changes

Big or risky: a new feature, more than about 200 changed lines, or anything about security, data formats, money,
signing or release scripts. Skip this step for the rest.

Start **one** separate agent. Give it the request in zivke's words, the command that shows the diff, and the project's
CLAUDE.md, but not the reasoning behind the solution, so it judges with fresh eyes. Its task: change nothing, and report
only real problems (wrong behavior, missing or extra parts, security, data loss), each with file, line and an example
of how it fails.

Check every finding against the code before acting on it, because reviewers are wrong too. Fix the real ones and note
why the others were dropped.

## 6. Repeat, then report

After a fix, repeat the steps it affects. If the second round still finds serious problems, stop and tell zivke: the
approach may be wrong.

Put the result in the normal final summary, in a few lines: what was checked, what was found and fixed, what stays
untested.
