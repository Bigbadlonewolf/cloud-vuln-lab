# Executive risk report

**Lab simulation. Fake data only.** 29 December 2026. One page.

## Bottom line

Serious security findings in Nessus, our main scanner, fell from 190 to 0 in one day. Our second scanner, OpenVAS, still shows one High on payroll. It has no update, and I accepted it. No out-of-support server is running. No decision is waiting. The lab was deleted on 29 December, so these risks ended with it.

## Key numbers

| Measure | Before | Now | Target |
|---|---|---|---|
| Critical and High findings in Nessus, all servers | 190 | 0 | 0 |
| Flaws we tracked, confirmed fixed | 0 of 10 | 10 of 10 | 10 of 10 |
| Out-of-support servers running | 4 | 0 | 0 |
| Fixes done on time | | 20 of 20 | 100% |

Source: Nessus, with a login. OpenVAS still reports one High: [RA-002](../governance/RA-002_risk-acceptance_iexpress.md).

## Top risks at the end

| Risk | Rating | What we are doing |
|---|---|---|
| One password opens every server | Medium | Accepted. Ended when the lab was deleted |
| Scanners miss some weak settings | Medium | Settings were checked by hand. A regular check is on the roadmap |
| A flaw in a Windows tool on payroll has no update | Medium | Accepted. The second scanner rates it High |
| Payroll uses a self-signed certificate | Low | Not fixed. Ended when the lab was deleted |

Full list: [risk register](../governance/RISK-REGISTER.md).

## Decisions

| Decision | Made by | Date |
|---|---|---|
| Patch all servers, most dangerous flaws first | Lanre Oluokun | 28 Dec 2026 |
| Replace out-of-support servers. Do not accept the risk | Lanre Oluokun | 28 Dec 2026 |
| Move the database and file servers. Retire mail and web | Lanre Oluokun | 28 Dec 2026 |
| Accept one shared scan password until the lab is deleted | Lanre Oluokun | 28 Dec 2026 |
| Accept the payroll flaw that has no update, until the lab is deleted | Lanre Oluokun | 29 Dec 2026 |

## Lessons

1. A scan that cannot log in gives false comfort.
2. One scanner is not enough, for finding flaws or for ranking them. Our plan missed one flaw that attackers use because only the second scanner saw it.
3. Severity alone is a poor guide. Two flaws had the same score, 7.8. One had a 99.9% chance of being attacked in the next 30 days. The other had 0.5%.
