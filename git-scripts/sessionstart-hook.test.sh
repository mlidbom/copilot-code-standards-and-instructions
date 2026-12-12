#!/bin/sh
# Tests the catalog's session-start hook as it stands in this working tree, committed or not: runs it in scratch
# consuming checkouts, through the situations it must handle, and says for each whether the hook did what it should.
# Run it after changing the hook, pull.sh, push.sh or catalog-checkouts.sh:
#
#    sh git-scripts/sessionstart-hook.test.sh [--showing-what-the-hook-said]
#
# With --showing-what-the-hook-said, each case is followed by what the hook told the agent in it: for reading the
# hook's wording as an agent meets it.
#
# Everything is made in a temporary folder: a bare upstream catalog, a clone that publishes changes to it, a home
# folder, whose ~/.claude/.claude-shared is the machine clone the hook makes, and consuming checkouts. The folder is
# removed when every case passed, and kept for a look when one failed. HOME points into it, and the catalog's GitHub
# address is redirected to the scratch upstream, so nothing outside it is touched, and nothing is fetched from the
# real upstream. Exits non-zero when a case failed.
set -u

this_catalog=$(git -C "$(dirname -- "$0")" rev-parse --show-toplevel)
scratch=$(mktemp -d)
upstream="$scratch/upstream.git"
publisher="$scratch/publisher"
the_github_address='https://github.com/mlidbom/copilot-code-standards-and-instructions.git'

export GIT_AUTHOR_NAME='The session-start hook test' GIT_AUTHOR_EMAIL='test@example.invalid'
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
# The scratch files are written here with LF, and a Windows git would warn of each that it will check out with CRLF.
# Symlinks are made as this machine's own git config says. Submodules of a local folder are allowed, for the cases of
# a checkout that still mounts the catalog as one.
symlinks_here=$(git config --get core.symlinks || echo false)
export GIT_CONFIG_COUNT=4
export GIT_CONFIG_KEY_0=core.safecrlf GIT_CONFIG_VALUE_0=false
export GIT_CONFIG_KEY_1="url.$upstream.insteadOf" GIT_CONFIG_VALUE_1="$the_github_address"
export GIT_CONFIG_KEY_2=core.symlinks GIT_CONFIG_VALUE_2="$symlinks_here"
export GIT_CONFIG_KEY_3=protocol.file.allow GIT_CONFIG_VALUE_3=always
export HOME="$scratch/home"
mkdir -p "$HOME"
. "$this_catalog/git-scripts/catalog-checkouts.sh"

showing_what_the_hook_said=false
[ "${1:-}" = --showing-what-the-hook-said ] && showing_what_the_hook_said=true

rule_the_test_changes='rules/universal/900-a-rule-the-test-changes.md'
rule_the_test_removes='rules/universal/901-a-rule-the-test-removes.md'
rule_the_test_adds='rules/universal/902-a-rule-the-test-adds.md'
name_of_the_hook='attach-shared-claude-config.sessionstart-hook.sh'

# ---- The scratch repositories ----

set_up_the_upstream_and_the_publisher() {
   git clone --quiet --bare "$this_catalog" "$upstream"
   # This catalog may be checked out on a branch other than main: the scratch upstream's main is the commit checked out
   # here either way.
   git -C "$upstream" update-ref refs/heads/main "$(git -C "$this_catalog" rev-parse HEAD)"
   git -C "$upstream" symbolic-ref HEAD refs/heads/main
   git clone --quiet "$upstream" "$publisher"

   # The scripts under test are this working tree's, so they are published to the scratch upstream as they stand,
   # with two rules that are the test's own to change and to remove.
   rm -rf "$publisher/git-scripts"
   cp -R "$this_catalog/git-scripts" "$publisher/git-scripts"
   echo 'A rule of the test.' > "$publisher/$rule_the_test_changes"
   echo 'A rule of the test.' > "$publisher/$rule_the_test_removes"
   publish 'The git scripts under test, and two rules of the test'
}

# Makes a consuming repository at $1 that ignores .claude-shared and keeps the current copy of the hook, unless $2 is
# 'not-ignoring-the-catalog'. Like every consuming repository, it keeps its shell scripts LF in every checkout.
make_a_consumer() {
   git init --quiet "$1"
   echo '*.sh text eol=lf' > "$1/.gitattributes"
   mkdir "$1/.claude"
   cp "$publisher/git-scripts/copy-into-consuming-repository/$name_of_the_hook" "$1/.claude/$name_of_the_hook"
   [ "${2:-}" = not-ignoring-the-catalog ] || echo '/.claude-shared' > "$1/.gitignore"
   git -C "$1" add --all
   git -C "$1" commit --quiet -m 'Consumes the shared Claude config'
}

