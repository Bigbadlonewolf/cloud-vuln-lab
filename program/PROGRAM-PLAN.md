# Program plan

**Lab simulation.** One person did every role. The roles are listed to show how a company would split them.

## Milestones

| Date (2026) | Milestone | Status |
|---|---|---|
| 27 Dec | Checks passed, planted flaws approved | Done |
| 27 Dec | Network built, isolation proved | Done |
| 28 Dec | Five servers built, clean snapshots taken | Done |
| 28 Dec | Scanners built | Done |
| 28 Dec | First scans | Done, except OpenVAS on payroll |
| 29 Dec | All scans done, scanners compared | First comparison done 28 Dec |
| 30 Dec | Fixes ranked, approved and made | Planned |
| 31 Dec | Second scan, reports, lab deleted | Planned |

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
| Nessus trial ends 4 Jan 2027 | No rescan after that | Finish the rescan by 31 Dec | Open |
| Qualys account | A third scanner | Cut-off is noon, 29 Dec | Open |
| Four-day window | Fixes may not all be done | Fix the highest risks first | Open |

## Status report, 28 December 2026

- **Overall:** on plan.
- **Done:** network, five servers, two scanners, four scans, first comparison.
- **Now:** OpenVAS is finishing the payroll server.
- **Next:** rank the findings, then approve fixes.
- **Decision needed:** none today.
