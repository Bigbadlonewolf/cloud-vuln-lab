# ADR-004: Use one scan password on all servers

| Status | Date | Owner |
|---|---|---|
| Accepted | 26 Dec 2026 | Lanre Oluokun |

## Context

A scanner must log in to each server to see missing updates.

## Decision

Use one account, `scansvc`, with the same password on all five servers.

## Why

It makes scanning with a login easier. I did not want to enter a different username and password for each server.

## Consequences

- One leaked password opens all five servers.
- On the Linux servers, the account works only from the scanner subnet.
- The password leaked once, into an AI chat. It was not changed, because the lab is isolated and deleted this week.
- I would not do this in a real company. Each server would have its own password, changed on a schedule.

## Options rejected (draft, Lanre to confirm)

- A different password for each server: safer, but rejected for a four-day lab.
