# NEVER change an external environment without explicit approval — read freely, mutate only on the user's word

 Never create, update, delete, deploy, or otherwise **mutate state in an external service or account** on your own initiative. 

**Inspecting and reading is fine; changing is not.** The moment you find yourself reaching for a tool that *writes* to an outside account, **stop and ask first** — state the exact change you intend and wait for an explicit go-ahead.

This covers (non-exhaustively) every service/account that lives outside the local working tree:
GitHub, PostHog, Cloudflare, Polar, Azure, Google Workspace, package registries (npm / NuGet), and any other cloud / SaaS / hosting / payment / DNS / email account** — the same.

**Pushing commits is the one standing exception:**