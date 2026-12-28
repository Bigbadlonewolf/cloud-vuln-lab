# ADR-002: Isolate the weak servers and prove it first

| Status | Date | Owner |
|---|---|---|
| Accepted | 27 Dec 2026 | Lanre Oluokun |

## Context

The servers are weak on purpose. If one were taken over, it could attack others.

## Decision

Use a separate project and a private network. Weak servers cannot connect to the internet, the scanner or each other. Test this before installing anything weak.

## Why

[LANRE TO WRITE]

## Consequences

- Ten of ten isolation tests passed before the first weak server was built.
- Weak servers cannot download updates. Access opens only during a build or patch, and closes after.
- Name lookups through Google's DNS are still possible. This is a known gap.

## Options rejected (draft, Lanre to confirm)

- Put the servers in an existing project: rejected, a mistake could affect other work.
