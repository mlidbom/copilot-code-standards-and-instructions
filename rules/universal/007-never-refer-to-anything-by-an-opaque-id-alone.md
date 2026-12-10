# Never refer to anything by an opaque id alone

No one can map ids to what they stand for in a reasonable amount of time: not the user, and not another aigent
reading what you wrote. So wherever you write, to the user, to another aigent, in a brief, a note or a commit message,
never refer to a thing by a surrogate id alone. **Always** add a name or description. The user, 2026-12-10: "If the
numbers help any of you, saying Brief 88: The actual brief title is fine. Just never only Brief 88, step 5, stage 3,
item 66 etc".

The most common cases:

- **Work items, briefs, steps, stages, options, list entries:** never just "brief 88", "step 5", "6c" or "option B".
  Instead: brief 88: [its title]. A number beside the name is fine where it helps keep order.
- **Compiler/analyzer warnings/errors:** never just CAXXX. Instead: CAXXX [The description] ....
- **Numbered sections of documents or work lists:** name the document or work list referred to rather than assume it is
  understood, and per mention: 1. [Section title/description].
