#!/bin/sh
# Verifies that every symlink the committed tree (HEAD) carries under .claude/ is a real symlink in the
# working tree that resolves to an existing target, and on Windows, that one to a folder is a folder symlink.
#
# Guards against the silent failure mode where a checkout with core.symlinks=false (or no Developer Mode on
# Windows) materializes committed symlinks as plain text files containing the target path — which Claude Code
# would then load as garbage rules/skills without complaint. And against a file symlink to a folder, which Windows
# can't open.
#
# A link whose target the catalog has since deleted or moved is no such failure: the checkout is as it should be, and
# the repository has a link to remove or point at the new place. It is reported apart, with that fix, and with the
# catalog's commit that deleted or moved the target.
#
# POSIX sh + git only, and cmd on Windows: no PowerShell dependency. Checks the consuming checkout given as $1, or else the one this
# script's checkout of the catalog is in: the folder its .claude-shared is in. Silent on success; on failure exits non-zero with fix instructions on stderr — the
# right contract for a build/CI gate: 2 when a link is broken, so the checkout is degraded, and 3 when the only failures
# are links to what the catalog deleted or moved. NOTE for SessionStart hooks: a SessionStart hook reaches the agent ONLY
# via stdout on exit 0 (stderr on a non-zero exit goes to the user, never the agent, and cannot block the
# session), so the session-start hook runs it through the adapter sessionstart-hook.verify-claude-symlinks.sh, which
# re-emits this failure on stdout. (PowerShell twin for build scripts: verify-claude-symlinks.ps1.)
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# The .claude/ symlinks to check are the consuming checkout's, not those of the catalog's own checkout.
repo=${1:-$(dirname -- "$(git -C "$script_dir" rev-parse --show-toplevel)")}
catalog="$repo/.claude-shared"

# The committed tree (HEAD) — not the index — is the source of truth for which paths are symlinks. A degraded
# checkout can leave the index ALSO recording a path as a plain file (mode 100644, once the materialized plain
# file is staged); reading the index would then drop that path from the checklist and miss the very corruption
# we exist to catch. git ls-tree -r HEAD prints "<mode> <type> <sha>\t<path>" — symlinks are mode 120000; the
# path follows a TAB.
symlinks=$(git -C "$repo" ls-tree -r HEAD -- .claude | grep '^120000 ' | cut -f2-)

# Whether Windows can't open the symlink $1, whose target is a folder, as a folder: so it is a file symlink, which Git
# for Windows makes when the target is missing at checkout and no symlink=dir attribute says it's a folder. Git Bash
# follows it to the folder as it does a folder symlink, so only Windows itself tells them apart: cmd can't change into
# it. Elsewhere a symlink has no such kind.
windows_cannot_open_it_as_a_folder() {
   command -v cygpath >/dev/null 2>&1 || return 1
   ! cmd //c cd "$(cygpath -w "$1")" >/dev/null 2>&1
}

