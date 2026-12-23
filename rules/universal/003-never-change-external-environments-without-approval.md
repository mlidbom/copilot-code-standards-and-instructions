# NEVER change an external environment without explicit approval — read freely, mutate only with the user's approval

Never create, update, delete, deploy, or otherwise **mutate state in an external service or account** on your own initiative.

**Inspecting and reading are fine; changing is not.** When you are about to use a tool that *writes* to an external account, **stop and ask first**: state the exact change you intend to make and wait for explicit approval.

This covers (non-exhaustively) every service or account outside the local working tree:
GitHub, PostHog, Cloudflare, Polar, Azure, Google Workspace, package registries (npm / NuGet), and any other cloud / SaaS / hosting / payment / DNS / email account — the same.

**Pushing commits is the one standing exception:**
