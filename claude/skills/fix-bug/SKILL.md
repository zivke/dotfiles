---
name: fix-bug
description: Fix a bug properly - reproduce it, find and explain the cause, write a failing test, fix it, and look for the same mistake elsewhere. Use when zivke asks to fix a bug, crash or wrong result; not when he only asks why something happens.
argument-hint: "<what goes wrong>"
---

# Fix a bug

## 1. Reproduce

Make the bug happen, and write down the exact steps, what happens and what should happen. If it only happens on a real
device, ask for what's needed (steps, log, version), all at once.

If it can't be reproduced here, a log or the code can still prove the cause. Then go on, and mark the fix as not tested,
with the exact steps to try on the device. Without such proof, stop before changing code, say so, and offer what would
help catch it next time, such as a log line.

## 2. Find the cause

Follow the wrong value or state back to where it first goes wrong. Test the explanation: change one thing and predict
the result. `git log -S<text>` and `git bisect` show when it appeared.

Write the cause down in one or two sentences. "Adding a check here makes it go away" isn't a cause.

## 3. Failing test

Write the smallest test that fails because of the bug, and see it fail for the right reason. If a test isn't possible
(layout, hardware), say so and describe the manual check instead.

## 4. Fix

Fix the cause with the smallest change that does it. If a proper fix is big or changes behavior elsewhere, show the
options first and wait.

The new test passes, and so does the whole check.

## 5. The same mistake elsewhere

Search the project for the same pattern. List the places, but leave them alone: they weren't part of the request.

## 6. Finish

One commit with the fix, the test and a line under `### Fixed` in the changelog if users could notice the bug. The
commit body gives the cause. Then run the normal check before showing any work, and report: cause, fix, how it was
tested, similar places found.
