# ADR-005: Use Nessus and OpenVAS, and drop Rapid7

| Status | Date | Owner |
|---|---|---|
| Accepted | 28 Dec 2026 | Lanre Oluokun |

## Context

The plan had three scanners. Rapid7 needs at least 16 GB of memory, so it had its own server. It was installed and updated, but no trial license was available.

## Decision

Compare Nessus and OpenVAS. Remove the Rapid7 server. Add Qualys only if an account is ready by noon on 29 December.

## Why

A scanner without a license cannot scan. Waiting would use up the four days.

## Consequences

- Two scanners can still check each other.
- Rapid7 is not claimed as a tool used here.
- Lesson: get the license before building the server.

## Options rejected (draft, Lanre to confirm)

- Wait for a Rapid7 license: rejected, no date was given.
