# Product requirements

**Lab simulation. Fake data only.**

| Owner | Version | Date |
|---|---|---|
| Lanre Oluokun | 1.0 | 28 Dec 2026 |

## The problem

Security teams trust their scan reports. But a scanner can miss a flaw, fail to log in, or flag something already fixed. Without an answer key, nobody can tell.

## What this project does

It builds servers with flaws we already know about. It scans them, compares the results with the known list, fixes what is approved, and scans again.

## Who it is for

| Reader | What they need |
|---|---|
| Vulnerability manager | Which scanner found what, and what it missed |
| System owner | A short list of fixes, in order |
| Risk owner | What stays open, and why |
| Executive | The risk in one page |

## Must have

| # | Requirement | Status |
|---|---|---|
| 1 | No server has an external address | Met |
| 2 | Weak servers cannot reach the internet, the scanners or each other | Met, tested |
| 3 | Isolation is proved before any weak software goes in | Met |
| 4 | Every server has at least two known flaws | Met |
| 5 | The list of planted flaws is approved before scanning | Met |
| 6 | Each scanner runs without a login, then with one | Met. OpenVAS without a login was stopped at 99% |
| 7 | Every planted flaw is marked found or missed, for each scanner | Met |
| 8 | Findings are ranked by CVSS, EPSS, the CISA KEV list and how important the server is | Met. One flaw was missed at first |
| 9 | Nothing is fixed without approval | Met |
| 10 | A snapshot is taken before each fix, so it can be undone | Met, except the last setting on payroll. It used the snapshot from an hour before |
| 11 | A fix counts only after a new scan confirms it | Met. Three settings that no scanner tests were checked on the server |
| 12 | The lab is deleted at the end, with proof | Met, 29 December 2026 |

## Fix deadlines

| Priority | Fix within |
|---|---|
| P1 | 7 days |
| P2 | 30 days |
| P3 | 90 days |
| P4 | 180 days |

## How success is measured

- Planted flaws found, out of 10, for each scanner.
- Planted flaws found without a login, compared with a login.
- False positives, each with proof.
- Time from approval to confirmed fix.
- Share of fixes done on time.

Results: [RESULTS.md](reports/RESULTS.md).

## Limits

- **Time:** 28 to 31 December 2026, 6:00 a.m. to 4:00 p.m.
- **Cost:** alerts at $25, $45 and $50 a month. Alerts do not stop spending.
- **Data:** fake only.

## Not included

- Attacking the servers. No exploit code is written or run.
- Real company systems.
- Running the lab after this week.
