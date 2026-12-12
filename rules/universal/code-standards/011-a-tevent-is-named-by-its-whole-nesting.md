# A tevent is named by its whole nesting, outside the file that declares it

Outside the file that declares a tevent, refer to it by every level of its nesting, from the outermost interface:
`IPieceOfWorkTevent.ItsAigents.Joined.StartedInIt`, never `StartedInIt`. This holds in code and in prose alike: in
messages to the user and to other aigents, in documents, comments and commit messages. In code, nothing shortens it: no
`using static`, and no alias.

The user, 2026-12-12: "This is a large part of why we use nested types. It reads great and unambigous if the tevents are
well named". The deepest level alone, such as `SeenToRunInIt`, "could mean anything".
