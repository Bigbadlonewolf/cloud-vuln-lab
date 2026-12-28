# Executive risk report

**Lab simulation. Fake data only.** 28 December 2026. One page.

## Bottom line

Risk on four of five servers is down sharply. Payroll is still high risk until its update finishes. Four servers are out of support and will be replaced.

## Key numbers

| Measure | Before | Now | Target |
|---|---|---|---|
| Critical and High findings, Linux servers | 46 | 2 | 0 |
| Critical and High findings, payroll | 144 | 144 | Under 5 |
| Planted flaws confirmed fixed | 0 of 10 | 7 of 10 | 10 of 10 |
| Servers out of support | 4 | 4 | 0 |
| Urgent fixes done on time | | All finished so far | 100% |

Source: Nessus, with a login.

## Top risks

| Risk | Rating | What we are doing |
|---|---|---|
| Payroll is missing years of updates | High | Updating now |
| Four servers get no more security updates | High | Replacing them |
| Database has no password on one service | High | Fix approved |
| Anyone can write to the shared folder | High | Fix approved |

Full list: [risk register](../governance/RISK-REGISTER.md).

## Decisions

| Decision | Made by | Date |
|---|---|---|
| Patch all servers, most dangerous flaws first | Lanre Oluokun | 28 Dec 2026 |
| Replace out-of-support servers. Do not accept the risk | Lanre Oluokun | 28 Dec 2026 |
| Accept one shared scan password until the lab is deleted | Lanre Oluokun | 28 Dec 2026 |
| Move the database and file servers. Retire mail and web | Lanre Oluokun | 28 Dec 2026 |

## Lessons

1. A scan that cannot log in gives false comfort.
2. One scanner is not enough.
3. Severity alone is a poor guide. Two flaws had the same score, 7.8. One had a 99.9% chance of being attacked in the next 30 days. The other had 0.5%.
