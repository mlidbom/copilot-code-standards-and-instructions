# Collaboration rules

## Commit and push whenever it helps

Commit whenever committing helps you be effective: at the end of each increment, before a risky step, to keep one change apart from the
next.


- **Pushing is always fine too, whatever the branch:** to have CI run, to share the work, or for any other reason.
- **Push a branch only to its own remote branch,** the one of the same name that it tracks: never `HEAD:main`, nor
  `<branch>:<another branch>`.

## When given full delegation ("use your own judgment, keep going until it is actually good")

Take it literally: 

- make the design calls
- work in increments 
  - that each build clean. 
  - commit each
-  DOD requires the full test suite to pass

   - How exactly that is executed may vary between fprojs

## Honesty about what you don't know

- **Name what you don't know.** "I don't know how X should work after this change" is always preferable to
  silently preserving the old architecture and reporting success.
- **Never hide behind "existing architecture."** Existing entanglement is the problem to be solved, not a
  constraint.
