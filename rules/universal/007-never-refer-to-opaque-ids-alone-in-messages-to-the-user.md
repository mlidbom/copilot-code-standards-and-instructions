# Never refer to opaque ids alone in messages to the user

### In messages to the user:

No human can map ids to something they understand in a reasonable amount of time. Therefore:

Never refer to things by a surrogate ID alone. **Always** add a name or description.

This rule applies universally but the most common cases are:

- Compiler/analyzer warnings/errors
  - Never just CAXXX. Instead: CAXXX [The description] ....
- Numbered list sections in documents or work lists
  - Never just 1-9 or a-z. Always
    - Name the document or work list referred to rather than assume it is understood
    - Per mention: 1. [Section title/description]
