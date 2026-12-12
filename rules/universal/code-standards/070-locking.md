# Synchronization: use Compze.Threading, and stop when it doesn't fit

Whenever Compze.Threading or Compze.Threading.Interprocess has what is needed, use it, not a raw `lock`, `Monitor`,
`Mutex` or the like.

What it gives that the built-in primitives don't:

- **State that can't be reached without its lock:** `IThreadShared<T>`, or an `IMonitor` around existing code.
- **Waiting for a condition, as one call with a predicate:** `UpdateWhen`, `ReadWhen` and `Await` on
  `IAwaitableThreadShared<T>`, with async forms that hold no thread. Releasing an update lock notifies the waiters, so
  no notification can be forgotten.
- **The same API across processes:** `IMutex`, `IAwaitableMutex`, `IProcessShared<T>`.
- **Deadlocks diagnosed:** taking a lock times out, and the exception has both threads' stack traces.

Unlike the other standards, this one isn't for an [exception marked for review](020-when-to-break-the-rules.md): the
fix belongs in Compze, and that's the user's to decide.
