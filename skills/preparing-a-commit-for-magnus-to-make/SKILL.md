---
name: preparing-a-commit-for-magnus-to-make
description: >-
  Use only when Magnus asks you to prepare a commit for him to make himself, in Git Extensions; not for committing your
  own work.
---

# Preparing a commit for Magnus to make himself, in Git Extensions

Only when he asks to review a change and commit it himself. Otherwise commit your own work as you go (Magnus,
2026-11-20: "You commit as you go. Do not wait for me to do it."), as the collaboration rules say under "Commit and push
whenever it helps".

- **Leave the changes unstaged:** he stages each file as he approves it.
- **Write the message to `COMMITMESSAGE` in the repository's git folder,** which `git rev-parse --git-dir` gives: not
  `.git` for a submodule nor for a worktree. Git Extensions shows that file in its commit dialog, and writes the
  dialog's text back to it: look at what it holds before overwriting it, as it may be a message he started.
- **Write the message as the rule "Commit messages" says.**
- **Say it's ready,** and only then tell him to open the commit dialog: a message written while it was open was lost.
  Then wait for him to say he has committed.
