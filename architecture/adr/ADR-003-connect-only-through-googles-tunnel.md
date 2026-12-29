# ADR-003: Connect only through Google's tunnel

| Status | Date | Owner |
|---|---|---|
| Accepted | 27 Dec 2026 | Lanre Oluokun |

## Context

I need to reach the servers. An open login port on the internet gets attacked.

## Decision

Give no server an external address. Connect only through Google's Identity-Aware Proxy (IAP), with one named account.

## Why

Attackers scan the internet for open login ports all day. With the tunnel, no server has a public address, and Google checks who I am before I can reach anything. There is no open door to attack.

## Consequences

- Nothing in the lab can be reached from the internet.
- Scanner pages need a tunnel from my PC. This was slower to set up.
- If my Google account is taken over, the lab is too.

## Options rejected (draft, Lanre to confirm)

- External addresses with a firewall allow-list: rejected, it leaves login ports facing the internet.
