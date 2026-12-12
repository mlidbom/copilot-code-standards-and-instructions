# Documentation comments `///` comments

## Audience: Write for someone that does NOT know the context
Doc comments are written for those that do NOT already know what the thing is.
They Are written for someone that **Does NOT know the details of the abstraction in question**

The reader is not there for your clever caveats. They are there for "what is this thing. What does it promise"

## Use linking tags for every instance of a word that refers to something in our code

Link anything that refers to a symbol that can be referenced, with `<see cref="…"/>`, `<paramref name="…"/>`, `<typeparamref name="…"/>` etc. If the symbol is in a non-referenced assembly, fall back to `<c>…</c>`: don't leave it as just a word.

Why: 
- Each tag becomes a real link that the developer can follow to explore the code. This is invaluable to me.
- Renaming symbols using the MCP tools automatically renames every reference, making renaming incomparably easier

## Structure:

### `<summary>` — the newbie floor (the WHAT)

"What is this thing, to someone who has never heard of it, and what is it for." A handful of sentences at most for most types.

### `<remarks>` tags, only if the abstraction requires it to be undrestood, which should not be the case for a good abstraction
Why does this exist; why is it needed; what breaks without it.


## Do not write this in doc comments:
- **Reformulation of the signature of a member**. If that is all that seems fit to put in the comment. Remove the comment.
- 
## How to formulate
- **The explanation you'd give in chat IS how to formulate the comments.**

## Reasonably short lines
- A long single-line is hard to read — break it across lines with <br/> so that the formatting is good both in the code and when viewed in the IDE hover displays.

## Which symbols get a comment
- **For internal symbols**  document only if the functionality is not clear from the name and the signature. If it is the comment is just noise.
- - **For public symbols**  Always add a doc comment, but if the member is trivially obvious make the comment a very short single line.
