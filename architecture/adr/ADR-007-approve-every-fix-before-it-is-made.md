# ADR-007: Approve every fix before it is made

| Status | Date | Owner |
|---|---|---|
| Accepted | 27 Dec 2026 | Lanre Oluokun |

## Context

Fixes will be applied with Ansible, which can change every server at once.

## Decision

I approve, reject or accept each item first. Only approved items are fixed. A snapshot is taken before each fix.

## Why

A patch can break a service. I approve each fix so someone accountable decides what changes and when, with a rollback ready. It also keeps the result close to the specification I defined.

## Consequences

- Fixing is slower.
- Every change has a name and a date on it.
- A bad fix can be undone from the snapshot.

## Options rejected (draft, Lanre to confirm)

- Patch everything automatically: rejected, nobody would be accountable for a broken service.