# Makes a consuming repository at $1 that mounts the catalog as a git submodule, as each repository did before.
make_a_consumer_that_mounts_the_catalog_as_a_submodule() {
   git init --quiet "$1"
   git -C "$1" submodule --quiet add -b main "$upstream" .claude-shared 2>/dev/null
   echo '*.sh text eol=lf' > "$1/.gitattributes"
   mkdir "$1/.claude"
   cp "$publisher/git-scripts/copy-into-consuming-repository/$name_of_the_hook" "$1/.claude/$name_of_the_hook"
   git -C "$1" add --all
   git -C "$1" commit --quiet -m 'Mounts the shared Claude config as a submodule'
}

# Commits everything changed in the publisher's working tree, with the message $1, and publishes it to the upstream.
publish() {
   git -C "$publisher" add --all
   git -C "$publisher" commit --quiet -m "$1"
   git -C "$publisher" push --quiet origin main
}

publish_a_change_to_an_always_on_rule() {
   echo "A line added by: $1." >> "$publisher/$rule_the_test_changes"
   publish "A rule of the test changes: $1"
}

# Commits to the consuming checkout $1 a symlink at its path $2 with the target $3, and has git make it in the working
# tree, as a clone would.
commit_a_symlink() {
   git -C "$1" update-index --add --cacheinfo "120000,$(printf '%s' "$3" | git -C "$1" hash-object -w --stdin),$2"
   git -C "$1" commit --quiet -m "Links $3"
   git -C "$1" checkout --quiet -- "$2"
}

upstream_commit() { git -C "$upstream" rev-parse main; }
commit_checked_out_in() { git -C "$1" rev-parse HEAD; }
path_of() { git -C "$1" rev-parse --show-toplevel; }

# ---- Running the hook, and saying what it should have done ----

# Starts a session in the consuming checkout $1 as far as the hook goes: runs its own SessionStart hook. What the hook
# said is then in $said, and its exit code in $hook_exit_code.
start_a_session_in() {
   said=$(sh "$1/.claude/$name_of_the_hook" 2>&1)
   hook_exit_code=$?
}

failed_cases=0
start_case() { case_name=$1; what_went_wrong=''; }
went_wrong() { what_went_wrong="$what_went_wrong      $1
"; }
end_case() {
   [ "$hook_exit_code" -eq 0 ] || went_wrong "the hook exited with $hook_exit_code: a SessionStart hook reaches the agent only on exit 0"
   if [ -z "$what_went_wrong" ]; then
      echo "  passed  $case_name"
      if "$showing_what_the_hook_said"; then show_what_the_hook_said; fi
      return
   fi
   failed_cases=$((failed_cases + 1))
   echo "  FAILED  $case_name"
   printf '%s' "$what_went_wrong"
   show_what_the_hook_said
}
show_what_the_hook_said() {
   if [ -z "$said" ]; then
      echo '      the hook said nothing'
      return
   fi
   echo '      what the hook said:'
   echo "$said" | while IFS= read -r line; do echo "      | $line"; done
}

must_say() { case "$said" in *"$1"*) ;; *) went_wrong "the hook did not say: $1" ;; esac; }
must_not_say() { case "$said" in *"$1"*) went_wrong "the hook said: $1" ;; esac; }
must_say_nothing() { [ -z "$said" ] || went_wrong 'the hook said something'; }
must_list_every_always_on_rule() {
   must_say 'Read each of these always-on shared rules now:'
   must_say "/.claude-shared/$rule_the_test_changes"
   must_say '/.claude-shared/rules/universal/005-pull-the-shared-catalog-before-editing-it-push-after.md'
}
the_catalog_of_must_be_at() { [ "$(commit_checked_out_in "$1/.claude-shared")" = "$2" ] || went_wrong "the catalog of $1 is at $(commit_checked_out_in "$1/.claude-shared"), not at $2"; }
must_be_a_worktree_of_the_machine_clone_on_its_branch() {
   is_a_checkout_of_the_machine_clone "$1/.claude-shared" || { went_wrong "the .claude-shared of $1 is no worktree of the machine clone"; return; }
   expected=$(catalog_branch_for "$(path_of "$1")")
   actual=$(git -C "$1/.claude-shared" symbolic-ref --quiet --short HEAD)
   [ "$actual" = "$expected" ] || went_wrong "the catalog of $1 is on the branch '$actual', not on $expected"
}
must_have_committed_nothing_in() {
   [ -z "$(git -C "$1" status --porcelain)" ] || went_wrong "the consuming repository $1 has uncommitted changes: $(git -C "$1" status --porcelain | head -3)"
   [ "$(git -C "$1" rev-list --count HEAD)" -eq "$2" ] || went_wrong "the consuming repository $1 has $(git -C "$1" rev-list --count HEAD) commits, not $2"
}
branch_must_exist() { git -C "$machine_clone" show-ref --verify --quiet "refs/heads/$1" || went_wrong "the machine clone has no branch $1"; }
branch_must_not_exist() { git -C "$machine_clone" show-ref --verify --quiet "refs/heads/$1" && went_wrong "the machine clone still has the branch $1"; }
the_catalog_submodules_section_in_the_config_of() { git -C "$1" config --local --get-regexp '^submodule\.\.claude-shared\.' >/dev/null; }
# Whether $1 is a symlink that Windows takes for a link to a file, whatever its target: one that cmd lists among its
# folder's reparse points that aren't folders. Never elsewhere.
is_a_file_symlink_on_windows() {
   command -v cygpath >/dev/null 2>&1 || return 1
   MSYS_NO_PATHCONV=1 cmd /c dir /b /a:l-d "$(cygpath -w "$(dirname -- "$1")")" 2>/dev/null | tr -d '\r' | grep -qxF "$(basename -- "$1")"
}

