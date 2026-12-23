# Synchronization: use Compze.Threading, and stop when it doesn't fit

When Compze.Threading or Compze.Threading.Interprocess provides what is needed, use it instead of a raw `lock`, `Monitor`,
`Mutex`, or similar.

It provides the following, which the built-in primitives don't:

- **State that can't be accessed without its lock:** `IThreadShared<T>`, or an `IMonitor` around existing code.
- **Waiting for a condition, as one call with a predicate:** `UpdateWhen`, `ReadWhen` and `Await` on
  `IAwaitableThreadShared<T>`, with async versions that don't block a thread. Releasing an update lock notifies the waiters, so
  no notification can be forgotten.
- **The same API across processes:** `IMutex`, `IAwaitableMutex`, `IProcessShared<T>`.
- **Deadlock diagnostics:** acquiring a lock times out, and the exception contains both threads' stack traces.

Unlike the other standards, this one doesn't allow an exception marked for review: the
fix belongs in Compze, and that's the user's decision.
