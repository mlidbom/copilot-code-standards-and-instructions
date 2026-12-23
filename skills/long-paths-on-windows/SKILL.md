---
name: long-paths-on-windows
description: >-
  What to do when a path's length breaks something on Windows, at about 260 characters: a build, a run of tests, git,
  NCrunch, or the start of a program from a deep folder. Says which limit it is, whose, and what lifts or avoids it
  without shortening a name. Use it before renaming or moving anything to make a path shorter.
---

# Long paths on Windows: find whose limit it is, and leave the names alone

**The rule,** in the code standards (conceptual coherence and naming, "Never shortened for a path limit"): no sname,
namespace, file's or folder's name, sproj's or worktree's is shortened for a path. A path that breaks something is a
shortfall of the tooling. Magnus, 2026-12-11: "I want a process in place that never causes aigentst to need to shorten
fnames in order to stay under the limit."

Cloyt, the fproj at `C:\Dev\Cloyt`, met each limit below and has a fix for each, proven by its gate. Its full account,
with the measurements, is `C:\Dev\Cloyt\dev_docs\long-paths.md`, and the files named here are under `C:\Dev\Cloyt\src`,
but for the one script, which its line places. Read and copy from there. A change to Cloyt itself goes to its raigent cloyt-owner-rep.

## 1. Check the machine first

- **Windows:** `Get-ItemPropertyValue HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem LongPathsEnabled` answers 1.
- **git:** `git config --system core.longpaths` answers true.

Both are on on Magnus's two machines. Another machine, such as a CI runner, may lack them. Windows' setting takes an
elevated prompt and changes a machine: ask before setting it.

## 2. Find whose limit it is

With both settings on, .NET reads and writes files at any length. What still fails is one of these:

| What fails | Whose limit | What works |
|---|---|---|
| A program at a path of 260 characters or more doesn't start | Windows starts it only if the starter declares long-path support in its manifest, `longPathAware`, and names the program to `CreateProcessW` as the application name. .NET's `Process.Start` gives it only in the command line, until .NET 12. | Every program the fproj builds declares it: `cfprojs/LongPathSupport.targets`. Starts go through code that names the program: `WindowsExecutableResolver` and `WindowsProcessCreationOptions`, in `cfprojs/OperatingSystems/OperatingSystems.Windows/Processes/Creation`. |
| A process's working folder is too long | Windows: 258 characters, and nothing lifts it | Work in a short folder and pass the long path as an argument. For what runs in the background: `NeutralWorkingDirectory`, in `cfprojs/OperatingSystems`. |
| `dotnet test` fails in a deep bin folder | Microsoft's test host and xUnit's runner start programs through `Process.Start`: a program's path of at most 259 | Run a copy of the build in a short folder inside the checkout: `RunBuildCopiesFolder.targets`. |
| LibGit2Sharp refuses a repository | libgit2: a git folder's path of at most 191, by design | A short root for the repository and its worktrees. Refuse a new worktree whose git folder would pass it, before anything is made. |
| `git worktree add` or `git status` fails | git: a folder over 215, a git folder of 252; without `core.longpaths`, no file checked out at 260 or more | `core.longpaths`, and a short root. |
| `pwsh` starts no program at a path over 259 | PowerShell 7, in every release; no fix is planned | Start it through a program that declares long-path support: `LongPathProgramStarter.psm1`, in `C:\Dev\Cloyt\scripts\running-programs`. |
| Python's `subprocess` doesn't start it | It names the program to Windows only when given `executable=` | Give it. |
| A program given by its bare name isn't found, though it is on the PATH | Windows' own search refuses a name it finds at a path over 259 | Look the name up yourself, and name the full path. |
| A tool refuses a path that begins `\\?\` | .NET's host adds that prefix to a program's own path of 260 characters or more | Cut it off where it enters: `ProgramDirectory`, in `cfprojs/WindowsFacilities`. |
| NCrunch misses tests, or reports OK with nothing built | NCrunch before 5.26 declares no long-path support in its .NET Framework programs | Update NCrunch to 5.26 or later, where long paths work in every IDE, the console tool, the MCP server and the grid node. |
| One file's or folder's name passes 255 characters | NTFS | The one limit on a single name. A nested type's file may abbreviate its own name, never the type's. |

## 3. Shorten the root, never the names

Every limit above counts the characters before a name as well as the name. So:

- **The repository at `C:\Dev\<repository>`, its worktrees in `C:\Dev\_worktrees\<repository>`,** where Cloyt makes them: the folder is Magnus's
  choice, in Cloyt's Settings.
- **A folder that code makes from a name at run time is bounded:** the name whole while it fits, else its beginning and a
  few hexadecimal digits. `BoundedFolderName`, in `cfprojs/OperatingSystems`, keeps it to 40 characters.

## 4. What an fproj takes from Cloyt

- **Two build files, imported from the fproj's `Directory.Build.targets`:**
  - `cfprojs/LongPathSupport.targets`, with `LongPathSupport.manifest` beside it: every
    program the fproj builds declares long-path support. A program with a manifest of its own fails its build until that
    manifest declares it.
  - `cfprojs/LongPathSettings.targets`: the build stops on a machine where Windows' setting is off, and says the
    command that turns it on. That may not suit a library other people build: the fproj's owner-rep decides.
- **The rest only where the fproj meets its limit:** "What another fproj copies" in Cloyt's account lists each piece.

## 5. An error on a path says three things

Which limit was met and whose it is, that no name is to be shortened, and what to do instead. Write errors of your own
that way, as `WindowsWorkingFolderTooLongException` in `cfprojs/OperatingSystems/OperatingSystems.Windows/Processes/Creation` does.

## When nothing here fits

Shorten nothing. Open a topic for Magnus, tagged `paths`: what broke, at what length, and whose limit you think it is.
Tell cloyt-owner-rep too, so that Cloyt's account and this skill take it in. Before building a workaround of your
own, have a subagent search the web for a standard fix or the vendor's own word.