# ---- The cases ----

echo "The session-start hook of the catalog at $this_catalog, in scratch repositories under $scratch:"
set_up_the_upstream_and_the_publisher
home_claude="$HOME/.claude"
consumer="$scratch/consumer"

start_case "A new machine: ~/.claude's own hook clones the machine clone, as its .claude-shared, and lists every always-on rule"
make_a_consumer "$home_claude"
start_a_session_in "$home_claude"
must_say 'This machine had no clone of the shared Claude config'
must_list_every_always_on_rule
is_a_checkout_of_its_own "$machine_clone" || went_wrong 'there is no machine clone'
[ "$(git -C "$machine_clone" symbolic-ref --quiet --short HEAD)" = main ] || went_wrong 'the machine clone is not on main'
end_case

start_case "~/.claude's next session start: the hook says nothing"
start_a_session_in "$home_claude"
must_say_nothing
end_case

start_case "A checkout with no catalog: the hook makes it a worktree of the machine clone, on the checkout's own branch, and lists every always-on rule"
make_a_consumer "$consumer"
start_a_session_in "$consumer"
must_say 'This checkout had no checkout of the shared Claude config at .claude-shared'
must_say 'It now has one: a git worktree of the machine'
must_list_every_always_on_rule
must_be_a_worktree_of_the_machine_clone_on_its_branch "$consumer"
the_catalog_of_must_be_at "$consumer" "$(upstream_commit)"
must_have_committed_nothing_in "$consumer" 1
end_case

start_case 'The next session start: the hook says nothing'
start_a_session_in "$consumer"
must_say_nothing
end_case

start_case 'Behind: the hook pulls it, lists the always-on rules that changed, commits nothing, and brings the machine clone along'
echo 'A line the test adds.' >> "$publisher/$rule_the_test_changes"
git -C "$publisher" rm --quiet "$rule_the_test_removes"
echo 'A rule the test adds.' > "$publisher/$rule_the_test_adds"
echo 'What only someone changing the rule needs.' > "$publisher/rules/universal/900-a-rule-the-test-changes.rationale.txt"
echo 'A line the test adds.' >> "$publisher/README.md"
publish 'A rule changes, one is removed, one is added, and so is a sidecar'
start_a_session_in "$consumer"
must_say 'were 1 commit behind their upstream, and have now been pulled'
must_say "/$rule_the_test_changes"
must_say "/$rule_the_test_adds"
must_say 'were removed, and no longer apply'
must_say "  $rule_the_test_removes"
must_not_say 'rationale.txt'
must_say 'A rule changes, one is removed, one is added, and so is a sidecar'
the_catalog_of_must_be_at "$consumer" "$(upstream_commit)"
the_catalog_of_must_be_at "$home_claude" "$(upstream_commit)"
must_have_committed_nothing_in "$consumer" 1
end_case

start_case 'The next session start after a pull: the hook says nothing'
start_a_session_in "$consumer"
must_say_nothing
end_case

start_case 'Behind by a change to no always-on rule: the hook pulls it and says that none changed'
echo 'Another line the test adds.' >> "$publisher/README.md"
publish 'The README changes'
start_a_session_in "$consumer"
must_say 'have now been pulled'
must_say 'No always-on rule changed.'
the_catalog_of_must_be_at "$consumer" "$(upstream_commit)"
end_case

start_case "~/.claude behind: its own hook pulls the machine clone and lists what changed"
publish_a_change_to_an_always_on_rule "the change ~/.claude's hook pulls"
start_a_session_in "$home_claude"
must_say 'have now been pulled'
must_say "/$rule_the_test_changes"
the_catalog_of_must_be_at "$home_claude" "$(upstream_commit)"
end_case
start_a_session_in "$consumer"

publish_a_change_to_an_always_on_rule 'the change that the cases below leave unpulled'
level_with_the_upstream_before_that_change=$(commit_checked_out_in "$consumer/.claude-shared")

