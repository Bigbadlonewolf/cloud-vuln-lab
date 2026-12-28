# ADR-001: Run the lab in Google Cloud

| Status | Date | Owner |
|---|---|---|
| Accepted | 27 Dec 2026 | Lanre Oluokun |

## Context

I already ran a vulnerability management program on VirtualBox at home. That showed the work on-site only.

## Decision

Run this lab in Google Cloud, in its own project.

## Why

Together, the two labs show I can do the same work on-site and in the cloud.

## Consequences

- Servers cost money while they run. They stop every night, and budget alerts are on.
- Access and network rules must be right, because the lab is hosted on a public cloud.

## Options rejected (draft, Lanre to confirm)

- VirtualBox again: rejected, it would repeat what I have already shown.
