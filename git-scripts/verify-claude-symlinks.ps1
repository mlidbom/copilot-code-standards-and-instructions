# Verifies that every symlink the committed tree (HEAD) carries under .claude/ is a real symlink in the
# working tree that resolves to an existing target.
#
# Guards against the silent Windows failure mode: a checkout with core.symlinks=false materializes
# committed symlinks as plain text files containing the target path — which Claude Code would then
# load as garbage rules/skills without complaint.
#
# A link whose target the catalog has since deleted or moved is no such failure: the checkout is as it should be, and
# the repository has a link to remove or point at the new place. It is reported apart, with that fix, and with the
# catalog's commit that deleted or moved the target. Says the same as its twin, verify-claude-symlinks.sh.
#
# Silent on success; throws with fix instructions on failure.

# The .claude/ symlinks to check are the consuming checkout's: the folder that this checkout of the catalog, its
# .claude-shared, is in.
$repoRoot = Split-Path -Parent (git -C $PSScriptRoot rev-parse --show-toplevel)
$catalog = Join-Path $repoRoot '.claude-shared'

# Whether the symlink $link is a file symlink whose target is a folder. Git for Windows makes one when the target is
# missing at checkout and no symlink=dir attribute says it's a folder; opening it, as ResolveLinkTarget does, is then
# denied.
function IsAFileSymlinkToAFolder($link) {
   if ($link.Attributes -band [System.IO.FileAttributes]::Directory) { return $false }
   $targetPath = [System.IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $link.FullName) $link.Target))
   return Test-Path -LiteralPath $targetPath -PathType Container
}

# The path in the catalog, with / between its parts, that the symlink $link leads to. Nothing when it leads outside
# the catalog.
function PathInTheCatalogOfTheTarget($link) {
   $targetPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine((Split-Path -Parent $link.FullName), $link.Target))
   $catalogFolder = [System.IO.Path]::GetFullPath($catalog) + [System.IO.Path]::DirectorySeparatorChar
   if (-not $targetPath.StartsWith($catalogFolder, [System.StringComparison]::OrdinalIgnoreCase)) { return $null }
   return $targetPath.Substring($catalogFolder.Length).Replace('\', '/')
}

# Where the catalog's commit $commit, which took its path $pathInTheCatalog away, moved it to: a file, or a folder,
# found by where its files went. Nothing when the commit deleted it.
function WhereTheCatalogMoved($commit, $pathInTheCatalog) {
   foreach ($line in git -C $catalog diff --name-status -M --diff-filter=R "$commit~1" $commit) {
      $from, $to = ($line -split "`t")[1, 2]
      if ($from -eq $pathInTheCatalog) { return $to }
      if ($from.StartsWith("$pathInTheCatalog/")) {
         $rest = $from.Substring($pathInTheCatalog.Length)
         if ($to.EndsWith($rest)) { return $to.Substring(0, $to.Length - $rest.Length) }
      }
   }
}

