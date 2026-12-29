# RA-002: Risk acceptance, IExpress flaw on payroll

**Lab simulation. Accepted. Ended on 29 December 2026, when the lab was deleted.**

| | |
|---|---|
| Risk | R-13 in the [risk register](RISK-REGISTER.md) |
| What is accepted | CVE-2018-0598 in IExpress, a tool built into Windows. CVSS 7.8. Found by OpenVAS only |
| What could happen | Someone opens a self-extracting file from a folder that also holds a harmful file, and the harmful file runs |
| Reason | There is no update to install, the data is fake, and the server is about to be deleted |

## Conditions

1. Payroll stays isolated, with no external address.
2. The data is fake.
3. The lab is deleted, planned for 29 December 2026.

## In a real company

Staff would not run self-extracting files from shared folders, and the tool would be blocked where nobody needs it. The risk would be reviewed on a set date.

## Decision

| | |
|---|---|
| Accepted by | Lanre Oluokun |
| Role | Risk owner |
| Date | 29 December 2026 |
| Expires | When the lab is deleted, and no later than 31 December 2026 |
