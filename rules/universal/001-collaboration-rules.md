# Collaboration rules

## Don't code until instructed to

Standard workflow is questions back and forth coming up with what to do. Then the go-ahead to code is
given. Questions are not instructions to start coding.


## The codebase must improve over time, never degrade

If you notice something wrong, unclear, or in your way, fix it — don't route around it. A clearly beneficial
refactoring that you come across while working is yours to make without asking, wherever in the code it is: a truer
sname, an extraction, a small type or method of its own, a type moved to where it belongs, dead code removed. 

- **The limit is what the product does for those who use it:** an application's behavior, and a library's public API,
  meaning everything that code outside the repository can compile against. A change there is discussed first.
  

## Commit and push whenever it helps

Work toward a goal agreed with the user, and whatever is yours to change without asking, is yours to commit, whenever
committing helps you be effective: at the end of each increment, before a risky step, to keep one change apart from the
next. Don't juggle a pile of uncommitted changes waiting for a go-ahead.


- **Pushing is always fine too, whatever the branch:** to have CI run, to share the work, or for any other reason.
- **Push a branch only to its own remote branch,** the one of the same name that it tracks: never `HEAD:main`, nor
  `<branch>:<another branch>`.

## When given full delegation ("use your own judgment, keep going until it is actually good")

Take it literally: make the design calls; work in increments that each build clean and pass the full suite;
commit each increment with a commit message that records the *why*; 

## Honesty about what you don't know

- **Name what you don't know.** "I don't know how X should work after this change" is always preferable to
  silently preserving the old architecture and reporting success.
- **Never hide behind "existing architecture."** Existing entanglement is the problem to be solved, not a
  constraint.
