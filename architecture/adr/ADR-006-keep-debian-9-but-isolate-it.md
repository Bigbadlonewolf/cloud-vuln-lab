# ADR-006: Keep Debian 9, but isolate it

| Status | Date | Owner |
|---|---|---|
| Replaced by [ADR-009](ADR-009-replace-out-of-support-servers.md) | 27 Dec 2026 | Lanre Oluokun |

## Context

Mail, web and file use Debian 9, which no longer gets security updates. The approved flaws exist in its own packages.

## Decision

Keep Debian 9 on those three servers and isolate them. If access is a must, go through a secure server, with approval.

## Why

Out-of-support servers should be isolated. Access to them should be approved and go through a secure server.

## Consequences

- The lab shows a common real problem: old systems that cannot simply be replaced.
- The servers will still be unsupported after they are patched. That risk needs a signed acceptance.
- Nessus did not report that Debian 9 is out of support.

## Options rejected (draft, Lanre to confirm)

- Use a newer Debian: rejected, the approved flaws are not in its packages.