start_case 'Behind, and the catalog here has uncommitted edits: the hook leaves the pull alone and says why'
echo 'An edit in progress.' >> "$consumer/.claude-shared/README.md"
start_a_session_in "$consumer"
must_say 'are 1 commit behind their upstream, and were not pulled'
must_say 'it has uncommitted edits'
must_say 'sh .claude-shared/git-scripts/pull.sh'
the_catalog_of_must_be_at "$consumer" "$level_with_the_upstream_before_that_change"
end_case
git -C "$consumer/.claude-shared" checkout --quiet -- README.md

start_case 'Behind, and the catalog here has commits that are not published: the hook leaves the pull alone and says why'
git -C "$consumer/.claude-shared" commit --quiet --allow-empty -m 'A commit that is not published'
start_a_session_in "$consumer"
must_say 'were not pulled'
must_say 'it has commits that are not published upstream'
end_case
git -C "$consumer/.claude-shared" reset --quiet --hard "$level_with_the_upstream_before_that_change"

start_case "Behind, and the upstream can't be reached: the hook says that the rules may be behind"
git -C "$machine_clone" remote set-url origin "$scratch/no-such-upstream.git"
start_a_session_in "$consumer"
must_say 'could not be compared with their upstream'
the_catalog_of_must_be_at "$consumer" "$level_with_the_upstream_before_that_change"
end_case
git -C "$machine_clone" remote set-url origin "$the_github_address"
start_a_session_in "$consumer"

start_case 'Two checkouts with the same folder name, in different folders: each gets a branch of its own'
make_a_consumer "$scratch/one/Deskmancer"
make_a_consumer "$scratch/another/Deskmancer"
start_a_session_in "$scratch/one/Deskmancer"
start_a_session_in "$scratch/another/Deskmancer"
must_be_a_worktree_of_the_machine_clone_on_its_branch "$scratch/one/Deskmancer"
must_be_a_worktree_of_the_machine_clone_on_its_branch "$scratch/another/Deskmancer"
[ "$(catalog_branch_for "$(path_of "$scratch/one/Deskmancer")")" != "$(catalog_branch_for "$(path_of "$scratch/another/Deskmancer")")" ] || went_wrong 'the two checkouts have the same branch'
end_case

start_case 'A checkout deleted with a commit that is not published: its branch is kept, and reported at every session start'
deleted="$scratch/deleted-with-work"
make_a_consumer "$deleted"
start_a_session_in "$deleted"
branch_of_the_deleted=$(catalog_branch_for "$(path_of "$deleted")")
git -C "$deleted/.claude-shared" commit --quiet --allow-empty -m 'A commit of the deleted checkout'
rm -rf "$deleted"
start_a_session_in "$consumer"
must_say "has the branch $branch_of_the_deleted, left by a checkout that no longer exists, with 1 commit(s) that are not published"
branch_must_exist "$branch_of_the_deleted"
end_case

start_case 'The deleted checkout made again at the same path: it gets its branch back, with the commit'
make_a_consumer "$deleted"
start_a_session_in "$deleted"
must_say 'which an earlier checkout at this path left'
must_be_a_worktree_of_the_machine_clone_on_its_branch "$deleted"
[ "$(git -C "$deleted/.claude-shared" log -1 --format=%s)" = 'A commit of the deleted checkout' ] || went_wrong 'the commit of the deleted checkout is not back'
end_case
git -C "$deleted/.claude-shared" reset --quiet --hard origin/main
start_a_session_in "$consumer"

start_case 'A checkout deleted with nothing that is not published: its branch is deleted, and nothing said'
make_a_consumer "$scratch/deleted-without-work"
start_a_session_in "$scratch/deleted-without-work"
branch_of_the_deleted=$(catalog_branch_for "$(path_of "$scratch/deleted-without-work")")
rm -rf "$scratch/deleted-without-work"
start_a_session_in "$consumer"
must_say_nothing
branch_must_not_exist "$branch_of_the_deleted"
end_case

start_case 'Another cleanup removes the catalog branch of a deleted checkout after this cleanup lists it'
git -C "$machine_clone" branch --quiet "$branch_of_the_deleted" origin/main
git -C "$machine_clone" branch --quiet "$branch_of_the_deleted-next" origin/main
said=$(
   git() {
      if [ "${3:-}" = for-each-ref ]; then
         listed=$(command git "$@") || return
         command git -C "$machine_clone" branch --quiet --delete "$branch_of_the_deleted" || return
         printf '%s\n' "$listed"
      else
         command git "$@"
      fi
   }
   . "$consumer/.claude-shared/git-scripts/sessionstart-hook.clean-up-after-deleted-checkouts.sh" 2>&1
)
hook_exit_code=$?
must_say_nothing
branch_must_not_exist "$branch_of_the_deleted"
branch_must_not_exist "$branch_of_the_deleted-next"
end_case

start_case 'Cleanup reports a missing origin/main and keeps the branch it could not check'
git -C "$machine_clone" branch --quiet checkout/needs-upstream origin/main
git -C "$machine_clone" update-ref -d refs/remotes/origin/main
said=$(sh "$consumer/.claude-shared/git-scripts/sessionstart-hook.clean-up-after-deleted-checkouts.sh" 2>&1)
hook_exit_code=$?
must_say 'fatal:'
must_say 'origin/main'
branch_must_exist checkout/needs-upstream
git -C "$machine_clone" fetch --quiet origin
end_case

