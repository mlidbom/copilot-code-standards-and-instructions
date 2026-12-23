# Don't over-apply Law of Demeter
It is not a leak to expose a rich domain component that is truly a part of what something is.
A taskbar has, or is, a Window. Forwarding every method is obfuscation and duplication, not encapsulation.

# YAGNI cuts speculative behavior, not abstractions.
Extract as soon as it reads more clearly, reused or not; "needed only once" is no reason to inline.
