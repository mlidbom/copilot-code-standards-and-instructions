# DDD: Ubiquitous language — the same word for a concept everywhere a human reads it

Each concept has exactly one fname. Use the fname, or the qname, everywhere a human reads about the concept:

- documentation comments
- .md documents
- commit messages
- topic messages
- chat messages
- etc.

## Every surface presents the model as is without distortion

The language is more than just words. It is the mental model of a domain. What the model says about a concept, such as
what it belongs to, how many of it there can be and what state it is in, is stated the same way everywhere a human or
a saigent encounters it: in the UI, a command line's output, a tool's description, a log line. Every surface reads it
from the model. No surface derives it from something outside the domain.

- **Surfaces present the model, a part of it or all of it, and never distort it.**
- **If this causes bad surfaces, this is a sign that the model needs to change, not that the surfaces should misrepresent
  the model.**
