#!/bin/sh
# Session-start step: clears away what deleted checkouts left in the machine clone (catalog-checkouts.sh).
#
# A consuming checkout that is deleted, as agents' worktrees under .claude/worktrees are all the time, leaves its
# catalog worktree registered in the machine clone, and its branch there. The registration is pruned. The branch is
# deleted when upstream main has every commit on it, unless Magnus kept the local branch in Cloyt.
# Otherwise its commits are the one thing of value a deleted
# checkout can leave, so the branch is kept, and reported at every session start until someone publishes or deletes
# it.
#
# Everything is said on stdout with exit 0: the only way a SessionStart hook reaches the agent. Run by
# sessionstart-hook.sh.
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$dir/catalog-checkouts.sh"
is_a_checkout_of_its_own "$machine_clone" || exit 0

# Prints the ref of each checkout's branch that no worktree has checked out, among empty lines for the others. Git tells
# that of them all in one call: a process started for each of the machine's checkouts, only to pass over nearly all of
# them, held up the start of every session by 5 seconds as a rule and up to 30 (62 starts of agents, 2026-12-23).
branches_of_deleted_checkouts() {
   git -C "$machine_clone" for-each-ref --format='%(if)%(worktreepath)%(then)%(else)%(refname)%(end)' refs/heads/checkout/
}

# The hooks of sessions started at once prune and delete at the same moment, and all but one may fail on a lock or
# find the work done: whichever does it, it is done, and what is left is done at the next session start.
git -C "$machine_clone" worktree prune >/dev/null 2>&1
branches_of_deleted_checkouts | while IFS= read -r ref; do
   [ -n "$ref" ] || continue
   branch=${ref#refs/heads/}
   if ! unpublished=$(git -C "$machine_clone" rev-list --count "$ref" --not origin/main 2>&1); then
      # Another cleanup can delete the branch after for-each-ref lists it. show-ref --exists returns 2 for a missing ref.
      git -C "$machine_clone" show-ref --exists "$ref" 2>/dev/null
      [ "$?" -eq 2 ] || printf '%s\n' "$unpublished" >&2
      continue
   fi
   if [ "$unpublished" -eq 0 ]; then
      [ "$(git -C "$machine_clone" config --local --bool --get "branch.$branch.keptByGitCheckouts")" = true ] && continue
      git -C "$machine_clone" branch --quiet --delete --force "$branch" >/dev/null 2>&1
   else
      echo "The machine's clone of the shared Claude config, $machine_clone, has the branch $branch, left by a checkout that no longer exists, with $unpublished commit(s) that are not published upstream. Publish them, or delete the branch if they aren't wanted. They are: git -C $machine_clone log origin/main..$branch"
   fi
done
