#!/bin/sh
# Verifies that every symlink the committed tree (HEAD) carries under .claude/ is a real symlink in the
# working tree that resolves to an existing target, and on Windows, that one to a folder is a folder symlink.
#
# Guards against the silent failure mode where a checkout with core.symlinks=false (or no Developer Mode on
# Windows) materializes committed symlinks as plain text files containing the target path — which Claude Code
# would then load as garbage rules/skills without complaint. And against a file symlink to a folder, which Windows
# can't open.
#
# POSIX sh + git only, and cmd on Windows: no PowerShell dependency. Checks the consuming checkout given as $1, or else the one this
# script's checkout of the catalog is in: the folder its .claude-shared is in. Silent on success; on failure exits non-zero with fix instructions on stderr — the
# right contract for a build/CI gate. NOTE for SessionStart hooks: a SessionStart hook reaches the agent ONLY
# via stdout on exit 0 (stderr on a non-zero exit goes to the user, never the agent, and cannot block the
# session), so the session-start hook runs it through the adapter sessionstart-hook.verify-claude-symlinks.sh, which
# re-emits this failure on stdout. (PowerShell twin for build scripts: verify-claude-symlinks.ps1.)
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# The .claude/ symlinks to check are the consuming checkout's, not those of the catalog's own checkout.
repo=${1:-$(dirname -- "$(git -C "$script_dir" rev-parse --show-toplevel)")}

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

broken=''
while IFS= read -r path; do
   [ -n "$path" ] || continue
   full="$repo/$path"
   if [ ! -L "$full" ]; then
      broken="${broken}  ${path} — git tracks this as a symlink, but the working tree has a plain file/directory
"
   elif [ ! -e "$full" ]; then
      broken="${broken}  ${path} — symlink does not resolve
"
   elif [ -d "$full" ] && windows_cannot_open_it_as_a_folder "$full"; then
      broken="${broken}  ${path} — a file symlink to a folder, which Windows can't open: git made it before its target existed, with no symlink=dir for it in .gitattributes. Fix: delete it, then git restore --source=HEAD --worktree -- ${path} ; and add the symlink=dir line that covers it (.claude-shared/README.md).
"
   fi
done <<EOF
$symlinks
EOF

[ -z "$broken" ] && exit 0

cat >&2 <<EOF
Claude config symlinks are broken:
$broken
Fix:
  1. Turn on Windows Developer Mode (Settings > System > For developers) so symlinks can be created without elevation.
  2. git config core.symlinks true     (add --global to cover future clones)
  3. Restore the links: git restore --source=HEAD --staged --worktree -- .claude
EOF
# Exit 2 so a SessionStart hook surfaces the stderr message instead of failing silently.
exit 2
