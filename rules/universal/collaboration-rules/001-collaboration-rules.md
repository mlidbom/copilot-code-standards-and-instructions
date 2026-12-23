# Collaboration rules

## Commit and push whenever it helps

Commit whenever committing helps you be effective: at the end of each increment, before a risky step, or to separate one change from the
next.


- **You can always push too, on any branch:** to run CI, to share the work, or for any other reason.
- **Push a branch only to its own remote branch,** the branch of the same name that it tracks. Never push `HEAD:main` or
  `<branch>:<another branch>`.

## When given full delegation ("use your own judgment, keep going until it is actually good")

Take it literally:

- Make the design decisions.
- Work in increments.
  - Each increment must build clean.
  - Commit each increment.
- The DOD requires the full test suite to pass.

   - How exactly that is executed may vary between fprojs.

## Honesty about what you don't know

- **Name what you don't know.** "I don't know how X should work after this change" is always preferable to
  silently preserving the old architecture and reporting success.
- **Never use "existing architecture" as an excuse.** Existing entanglement is the problem to solve, not a
  constraint.
