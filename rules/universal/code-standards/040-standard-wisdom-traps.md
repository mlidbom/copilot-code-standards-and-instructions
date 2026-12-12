# Don't over-apply Law of Demeter
Exposing a rich domain component, that is truly a part of what something is, is not a leak.
A taskbar has, or is, a Window. Forwarding every method is obfuscation and duplication, not encapsulation.

# YAGNI cuts speculative behavior — not abstractions.
Extract the moment it reads clearer, reused or not — "needed only once" is no reason to inline.