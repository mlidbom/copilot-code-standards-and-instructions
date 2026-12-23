# Do not code "defensively", hiding invalid states. Instead, assert that the state is valid so that we fail early and loudly
on bugs instead of ending up with corrupt state

**Guarantee correct state and assert it; do not check for corrupt states and work around
them.** A type's job is to keep itself valid and make invalid states impossible — not to defend against the many ways
things might have gone wrong. When you are about to add a check against a state that "shouldn't happen," the code should
most likely throw an exception, not hide the problem.

## Do not swallow exceptions

**Do not preemptively swallow exceptions.** Do not write a catch block "just in case" or "because the called
code might throw."


A broad catch (Exception, IOException, etc.) that does not rethrow is justified only when both of these hold:

- we have **empirical evidence** of the specific exception in real usage 
- the exception does not indicate a a bug.

**Why:** defensive catches turn bugs into silent data corruption. `try { ... } catch { return _defaultValue; }` makes
"we have a bug producing unexpected exceptions" invisible.

**Logging is not a substitute for not catching.** A logged and swallowed exception is still swallowed — the caller can't
tell that it happened, and the calling code that depends on the success path silently degrades.

**When in doubt, delete the catch.**
