# ADR-009: Replace out-of-support servers

| Status | Date | Owner |
|---|---|---|
| Accepted | 28 Dec 2026 | Lanre Oluokun |

Replaces [ADR-006](ADR-006-keep-debian-9-but-isolate-it.md).

## Context

File, mail and web run Debian 9. Database runs Debian 11. None of them gets security updates any more. The first suggestion was to accept the risk, because the lab is short and isolated.

## Decision

Leave no out-of-support server. Move the data to supported servers and shut the old ones down.

Scope, agreed 28 December 2026: move database and file to new Debian 13 servers. Retire mail and web without a replacement, because the lab is deleted the same day.

## Why

"We won't leave any out-of-support server. We migrate the data and shut down the server."

## Consequences

- The risk is removed, not just written down.
- It takes more time than accepting the risk.
- The old servers are patched first, because known flaws should not wait for a migration.
- The website needs more than a new server. Drupal 7 is out of support too.

## Options rejected (draft, Lanre to confirm)

- Accept the risk until the lab is deleted: rejected by Lanre. It leaves the problem in place.