start_case 'Cloyt keeps an explicitly retained local branch after its merged checkout is removed'
git -C "$machine_clone" branch checkout/kept-by-cloyt origin/main
git -C "$machine_clone" branch checkout/ordinary-merged origin/main
git -C "$machine_clone" config --local branch.checkout/kept-by-cloyt.keptByGitCheckouts true
git -C "$machine_clone" config --local branch.checkout/ordinary-merged.keptByGitCheckouts false
start_a_session_in "$consumer"
must_say_nothing
branch_must_exist checkout/kept-by-cloyt
branch_must_not_exist checkout/ordinary-merged
end_case

start_case 'A branch that still mounts the catalog as a submodule: its old hook runs the catalog in it, which says so, pulls, and asks for no new copy of the hook'
mounting="$scratch/still-mounting-it"
make_a_consumer_that_mounts_the_catalog_as_a_submodule "$mounting"
git -C "$mounting/.claude-shared" reset --quiet --hard HEAD~1
said=$(sh "$mounting/.claude-shared/git-scripts/sessionstart-hook.sh" 2>&1)
hook_exit_code=$?
must_say 'still mounts .claude-shared as a git submodule'
must_say "don't commit .claude-shared"
must_say 'have now been pulled'
must_not_say "is no longer the shared Claude config's current one"
the_catalog_of_must_be_at "$mounting" "$(upstream_commit)"
must_have_committed_nothing_in_but_the_catalog() { [ "$(git -C "$1" rev-list --count HEAD)" -eq 1 ] || went_wrong "the consuming repository $1 has a new commit"; }
must_have_committed_nothing_in_but_the_catalog "$mounting"
the_catalog_submodules_section_in_the_config_of "$mounting" || went_wrong "the repository's config lost the submodule's section while the branch still mounts it"
end_case

start_case 'The branch takes the commit that removes the submodule: the clone it leaves, with no work of its own, is replaced by a worktree'
git -C "$mounting" rm --quiet --cached .claude-shared
git -C "$mounting" rm --quiet .gitmodules
echo '/.claude-shared' > "$mounting/.gitignore"
git -C "$mounting" add .gitignore
git -C "$mounting" commit --quiet -m 'Removes the submodule'
start_a_session_in "$mounting"
must_say 'was a clone of the shared Claude config of its own'
must_list_every_always_on_rule
must_be_a_worktree_of_the_machine_clone_on_its_branch "$mounting"
[ ! -e "$mounting/.git/modules/.claude-shared" ] || went_wrong "the submodule's git folder is still there"
the_catalog_submodules_section_in_the_config_of "$mounting" && went_wrong "the repository's config still has the submodule's section"
[ ! -e "$mounting/.git/modules" ] || went_wrong 'the empty modules folder is still there'
end_case

start_case 'A checkout whose catalog is already a worktree switches back to a branch that still mounts it as a submodule: the hook says not to commit .claude-shared'
git -C "$mounting" checkout --quiet -b still-mounting-it HEAD~1 2>/dev/null
start_a_session_in "$mounting"
must_say 'still mounts .claude-shared as a git submodule'
must_say "Don't commit .claude-shared on this branch"
must_be_a_worktree_of_the_machine_clone_on_its_branch "$mounting"
end_case
git -C "$mounting" checkout --quiet - 2>/dev/null

start_case "A checkout whose catalog is a worktree, its repository's config still holding the submodule's section: the hook removes that, and an empty modules folder, keeps another submodule's, and says nothing"
git -C "$consumer" config --local submodule..claude-shared.url "$the_github_address"
git -C "$consumer" config --local submodule..claude-shared.active true
git -C "$consumer" config --local submodule.another.url "$the_github_address"
mkdir -p "$consumer/.git/modules/another"
start_a_session_in "$consumer"
must_say_nothing
the_catalog_submodules_section_in_the_config_of "$consumer" && went_wrong "the repository's config still has the catalog submodule's section"
git -C "$consumer" config --local --get submodule.another.url >/dev/null || went_wrong "another submodule's section is gone"
[ -d "$consumer/.git/modules/another" ] || went_wrong "another submodule's git folder is gone"
git -C "$consumer" config --local --remove-section submodule.another
rm -r "$consumer/.git/modules/another"
start_a_session_in "$consumer"
[ ! -e "$consumer/.git/modules" ] || went_wrong 'the empty modules folder is still there'
end_case

