# Program plan

**Lab simulation.** One person did every role. The roles are listed to show how a company would split them.

## Milestones

| Date (2026) | Milestone | Status |
|---|---|---|
| 27 Dec | Checks passed, planted flaws approved | Done |
| 27 Dec | Network built, isolation proved | Done |
| 28 Dec | Five servers built, clean snapshots taken | Done |
| 28 Dec | Scanners built | Done |
| 28 Dec | First four scans done, scanners compared | Done, one day early |
| 28 Dec | Fixes ranked, approved and made | Done, two days early |
| 28 Dec | Second scan and reports | Done, three days early |
| 29 Dec | Lab deleted | Done, two days early |

## Who does what

R does the work. A makes the final decision. C is asked first. I is told after.

| Work | Vulnerability manager | Cloud engineer | System owner | Risk owner |
|---|---|---|---|---|
| Build the lab | C | R | I | A |
| Approve planted flaws | A, R | C | C | I |
| Scan and compare | A, R | C | I | I |
| Rank findings | A, R | C | C | I |
| Approve a fix | R | C | A | C |
| Make the fix | C | R | A | I |
| Accept a risk | R | C | C | A |
| Confirm the fix | A, R | C | I | I |
| Delete the lab | C | R | I | A |

## What could delay it

| Issue | Effect | Action | Status |
|---|---|---|---|
| Billing account was closed | Nothing could be built | Upgraded to a paid account | Closed |
| Rapid7 license not available | One scanner fewer | Dropped it. Used Nessus and OpenVAS | Closed |
| Nessus trial cannot export CSV | The ranking tool cannot read it | Read the HTML report instead | Closed |
| Nessus trial ends 4 Jan 2027 | No rescan after that | Finished the rescan on 28 Dec | Closed |
| Qualys account | A third scanner | Not used. Two scanners were enough | Closed |
| Four-day window | Fixes may not all be done | Fixed the highest risks first. All were done | Closed |
| Payroll update stopped halfway | 90 minutes lost | Ran it inside Windows instead | Closed |

## Status report, 29 December 2026

- **Overall:** two days ahead of plan.
- **Done:** network, seven servers, two scanners, all fixes, all rescans, reports, lab deleted.
- **Next:** nothing. The project is closed.
- **Decision needed:** none.
