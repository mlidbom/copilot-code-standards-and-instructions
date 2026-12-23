# Documentation comments (`///`)

## Use linking tags for every instance of a word that refers to something in our code

Link anything that refers to a symbol that can be referenced, with `<see cref="…"/>`, `<paramref name="…"/>`, `<typeparamref name="…"/>` etc. If the symbol is in a non-referenced assembly, fall back to `<c>…</c>`: do not leave it as just a word.

Do not write this in doc comments:
- **Restatement of a member's signature**. If that is all that seems fit to put in the comment, remove the comment.

## Reasonably short lines
- A long single line is hard to read. Break it across lines with <br/> so that the formatting is good both in the code and in the IDE hover displays.

## Which symbols get a comment
- For csprojs published on NuGet

  - **For public symbols** Always add a doc comment.
    - If the member is trivially obvious, make the comment a very short single line.
  - **For internal symbols**
      - Document only if the functionality is not clear from the name and the signature. If it is, the comment is just noise.
- For csprojs used only by the current fproj

  - Document only if the functionality is not clear from the name and the signature.