# Why the symlink $link at $relativePath leads to nothing: a link to what the catalog deleted or moved, which the
# repository cleans up, or else a broken one.
function WhyItLeadsNowhere($relativePath, $link) {
   $inTheCatalog = PathInTheCatalogOfTheTarget $link
   if (-not $inTheCatalog) {
      return @{ Kind = 'broken'; Line = "$relativePath — symlink does not resolve: its target, $($link.Target), is missing" }
   }
   if (-not (Test-Path -LiteralPath (Join-Path $catalog '.git'))) {
      return @{ Kind = 'broken'; Line = "$relativePath — symlink does not resolve: its target is in .claude-shared, which is no checkout of the shared Claude config. A session start attaches it." }
   }
   if (git -C $catalog ls-tree HEAD -- $inTheCatalog) {
      return @{ Kind = 'broken'; Line = "$relativePath — symlink does not resolve: the shared Claude config has $inTheCatalog, but its checkout, .claude-shared, is missing it" }
   }
   $deletion = git -C $catalog log -1 --no-renames --diff-filter=D --format='%h %s' HEAD -- $inTheCatalog
   if (-not $deletion) {
      return @{ Kind = 'broken'; Line = "$relativePath — symlink does not resolve: the shared Claude config has no $inTheCatalog, and never had. The link is wrong, or .claude-shared is behind the commit that adds it." }
   }
   $commit, $subject = $deletion -split ' ', 2
   $inTheCommit = "in $commit `"$subject`""
   $newPlace = WhereTheCatalogMoved $commit $inTheCatalog
   if ($newPlace) {
      return @{ Kind = 'moved'; Line = "$relativePath — the shared Claude config moved its target, $inTheCatalog, to $newPlace, $inTheCommit" }
   }
   return @{ Kind = 'deleted'; Line = "$relativePath — the shared Claude config deleted its target, $inTheCatalog, $inTheCommit" }
}

# The committed tree (HEAD) — not the index — is the source of truth for which paths are symlinks. A degraded
# checkout can leave the index ALSO recording a path as a plain file (mode 100644, once the materialized plain
# file is staged); reading the index would then drop that path from the checklist and miss the very corruption
# we exist to catch.
$symlinkPaths = git -C $repoRoot ls-tree -r HEAD -- .claude |
   Where-Object { $_ -match '^120000\s' } |
   ForEach-Object { ($_ -split "`t", 2)[1] }

$broken = @()             # links that leave the checkout degraded, each with what is wrong with it
$leftAsPlainFiles = $false # whether git left any of them as a plain file or folder
$deleted = @()            # links to what the catalog deleted, each with the commit that deleted it
$deletedPaths = @()
$moved = @()              # links to what the catalog moved, each with where to and the commit that moved it
foreach ($relativePath in $symlinkPaths) {
   $fullPath = Join-Path $repoRoot $relativePath
   $item = Get-Item $fullPath -Force -ErrorAction SilentlyContinue
   if (-not $item -or $item.LinkType -ne 'SymbolicLink') {
      $leftAsPlainFiles = $true
      $broken += "  $relativePath — git tracks this as a symlink, but the working tree has a plain file/directory"
      continue
   }
   if (IsAFileSymlinkToAFolder $item) {
      $broken += "  $relativePath — a file symlink to a folder, which Windows can't open: git made it before its target existed, with no symlink=dir for it in .gitattributes. Fix: delete it, then git restore --source=HEAD --worktree -- $relativePath ; and add the symlink=dir line that covers it (.claude-shared/README.md)."
      continue
   }
   $target = $item.ResolveLinkTarget($true)
   if ($target -and $target.Exists) { continue }
   $why = WhyItLeadsNowhere $relativePath $item
   switch ($why.Kind) {
      'broken' { $broken += "  $($why.Line)" }
      'moved' { $moved += "  $($why.Line)" }
      'deleted' {
         $deleted += "  $($why.Line)"
         $deletedPaths += $relativePath
      }
   }
}

$sections = @()
if ($broken.Count -gt 0) {
   $section = "Claude config symlinks are broken:`n$($broken -join "`n")"
   if ($leftAsPlainFiles) {
      $section += @"


Fix for those the working tree has as a plain file/directory:
  1. Turn on Windows Developer Mode (Settings > System > For developers) so symlinks can be created without elevation.
  2. git config core.symlinks true     (add --global to cover future clones)
  3. Restore the links: git restore --source=HEAD --staged --worktree -- .claude
"@
   }
   $sections += $section
}
if ($deleted.Count + $moved.Count -gt 0) {
   $section = "Claude config symlinks lead to what the shared Claude config no longer has:`n$(($deleted + $moved) -join "`n")`n"
   if ($deleted.Count -gt 0) {
      $section += "`nFix: git rm -- $($deletedPaths -join ' ') ; commit that, and drop any mention of what these links led to from this repository's own rules."
   }
   if ($moved.Count -gt 0) {
      $section += "`nFix: point each moved one at its new place, and commit that."
   }
   $sections += $section
}
if ($sections.Count -gt 0) {
   throw ($sections -join "`n`n")
}
