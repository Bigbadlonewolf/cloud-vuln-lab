# Work list: 429 findings, 51 tickets

**Lab simulation.** Built on 30 December 2026 from the saved scans, after the lab was deleted. It shows the work as it stood on 28 December, before any fixes, so every ticket says open. For what was fixed, see the [results](../reports/RESULTS.md).

| File | For | What it holds |
|---|---|---|
| [Live page](https://bigbadlonewolf.github.io/cloud-vuln-lab/worklist/views.html) | Everyone | One page with three tabs: executive, system owner, analyst. The file is [views.html](views.html) |
| [tickets.csv](tickets.csv) | System owners | One ticket per server and fix, with owner, deadline and reason |
| [review.csv](review.csv) | Analyst | Five findings that no grouping rule covered |
| [findings.csv](findings.csv) | Analyst | All 429 findings, each with its ticket number |
| [exceptions.csv](exceptions.csv) | Risk owner | The two accepted risks and when they ended |

## How it was made

[vmtriage](https://github.com/Bigbadlonewolf/vuln-mgmt-lab/tree/main/tools) ranked Nessus scan 02 and OpenVAS scan 04 together, then grouped them. KEV and EPSS values come from [threat-data.csv](../data/threat-data.csv). All 429 tiers and scores match the [earlier ranking](../data/2026-12-28_ranked-both-scanners.csv).

The 17 urgent tickets cover every P1 item in the [fix plan](../reports/FIX-PLAN.md). The plan has fewer items because one item can cover several servers, and it left low-risk work for later.

## Limits

- Two scanners often report the same flaw, so some findings are counted twice.
- Payroll and database are marked High importance. That moves their findings up one level.
- The grouping rules were written after seeing these scans. New scans may send more findings to review.
- A weak setting that neither scanner reports has no ticket. The weak MariaDB password is one.
- The 190 to 0 count is Nessus only. OpenVAS still showed one High, which was [accepted](../governance/RA-002_risk-acceptance_iexpress.md).