# Puts the repository of a clone of the catalog, as an old submodule's, into the git folder of the linked worktree $1,
# with a commit that is not published when $2 is 'with-a-commit-not-published'.
put_the_old_submodules_repository_into() {
   git clone --quiet --no-checkout "$upstream" "$scratch/old-submodule"
   if [ "${2:-}" = with-a-commit-not-published ]; then
      git -C "$scratch/old-submodule" commit --quiet --allow-empty -m 'A commit that is not published'
   fi
   mkdir "$(git -C "$1" rev-parse --absolute-git-dir)/modules"
   mv "$scratch/old-submodule/.git" "$(git -C "$1" rev-parse --absolute-git-dir)/modules/.claude-shared"
   rm -rf "$scratch/old-submodule"
}
linked="$scratch/consumer-linked"

start_case "A linked worktree whose git folder holds the old submodule's repository, all of it published: the hook removes that and its modules folder, and git can remove the worktree"
git -C "$consumer" worktree add --quiet --detach "$linked"
start_a_session_in "$linked"
linked_git_folder=$(git -C "$linked" rev-parse --absolute-git-dir)
put_the_old_submodules_repository_into "$linked"
start_a_session_in "$linked"
must_say_nothing
[ ! -e "$linked_git_folder/modules" ] || went_wrong "the linked worktree's git folder still has its modules folder"
git -C "$consumer" worktree remove "$linked" 2>/dev/null || went_wrong 'git refuses to remove the linked worktree'
end_case
start_a_session_in "$consumer"

start_case "A linked worktree whose git folder holds the old submodule's repository, with a commit that is not published: the hook keeps it, and says so"
git -C "$consumer" worktree add --quiet --detach "$linked"
start_a_session_in "$linked"
linked_git_folder=$(git -C "$linked" rev-parse --absolute-git-dir)
put_the_old_submodules_repository_into "$linked" with-a-commit-not-published
start_a_session_in "$linked"
must_say "still holds the repository of the shared Claude config's old submodule"
must_say 'holds 1 commit(s) that are not published upstream'
[ -d "$linked_git_folder/modules/.claude-shared" ] || went_wrong 'the old repository is gone'
end_case
rm -rf "$linked_git_folder/modules"
git -C "$consumer" worktree remove --force "$linked"
start_a_session_in "$consumer"

start_case 'A clone left by the submodule with an uncommitted edit: it is left in place, and the hook says why'
with_work="$scratch/left-with-work"
make_a_consumer_that_mounts_the_catalog_as_a_submodule "$with_work"
git -C "$with_work" rm --quiet --cached .claude-shared
git -C "$with_work" rm --quiet .gitmodules
echo '/.claude-shared' > "$with_work/.gitignore"
git -C "$with_work" add .gitignore
git -C "$with_work" commit --quiet -m 'Removes the submodule'
echo 'An edit in progress.' >> "$with_work/.claude-shared/README.md"
start_a_session_in "$with_work"
must_say 'is a clone of the shared Claude config of its own'
must_say 'it has uncommitted edits'
grep -q 'An edit in progress.' "$with_work/.claude-shared/README.md" || went_wrong 'the uncommitted edit is gone'
end_case

start_case "A repository whose .gitignore doesn't ignore .claude-shared: the hook says to add it"
make_a_consumer "$scratch/not-ignoring" not-ignoring-the-catalog
start_a_session_in "$scratch/not-ignoring"
must_say "doesn't ignore .claude-shared"
must_say '/.claude-shared'
end_case

start_case "A repository whose own hook is outdated: the hook says so; replaced and not yet committed, it says nothing"
echo '# An older copy.' >> "$consumer/.claude/$name_of_the_hook"
git -C "$consumer" commit --quiet -m 'An older copy of the hook' -- .claude
start_a_session_in "$consumer"
must_say "is no longer the shared Claude config's current one"
must_say '/git-scripts/copy-into-consuming-repository/attach-shared-claude-config.sessionstart-hook.sh over it'
cp "$publisher/git-scripts/copy-into-consuming-repository/$name_of_the_hook" "$consumer/.claude/$name_of_the_hook"
start_a_session_in "$consumer"
must_say_nothing
end_case
git -C "$consumer" commit --quiet -m 'The current hook' -- .claude

start_case 'A repository whose own hook still has the name it had until 2026-11-19: it runs as before, and the hook says to rename it'
the_name_it_had_before='verify-shared-claude-config.sessionstart-hook.sh'
git -C "$consumer" mv ".claude/$name_of_the_hook" ".claude/$the_name_it_had_before"
git -C "$consumer" commit --quiet -m 'The hook under the name it had before' -- .claude
said=$(sh "$consumer/.claude/$the_name_it_had_before" 2>&1)
hook_exit_code=$?
must_say "is still .claude/$the_name_it_had_before"
must_say "git mv it to .claude/$name_of_the_hook"
must_not_say 'STOP'
end_case
git -C "$consumer" mv ".claude/$the_name_it_had_before" ".claude/$name_of_the_hook"
git -C "$consumer" commit --quiet -m 'The hook under its name' -- .claude

