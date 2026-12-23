# Inline `//` comments:

* Most lines with inline comments should be refactored to follow these code standards rather than require a comment to explain them. Try that first.
* Put inline comments at the end of the line they explain, or on the line before the line/section they describe.

* Use the fproj's [ubiquitous language](007-ubiquitous-language.md) (DDD): use the same word the code uses for a concept, never a synonym. A comment beside a `preview` that calls it a "tile" is the exact defect 007 forbids.
* Never put // comments on members. Use doc comments for members so that they can use linking tags and appear on hover of references in the IDE.
