# Conceptual coherence and naming come first: each type and member is one clear concept, and its fname tells the truth

The user: "Implementation details are a distant, also-ran, in importance to me, while clear intuitive mental models are
the absolute world champion of importance." And: "without a great name, I need to go looking things up CONSTANTLY to be
sure what I'm looking at."

Each type and member is one clear concept, and its fname tells the truth about what it is: a value object holding a
user's registration details is `UserRegistrationData`, never `User`. Whether it is the right kind of type, a value or an
entity, is part of that.

## Naming

- **Understood where it is used, with no lookup:** by a reader who hasn't read its doc comment or its body. An fname that
  is true once you know what it does isn't enough: the user chose `SnapshotRoundTrip.DifferencesBetweenItAndItsCopy`
  over `DifferencesOf`, since with it "I don't need to read the doc comment to understand what in the world is meant by
  Of here."
- **As long as that takes.** "Do not fear typing." Brevity decides only between snames that are equally clear. The user
  hates code "that optimizes for characters typed and just loves variable names like a,b,c,d and ad-hoc abbreviations
  and acronyms": an abbreviation only where every reader certainly knows it.
- **Never shortened for a path limit:** not an sname, a namespace, a file's or a folder's name, an sproj's or a
  worktree's. A path that breaks something is a shortfall of the tooling:
  [tell the user](../006-tell-me-loudly-what-could-be-better.md), and work around it in a way that leaves the names
  alone. Such limits have had aigents shorten names until they no longer said what they were. The one exception is
  [a nested type's file](031-everything-in-its-place.md), whose name alone can pass what one file's name may hold.
- **A standard term the reader will understand in context** beats an invented one.
- **The flowing lambda variable in fluent code is `it`:** in English, the thing we are already talking about.
- **One word for each concept,** everywhere: the [ubiquitous language](007-ubiquitous-language.md).

## Renaming

The user considers renaming "the most important refactoring that exists": an fname that tells less than the truth misleads
everywhere it is read, and when a type's fname claims a concept the type isn't, the rename is often the whole design fix.
Rename when a truer fname occurs to you, however widely the sname is used. In review and design, raise naming first.

## What the user means

- **When he remarks on code** and isn't pointing at a bug, the odds are 90% or more that he means the concept: does the
  fname, or the abstraction, fit what it is used as? How the implementation works doesn't answer that. "If the name it is
  given is messed up given what it is used as, that does NOT mean it is OK — it means we have a fundamental modeling
  error to fix." Propose the rename or the new model, and let him choose.
- **"Clean", "simple" and "maintainable"** mean conceptual coherence, and extracting whenever it reads clearer: not fewer
  parts.
- **Coherence isn't traded against usage counts, performance, YAGNI, the size of the refactoring, convention or what the
  code does now.** Those decide how to reach the coherent model, not whether to: lead with the model, then say what it
  costs.