start_case 'A symlink into the catalog that the checkout left as a plain file: the hook tells the agent to stop'
symlink="$consumer/.claude/the-shared-universal-rules"
MSYS=winsymlinks:nativestrict ln -s ../.claude-shared/rules/universal "$symlink" 2>/dev/null
git -C "$consumer" add --all
git -C "$consumer" commit --quiet -m 'Adopts the universal rules'
if git -C "$consumer" ls-tree HEAD -- .claude/the-shared-universal-rules | grep -q '^120000 '; then
   start_a_session_in "$consumer"
   must_say_nothing
   rm "$symlink"
   echo '../.claude-shared/rules/universal' > "$symlink"
   start_a_session_in "$consumer"
   must_say 'STOP: this checkout is degraded'
   must_say '.claude/the-shared-universal-rules'
   must_say 'Turn on Windows Developer Mode'
   end_case
   git -C "$consumer" checkout --quiet -- .claude/the-shared-universal-rules
else
   echo "  skipped $case_name (no symlink could be made here)"
fi

start_case 'A new checkout whose link into the catalog git made as a file symlink, the catalog missing: attaching the catalog makes it again, as a folder symlink'
make_a_consumer "$scratch/linking"
link_path='.claude/rules/01-universal-shared'
git -C "$scratch/linking" update-index --add --cacheinfo "120000,$(printf '../../.claude-shared/rules/universal' | git -C "$scratch/linking" hash-object -w --stdin),$link_path"
git -C "$scratch/linking" commit --quiet -m 'Links the universal rules, with no symlink=dir for them'
git clone --quiet "$scratch/linking" "$scratch/linking-clone"
link="$scratch/linking-clone/$link_path"
if is_a_file_symlink_on_windows "$link"; then
   start_a_session_in "$scratch/linking-clone"
   must_not_say 'STOP'
   is_a_file_symlink_on_windows "$link" && went_wrong "$link_path is still a file symlink"
   [ -d "$link/" ] || went_wrong "$link_path doesn't lead to the catalog's folder"
   must_have_committed_nothing_in "$scratch/linking-clone" 2
   end_case

   start_case 'A file symlink to a folder made in a checkout whose catalog is there: the hook tells the agent to stop, naming it and the fix'
   rm "$link"
   cmd //c mklink "$(cygpath -w "$link")" "$(cygpath -w "$scratch/linking-clone/.claude-shared/rules/universal")" >/dev/null
   is_a_file_symlink_on_windows "$link" || went_wrong 'the test could not make a file symlink to a folder'
   start_a_session_in "$scratch/linking-clone"
   must_say 'STOP: this checkout is degraded'
   must_say "$link_path — a file symlink to a folder"
   must_say "delete it, then git restore --source=HEAD --worktree -- $link_path"
   must_not_say 'Developer Mode'
   end_case
else
   echo "  skipped $case_name, and the one after it (git makes no file symlinks here)"
fi

start_case 'A link to a rule the catalog deleted: the hook says to remove it, as a cleanup for the agent, with no STOP'
link_path='.claude/rules/the-rule-the-test-removes.md'
commit_a_symlink "$consumer" "$link_path" "../../.claude-shared/$rule_the_test_removes"
if [ -L "$consumer/$link_path" ]; then
   start_a_session_in "$consumer"
   must_say "Nothing is degraded, and Magnus needn't be told"
   must_say "$link_path — the shared Claude config deleted its target, $rule_the_test_removes, in"
   must_say "Fix: git rm -- $link_path ; commit that"
   must_not_say 'STOP'
   must_not_say 'Developer Mode'
   end_case
else
   echo "  skipped $case_name (no symlink could be made here)"
fi
git -C "$consumer" rm --quiet -- "$link_path"
git -C "$consumer" commit --quiet -m 'Removes the link to the rule the test removes'

start_case 'A link to a skill the catalog moved: the hook says where it went, as a cleanup for the agent, with no STOP'
mkdir "$publisher/skills/a-skill-the-test-moves"
echo 'A skill of the test.' > "$publisher/skills/a-skill-the-test-moves/SKILL.md"
publish 'A skill the test moves'
start_a_session_in "$consumer"
link_path='.claude/skills/shared-a-skill-the-test-moves'
commit_a_symlink "$consumer" "$link_path" '../../.claude-shared/skills/a-skill-the-test-moves'
git -C "$publisher" mv skills/a-skill-the-test-moves skills/a-skill-the-test-moved
publish 'The skill the test moves is moved'
if [ -L "$consumer/$link_path" ]; then
   start_a_session_in "$consumer"
   must_say "$link_path — the shared Claude config moved its target, skills/a-skill-the-test-moves, to skills/a-skill-the-test-moved, in"
   must_say 'Fix: point each moved one at its new place'
   must_not_say 'git rm'
   must_not_say 'STOP'
   end_case
else
   echo "  skipped $case_name (no symlink could be made here)"
