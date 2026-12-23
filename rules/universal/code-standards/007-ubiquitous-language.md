# DDD: Ubiquitous language — the same word for a concept everywhere a human reads it

Each concept has exactly one fname, and it,or the qname, is used everywhere a human reads about it:

- documentation comments, 
- .md documents
- commit messages
- topic messages
- chat messages
- etc.

## Every surface presents the model as is without distortion

The language is more than just words, it is the mental model of a domain. What the model says about a concept, such as
what it belongs to, how many of it there can be and what state it is in, is said the same way by everything a human or
a saigent meets it through: the UI, a command line's output, a tool's description, a log line. Every surface reads it
from the model. None works it out for itself from something outside the domain.

- **Surfaces present the model, a part of it or all of it, and never distort it.**
- **If this causes bad surfaces, this is a sign that the model needs to change, not that the surfaces should lie about
  the model.**
