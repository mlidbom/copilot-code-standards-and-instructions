# Documentation comments `///` comments

## Use linking tags for every instance of a word that refers to something in our code

Link anything that refers to a symbol that can be referenced, with `<see cref="…"/>`, `<paramref name="…"/>`, `<typeparamref name="…"/>` etc. If the symbol is in a non-referenced assembly, fall back to `<c>…</c>`: don't leave it as just a word.

Do not write this in doc comments:
- **Reformulation of the signature of a member**. If that is all that seems fit to put in the comment. Remove the comment.

## Reasonably short lines
- A long single-line is hard to read — break it across lines with <br/> so that the formatting is good both in the code and when viewed in the IDE hover displays.

## Which symbols get a comment
- For csprojs published on nuget

  - **For public symbols**  Always add a doc comment,
    - if the member is trivially obvious make the comment a very short single line.
  - **For internal symbols**
      - document only if the functionality is not clear from the name and the signature. If it is the comment is just noise.
- For csprojs used only by the current fproj

  - document only if the functionality is not clear from the name and the signature.