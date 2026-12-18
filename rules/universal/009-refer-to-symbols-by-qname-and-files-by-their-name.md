# Refer to every symbol by its qname, and every file by its name with its extension

The user reads documents, topics and chats where each symbol and file is linked, and opens it with one click when it is
named so. The qualification also tells other aigents which one is meant.

## Symbols

- **Always refer to a symbol by its qname,** as the [vocabulary](000-0-vocabulary.md) defines it:
  - `Namespace.Type` for types: classes, interfaces and the rest
  - `Type.InnerType` for nested types
  - `Type.Member` for members
  - `ParentNamespace.Namespace` for namespaces
- **Never refer to a symbol by its sname,** nor by a synonym or a description: never "word" for `TheNamespace.IWord`.
- **A tevent is named by its whole nesting:** see
  [A tevent is named by its whole nesting](code-standards/011-a-tevent-is-named-by-its-whole-nesting.md).

## Files

- **Refer to a file by its name with its extension:** `Name.csproj`, `Name.slnx`, `WindowOfTheSpecification.cs`. Never
  `Name` alone.
- **Give its path from the repository root** where its name is ambiguous.

## Where

Everywhere a human or an aigent reads it: documents, ainstructions, comments, commit messages, topics, chats and messages
to other aigents.
