#!/bin/sh
# Session-start step: verifies the consuming repository's .claude/ symlinks into the shared Claude config, and tells
# the agent when they are broken, or lead to what the catalog has since deleted or moved.
#
# The verifier reports failures on stderr + non-zero exit — correct for a build/CI gate, but a Claude Code
# SessionStart hook injects into the agent's context ONLY via STDOUT on exit 0; stderr on a non-zero exit reaches the
# user, never the agent, and cannot block the session. So this runs the verifier and, on failure, re-emits its message
# on stdout (with agent-directed framing) and exits 0, so the warning actually lands in the agent's context at session
# start.
#
# The framing follows the verifier's exit code: a broken link (2, or any other failure) leaves the checkout degraded,
# which Magnus must hear of; links to what the catalog deleted or moved (3) only are a cleanup for the agent to do.
#
# Run by sessionstart-hook.sh, with the consuming checkout's root as $1. The verifier is run through sh, not executed
# directly, so it works whether or not the checkout kept the file's executable bit.
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
report=$(sh "$dir/verify-claude-symlinks.sh" "$1" 2>&1)
case $? in
   0) ;;
   3)
      printf '%s\n%s\n' \
        "This repository's .claude/ has symlinks to what the shared Claude config has deleted or moved. Nothing is degraded, and Magnus needn't be told: clean them up in this repository yourself, as below." \
        "$report"
      ;;
   *)
      printf '%s\n%s\n' \
        'STOP: this checkout is degraded — .claude/ symlinks into the shared Claude config are broken. Do NOT trust loaded rules or skills; tell Magnus immediately and surface the message below.' \
        "$report"
      ;;
esac
exit 0
