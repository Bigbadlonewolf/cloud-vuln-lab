# Plan of action and milestones (POA&M)

**Lab simulation.** Updated 28 December 2026. This lists work that is approved but not finished.

| ID | Weakness | Server | Action | Deadline by policy | Planned | Status |
|---|---|---|---|---|---|---|
| P-01 | Missing Windows, .NET and Defender updates, Flash | payroll | Install all updates | 4 Jan 2027 | 28 Dec 2026 | Running |
| P-02 | Samba fix not confirmed | file | OpenVAS scan with login | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-03 | Redis has no password | database | Set a password | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-04 | Weak encryption on Windows services | payroll | Turn off 3DES, TLS 1.0 and 1.1 | 4 Jan 2027 | After P-01 | Open |
| P-05 | Out-of-support system | database | Move data to a supported server | 4 Jan 2027 | 30 Dec 2026 | Open |
| P-06 | Out-of-support systems | file, mail, web | Move data to supported servers | 27 Jan 2027 | 30 Dec 2026 | Open |
| P-07 | Open file share | file | Require a login | 27 Jan 2027 | 28 Dec 2026 | Done, scan to confirm |
| P-08 | Weak MariaDB password, no encryption | database | New password, require encryption | 27 Jan 2027 | 28 Dec 2026 | Done, scan to confirm |
| P-09 | SMBv1, no signing, no NLA, open share | payroll | Change settings | 27 Jan 2027 | After P-01 | Open |
| P-10 | TLS 1.0, status page, SMB signing | web, file | Change settings | 27 Jan 2027 | 28 Dec 2026 | Done, scan to confirm |
| P-11 | Open relay, unencrypted mail login | mail | Change settings | 28 Mar 2027 | 28 Dec 2026 | Done, scan to confirm |
| P-12 | Two possible false positives | mail, database | Check, then close or fix | 27 Jan 2027 | 29 Dec 2026 | Closed by Lanre, 28 Dec 2026 |

Deadlines come from the [fix plan](../reports/FIX-PLAN.md).
