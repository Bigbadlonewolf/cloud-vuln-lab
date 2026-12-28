# ADR-008: Scan without a login, then with one

| Status | Date | Owner |
|---|---|---|
| Accepted | 28 Dec 2026 | Lanre Oluokun |

## Context

A scan without a login shows what is visible from outside. A scan with a login also shows missing updates.

## Decision

Run each scanner twice, first without a login and then with one. Run one scanner at a time. Confirm the login worked before using the results.

## Why

[LANRE TO WRITE]

## Consequences

- Nessus found 0 of 10 planted flaws without a login and 9 of 10 with one.
- The first login scan failed because of a wrong password. The check caught it, and those results were not used.
- Four scans take longer than two.

## Options rejected (draft, Lanre to confirm)

- Scan only with a login: rejected, it would not show how much the login adds.
