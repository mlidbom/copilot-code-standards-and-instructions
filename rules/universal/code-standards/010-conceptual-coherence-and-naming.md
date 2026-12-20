# Conceptual coherence come first: each type and member is one clear concept

Each type and member is one clear concept delegating everything that is not a central part of its responsibility to another
type or member.

## Naming

- **Avoid abbreviations.** Forenmame, not FN
- **Prefer standard term when they fit**
- **The flowing lambda variable in fluent code is `it`:** in English, the thing we are already talking about.
- **One word for each concept,** everywhere: the [ubiquitous language](007-ubiquitous-language.md).
- **Before choosing or changing a sname, read the skill `standard-snames-and-terms`,**
  `.claude-shared/skills/standard-snames-and-terms/SKILL.md`: the shapes and the standard terms, as before-and-after pairs
  from our own code.

## What the user means

- **"Clean", "simple" and "maintainable"** mean conceptual coherence, and extracting whenever it reads clearer: not fewer
  parts.
- **Coherence isn't traded against usage counts, performance, YAGNI, the size of the refactoring, convention or what the
  code does now.**