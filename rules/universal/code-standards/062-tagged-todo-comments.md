# Tagged todo comments: record remaining work on code in a comment at that code

When you find something about a piece of code that should change, and you don't change it now, put a **tagged comment at
that code**: a bug you found, a duplication, a design that should change, a change that is decided but not yet made. A
mention in your summary alone gets lost. A comment at the code is seen by whoever reads or changes that code next, moves
with it when it's refactored, and is listed by the IDE.

## The tags

A tag is a word and a colon, at the start of the comment. The IDE's TODO patterns match tags case-insensitively and list
them in its TODO window (Rider: Settings > Editor > TODO; the patterns are in the user's own settings, which apply to every solution, and a
solution's `.DotSettings` may also contain patterns).

- `bug:` incorrect behavior, found and not fixed.
- `refactor:` design that should change: code that implements the same thing as other code, an fname that doesn't tell the
  whole truth, a responsibility in the wrong place.
- `todo:` anything that requires future action. Use it when no other tag fits.
- `todo:compze:` a workaround for something Compze should change. State the Compze change it waits for, and what to do here
  once it lands. See the rule "Compze is our code".
- `urgent:` a top-priority todo.
- `performance:` code that is slow enough to matter, with what was measured or observed.
- `hack:` code that works around a problem in a fragile way, such as reading another program's screen, typing into its
  terminal, or relying on an undocumented format or on timing.
- `wip:` an aspect of the code that is the way it is because of work in progress, and will or should change when the work
  is done.
- `review:` something strange or potentially problematic about the code.

- `rationale:violation-approved:` an exception to a rule that the user approved, written only on his approval.

The user's other tags, such as `review:rebuttal:` and `todo:docs:`, are the user's to use.

## Writing one

- Put it on the line before the code it concerns.
- Write it for someone who doesn't know the context. State what is wrong or must be done, and why, in the fproj's
  ubiquitous language. Name the other code involved, such as the duplicate.
- Write one item per comment. Indented lines that follow it are part of the same item.

```csharp
//refactor: This method is far too complex doing too many things.
```

## Working with them

- **Before changing a file, look at its tagged comments.** Resolving one along with the work is welcome. Delete the comment
  once it's resolved.
- **In the summary at the end of a task, list the tagged comments you added and those you resolved.**
- **To list them all, grep with the IDE's patterns,** such as
  `grep -rniE "(^|\W)(bug|todo|refactor|performance|urgent|review|wip|hack):" <source folder>`. It finds what the IDE
  finds, in every kind of file, including scripts and build files. It also finds tags inside string literals, which the
  IDE skips.
- **Put what spans many files, or isn't tied to any code, in the fproj's documents,** not in a comment.

See also the collaboration rule "The codebase must improve over time, never degrade", whose "anything you noticed was wrong
but didn't fix" this rule puts at the code, and [inline comments](061-inline-comments.md).
