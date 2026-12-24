# Never refer to anything by an opaque id alone

No one can map ids to what they stand for in a reasonable amount of time: not the user, and not another aigent
reading what you wrote. Wherever you write, whether to the user, to another aigent, or in a brief, a note or a commit
message, never refer to a thing by a surrogate id alone. **Always** add a name or description.

The most common cases:

- Refer to every aigent as `[@name](aigent:<id>)`. Write `@name` in topics’ `post` or Peers’ `send_to_peer`, and use `cloyt-command aigents link <name-or-id>` to print the link anywhere else.
- In all prose, including messages, briefs, documents and commit messages, make **every reference to a specific
  pow or topic** a Markdown link. Use its full id and the exact pow name or topic title at the time of writing. Keep the
  written label after a rename. Pass ids alone where commands and tools take ids.
  - Pow `[postponed-usage-notices](pow:d14dd6dd51420d00058daea7eba1c8c8)`
  - Topic `[Pow links in chat and topics](cloyt:topic?id=bf228bcbf99948799f88e1a01db885ee)`
  - For a specific entry, keep its number in the target, as in
    `[Pow links in chat and topics](cloyt:topic?id=bf228bcbf99948799f88e1a01db885ee&entry=3)`.
- **Work items, briefs, steps, stages, options, list entries:** never write only "brief 88", "step 5", "6c" or "option B".
  Instead: brief 88: [its title]. A number beside the name is fine where it helps keep order.
- **Compiler/analyzer warnings/errors:** never write only CAXXX. Instead: CAXXX [The description] ....
- **Numbered sections of documents or work lists:** name the document or work list instead of assuming that it is
  understood, and for each mention, write: 1. [Section title/description].