# The path in the repository that the symlink at its path $1 leads to by the target $2, with . and .. worked out
# from the text alone, since none of it need exist. Fails for a target outside the repository.
path_in_the_repository_of_the_target() {
   case $2 in /* | [A-Za-z]:*) return 1 ;; esac
   unresolved="$(dirname -- "$1")/$2"
   resolved=''
   set -f
   old_ifs=$IFS
   IFS=/
   for part in $unresolved; do
      case $part in
         '' | .) ;;
         ..)
            if [ -z "$resolved" ]; then
               IFS=$old_ifs
               set +f
               return 1
            fi
            resolved=${resolved%/*}
            ;;
         *) resolved="$resolved/$part" ;;
      esac
   done
   IFS=$old_ifs
   set +f
   echo "${resolved#/}"
}

# Where the catalog's commit $1, which took its path $2 away, moved it to: a file, or a folder, found by where its
# files went. Nothing when the commit deleted it.
where_the_catalog_moved() {
   git -C "$catalog" diff --name-status -M --diff-filter=R "$1~1" "$1" | awk -F '\t' -v from="$2" '
      $2 == from { print $3; exit }
      index($2, from "/") == 1 {
         rest = substr($2, length(from) + 1)
         if (substr($3, length($3) - length(rest) + 1) == rest) { print substr($3, 1, length($3) - length(rest)); exit }
      }'
}

broken=''              # links that leave the checkout degraded, each with what is wrong with it
left_as_plain_files='' # whether git left any of them as a plain file or folder
deleted=''             # links to what the catalog deleted, each with the commit that deleted it
deleted_paths=''
moved=''               # links to what the catalog moved, each with where to and the commit that moved it

# Sorts the symlink at the path $1, which leads to nothing, by why: a link to what the catalog deleted or moved, which
# the repository cleans up, or else a broken one.
sort_a_symlink_that_leads_nowhere() {
   target=$(readlink -- "$repo/$1")
   if ! in_the_repository=$(path_in_the_repository_of_the_target "$1" "$target") ||
      [ "${in_the_repository#.claude-shared/}" = "$in_the_repository" ]; then
      broken="${broken}  $1 — symlink does not resolve: its target, $target, is missing
"
      return
   fi
   in_the_catalog=${in_the_repository#.claude-shared/}
   if [ ! -e "$catalog/.git" ]; then
      broken="${broken}  $1 — symlink does not resolve: its target is in .claude-shared, which is no checkout of the shared Claude config. A session start attaches it.
"
      return
   fi
   if [ -n "$(git -C "$catalog" ls-tree HEAD -- "$in_the_catalog")" ]; then
      broken="${broken}  $1 — symlink does not resolve: the shared Claude config has $in_the_catalog, but its checkout, .claude-shared, is missing it
"
      return
   fi
   deletion=$(git -C "$catalog" log -1 --no-renames --diff-filter=D --format='%h %s' HEAD -- "$in_the_catalog")
   if [ -z "$deletion" ]; then
      broken="${broken}  $1 — symlink does not resolve: the shared Claude config has no $in_the_catalog, and never had. The link is wrong, or .claude-shared is behind the commit that adds it.
"
      return
   fi
   commit=${deletion%% *}
   in_the_commit="in $commit \"${deletion#* }\""
   new_place=$(where_the_catalog_moved "$commit" "$in_the_catalog")
   if [ -n "$new_place" ]; then
      moved="${moved}  $1 — the shared Claude config moved its target, $in_the_catalog, to $new_place, $in_the_commit
"
   else
      deleted="${deleted}  $1 — the shared Claude config deleted its target, $in_the_catalog, $in_the_commit
"
      deleted_paths="$deleted_paths $1"
   fi
}

while IFS= read -r path; do
   [ -n "$path" ] || continue
   full="$repo/$path"
   if [ ! -L "$full" ]; then
      left_as_plain_files=yes
      broken="${broken}  ${path} — git tracks this as a symlink, but the working tree has a plain file/directory
"
   elif [ ! -e "$full" ]; then
      sort_a_symlink_that_leads_nowhere "$path"
   elif [ -d "$full" ] && windows_cannot_open_it_as_a_folder "$full"; then
      broken="${broken}  ${path} — a file symlink to a folder, which Windows can't open: git made it before its target existed, with no symlink=dir for it in .gitattributes. Fix: delete it, then git restore --source=HEAD --worktree -- ${path} ; and add the symlink=dir line that covers it (.claude-shared/README.md).
"
   fi
done <<EOF
$symlinks
EOF

[ -n "$broken$deleted$moved" ] || exit 0

{
   if [ -n "$broken" ]; then
      printf 'Claude config symlinks are broken:\n%s' "$broken"
      if [ -n "$left_as_plain_files" ]; then
         cat <<EOF

Fix for those the working tree has as a plain file/directory:
  1. Turn on Windows Developer Mode (Settings > System > For developers) so symlinks can be created without elevation.
  2. git config core.symlinks true     (add --global to cover future clones)
  3. Restore the links: git restore --source=HEAD --staged --worktree -- .claude
EOF
      fi
   fi
   if [ -n "$deleted$moved" ]; then
      [ -z "$broken" ] || echo
      printf 'Claude config symlinks lead to what the shared Claude config no longer has:\n%s%s\n' "$deleted" "$moved"
      [ -z "$deleted" ] || echo "Fix: git rm --$deleted_paths ; commit that, and drop any mention of what these links led to from this repository's own rules."
      [ -z "$moved" ] || echo "Fix: point each moved one at its new place, and commit that."
   fi
} >&2
# A broken link leaves the checkout degraded; a link to what the catalog deleted or moved only needs cleaning up.
[ -z "$broken" ] || exit 2
exit 3
