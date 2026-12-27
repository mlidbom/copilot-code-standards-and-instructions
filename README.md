# Shared Claude Code configuration: moved into Cloyt

Until 2026-12-27, this repository had the skills that several repositories shared, and the scripts that attached it to each checkout
as `.claude-shared/`. The skills are now in Cloyt's libraries, which give them to each aigent, as the airules have been since
2026-12-26. The files are in this repository's history.

`git-scripts/sessionstart-hook.sh` is still here, and does nothing. A checkout of an older commit runs it when an hsession starts there.