fi
git -C "$consumer" rm --quiet -- "$link_path"
git -C "$consumer" commit --quiet -m 'Removes the link to the skill the test moves'

start_case "pull.sh: rebases the checkout's commits and edits onto upstream main, and says what came in"
publish_a_change_to_an_always_on_rule 'the change pull.sh brings in'
git -C "$consumer/.claude-shared" commit --quiet --allow-empty -m 'A commit of the consumer'
echo 'An edit in progress.' >> "$consumer/.claude-shared/README.md"
said=$(sh "$consumer/.claude-shared/git-scripts/pull.sh" 2>&1)
hook_exit_code=$?
must_say 'Received from upstream:'
must_say 'the change pull.sh brings in'
[ "$(git -C "$consumer/.claude-shared" rev-parse HEAD~1)" = "$(upstream_commit)" ] || went_wrong 'the commit of the consumer is not on top of upstream main'
grep -q 'An edit in progress.' "$consumer/.claude-shared/README.md" || went_wrong 'the uncommitted edit is gone'
end_case

start_case 'push.sh --message: commits the edits, and publishes them, with the commit before them, to upstream main'
said=$(sh "$consumer/.claude-shared/git-scripts/push.sh" --message 'An edit the consumer publishes' 2>&1)
hook_exit_code=$?
must_say 'Published upstream:'
must_say 'A commit of the consumer'
must_say 'An edit the consumer publishes'
[ "$(git -C "$upstream" log -1 --format=%s main)" = 'An edit the consumer publishes' ] || went_wrong 'upstream main does not have the edit'
[ -z "$(git -C "$consumer/.claude-shared" status --porcelain)" ] || went_wrong 'the checkout still has uncommitted edits'
end_case
git -C "$publisher" pull --quiet --rebase

start_case 'push.sh with uncommitted edits and no --message: it publishes nothing, and says why'
echo 'An edit in progress.' >> "$consumer/.claude-shared/README.md"
said=$(sh "$consumer/.claude-shared/git-scripts/push.sh" 2>&1)
[ $? -ne 0 ] || went_wrong 'push.sh succeeded'
hook_exit_code=0
must_say 'has uncommitted edits'
end_case
git -C "$consumer/.claude-shared" checkout --quiet -- README.md

start_case 'A checkout moved to another folder: its catalog stays attached, at its next session start and the one after'
make_a_consumer "$scratch/to-be-moved"
start_a_session_in "$scratch/to-be-moved"
mv "$scratch/to-be-moved" "$scratch/moved"
start_a_session_in "$scratch/moved"
must_say_nothing
start_a_session_in "$scratch/moved"
must_say_nothing
is_a_checkout_of_the_machine_clone "$scratch/moved/.claude-shared" || went_wrong 'the moved checkout lost its catalog'
end_case

start_case "An edit in progress to the steps in ~/.claude's catalog: it runs in ~/.claude's session starts only"
echo 'echo "AN EDIT IN PROGRESS TO THE CLEAN-UP STEP"' >> "$machine_clone/git-scripts/sessionstart-hook.clean-up-after-deleted-checkouts.sh"
start_a_session_in "$consumer"
must_not_say 'AN EDIT IN PROGRESS TO THE CLEAN-UP STEP'
start_a_session_in "$home_claude"
must_say 'AN EDIT IN PROGRESS TO THE CLEAN-UP STEP'
end_case
git -C "$machine_clone" checkout --quiet -- git-scripts/sessionstart-hook.clean-up-after-deleted-checkouts.sh

start_case 'Sessions starting at once in eight checkouts, the upstream ahead: every hook attaches or pulls, and none fails'
publish_a_change_to_an_always_on_rule 'the change the sessions starting at once pull'
at_once="$consumer $scratch/one/Deskmancer $scratch/another/Deskmancer $deleted"
for number in 1 2 3 4; do
   make_a_consumer "$scratch/at-once-$number"
   at_once="$at_once $scratch/at-once-$number"
done
for checkout in $at_once; do
   (sh "$checkout/.claude/$name_of_the_hook" > "$checkout.said" 2>&1; echo $? > "$checkout.exit-code") &
done
wait
said=''
hook_exit_code=0
for checkout in $at_once; do
   said="$said$(cat "$checkout.said")
"
   [ "$(cat "$checkout.exit-code")" -eq 0 ] || hook_exit_code=$(cat "$checkout.exit-code")
   must_be_a_worktree_of_the_machine_clone_on_its_branch "$checkout"
   the_catalog_of_must_be_at "$checkout" "$(upstream_commit)"
done
must_not_say 'could not be compared'
must_not_say 'failed'
must_not_say 'STOP'
end_case

if [ "$failed_cases" -gt 0 ]; then
   echo "$failed_cases case(s) FAILED. The scratch repositories are kept: $scratch"
   exit 1
fi
rm -rf "$scratch"
echo 'Every case passed.'
