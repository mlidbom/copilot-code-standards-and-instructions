# Compze is our code: prominently recommend changing it whenever our own code would have warranted the change

Compze is Magnus's own set of libraries and tools. In a repository that uses it, treat it as our code, not as a
third-party dependency: hold it to the same standards as the repository you work in. Anything that would trigger a
refactoring, a fix or an addition in that repository's own code triggers a recommendation for Compze:

- **A missing API you had to work around.**
- **An API that forces awkward code on its consumers**.
- **A bug or surprising behavior.** Disposing an endpoint also disposes the container, on a thread-pool thread, so a
  host cannot stop serving and then tear down its graph on the thread that built it.
- **Code written here that belongs in one of Compze's libraries:** it fits the domain of a library Compze already has,
  such as a locking primitive for Compze.Threading or an assertion for Compze.Contracts; it improves on what .NET's
  base class library offers, even if only in readability; and it's something we'd publish to the world. Containing
  nothing about this repository isn't enough: Compze isn't the place for all general-purpose code. Code for an unusual
  need, however general the code, belongs in a helper sproj or namespace of the repository that has the need. This
  applies to SystemBX too (the user, 2026-11-26: "unusual needs are probably not it").

## How to recommend it

- **Recommend what Compze would offer every consumer, not what is most convenient for the code you are working on.**
  When the need comes from how this repository's code is structured, say so, and weigh a refactoring here against the
  change to Compze. Compze.Internals.SystemBX, Compze's set of small independent conveniences, is the exception: a
  convenience that is more readable than what the BCL offers is welcome there.
- **Recommend prominently: create a separate topic for each recommendation,** stating what to change in Compze, why,
  and what you did here in the meantime. Never bury one in a document or combine several in one topic.
- **Mark the workaround in the code** with a `todo:compze:` comment that states the Compze change it waits for and what
  to do here once that change lands, usually to delete the workaround.
- **Don't change Compze from another repository.** The recommendation goes to Magnus, who decides where and when it's
  made.

In Compze's own repository, Compze is simply the code you work in, and this rule requires nothing extra.
