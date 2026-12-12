# DDD: Ubiquitous language — the same word for a concept everywhere a human reads it

Each concept has exactly one term, and that term is used everywhere a human reads about it: type and member snames,
comments, documentation, commit messages, test and specification snames, and the text users see, in throwaway lab code
too. Every time different words are used for the same thing, the reader must do mental mapping and translation. So two
words for one concept is a modeling question, not one of style, and a rename applies everywhere, user-facing text
included.

It covers the whole development process, not just the code. The terms for how we work are in
[the vocabulary](../000-0-vocabulary.md). A term used in a way apt to make it ambiguous gets fixed there.

## A word already in use is no collision

Only the qualified whole, such as an fname, has to mean one thing. A word is read with what qualifies it, as the `Importing` namespace
and an `Import` action are, or a build server and a card server. A word that snames, keywords or other terms already use, in the code, the
language or its frameworks, is no reason to avoid it, nor to rename either. The user: "Words do not need to be
absolutely distinct without context."

## Every surface presents the model as is without distortion

The language is more than just words, it is the mental model of a domain. What the model says about a concept, such as
what it belongs to, how many of it there can be and what state it is in, is said the same way by everything a human or
a saigent meets it through: the UI, a command line's output, a tool's description, a log line. Every surface reads it
from the model. None works it out for itself from something else, such as the folder a process happens to run in.

- **Surfaces present the model, a part of it or all of it, and never distort it.**
- **If this causes bad surfaces, this is a sign that the model needs to change, not that the surfaces should lie about
  the model.**
