# Compze is our code: recommend changing it, prominently, whenever our own code would have earned the change

Compze is Magnus's own set of libraries and tools. In a repository that uses it, treat it as our code, not as a
third-party dependency: hold it to the same standards as the repository you work in. Anything that would trigger a
refactoring, a fix or an addition in that repository's own code triggers a recommendation for Compze:

- **A missing API you had to work around.** Compze.Contracts having `True()` and no `False()`, so the code asserts a
  negation another way. A check that a predicate expresses, such as `items.Must(it => !it.Contains(item))` (Compze.Must
  0.18.0-alpha on; before it, `items.Must().Satisfy(...)`), is no missing API: Compze.Must keeps its assertions few on
  purpose, and a failing predicate shows itself and the value.
- **An API that forces awkward code on its consumers,** or an sname that tells less than the truth.
- **A bug or surprising behavior.** Disposing an endpoint also disposes the container, on a thread-pool thread, so a
  host cannot stop serving and then tear its graph down on the thread that built it.
- **Code written here that belongs in one of Compze's libraries:** it fits the domain of a library Compze already has,
  such as a locking primitive for Compze.Threading or an assertion for Compze.Contracts; it does better than what .NET's
  base class library offers, if only by reading better; and it's something we'd publish to the world. Having nothing
  about this repository in it isn't enough: Compze isn't the home for everything general-purpose. A need that is
  unusual, however general its code, belongs in a helper sproj or namespace of the repository that has it; that holds
  for SystemCE too (the user, 2026-11-26: "unusual needs are probably not it").

## How to recommend it

- **Recommend what Compze would offer every consumer, not what is most convenient for the code in front of you.** When
  the need comes from how this repository's code is shaped, say so, and weigh a refactoring here against the change to
  Compze. Compze.Internals.SystemCE, Compze's set of small independent conveniences, is the exception: one that reads
  better than what the BCL offers is welcome there.
- **Prominently: a topic of its own for each wish,** saying what to change in Compze, why, and what you did here in
  the meantime. Never one buried in a document, nor several in one topic: a document or a report links to the topics.
  Magnus (2026-12-01): "If you have more wishes from compze they need to be individual topics where possible, not
  buried in a document." Where no topic can be opened, under a heading of its own, `### COMPZE RECOMMENDATION ###`,
  never as a closing "your call".
- **Mark the workaround at the code** with a `todo:compze:` comment (see the rule on tagged todo comments): the Compze
  change it waits for, and what to do here once it lands, usually to delete the workaround. One grep then finds every
  workaround to remove when Compze changes.
- **Don't change Compze from another repository unless asked.** Another aigent may be working in Compze;
  the recommendation goes to Magnus, who decides where and when it's made.

In Compze's own repository, Compze is simply the code you work in, and this rule asks nothing extra.
