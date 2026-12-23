# Shared rules and skills: pull before editing them, push right after

The rules and skills under `.claude-shared/` are shared by several repositories, through the catalog repository
`mlidbom/copilot-code-standards-and-instructions`. A rule symlinked into `.claude/`, such as
`.claude/rules/01-universal-shared/`, is also part of the catalog. Each checkout's `.claude-shared/` is a git worktree
of the machine's single clone of the catalog, `~/.claude/.claude-shared`, on its own branch. They're shared, so every
edit is shared at once (the user, 2026-11-11):

1. **Pull before editing:** `sh .claude-shared/git-scripts/pull.sh`. The edit is then based on what the other
   repositories have published.
2. **Edit,** one coherent change per catalog commit. Commit each change in the catalog itself
   (`git -C .claude-shared commit`), with a message that states what changed and why.
3. **Push right after:** `sh .claude-shared/git-scripts/push.sh`. It rebases the catalog commits onto upstream `main`
   and pushes them there. With `--message '<what changed and why>'`, it first commits all uncommitted edits as one
   commit.

Never leave an edit to the catalog unpushed.
