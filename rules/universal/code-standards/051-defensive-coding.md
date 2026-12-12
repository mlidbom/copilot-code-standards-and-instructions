# Don't code "defensively", hiding invalid states. Instead: assert that the state is valid so we fail early and loud
on bugs instead of ending up with corrupt state

**Guarantee correct state and assert it; do not check for corrupt states and work around
them.** A type's job is to keep itself valid and make invalid states impossible — not to defend against the many ways 
things might have gone wrong. When you reach for a check against a state that "shouldn't happen," the code should 
most likely throw an exception not hide the problem.

## Do not swallow exceptions

**Do not preemptively swallow exceptions.** Do not write a catch block "just in case" or "because the called
code might throw."


A broad catch (Exception, IOException etc) is only justified when both of these hold: (1) we have **empirical evidence** of
the specific exception in real usage *and* characterized it as non-bug.

**Why:** defensive catches turn bugs into silent data corruption. `try { ... } catch { return _defaultValue; }` makes
"we have a bug producing unexpected exceptions" invisible.

**Logging is not a substitute for not catching.** Logged-and-swallowed is still swallowed — the caller can't
tell it happened, the calling code that depends on the success path silently degrades.

**When in doubt, delete the catch.**
