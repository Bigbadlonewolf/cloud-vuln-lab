# Plan of action and milestones (POA&M)

**Lab simulation.** Updated 28 December 2026. This lists approved work and what became of it. **Nothing approved is unfinished.**

| ID | Weakness | Server | Action | Deadline by policy | Planned | Status |
|---|---|---|---|---|---|---|
| P-01 | Missing Windows, .NET and Defender updates, Flash | payroll | Install all updates | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-02 | Samba fix not confirmed | file | OpenVAS scan with login | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-03 | Redis has no password | database | Set a password | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-04 | Weak encryption on Windows services | payroll | Turn off 3DES, TLS 1.0 and 1.1 | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-05 | Out-of-support system | database | Move data to a supported server | 4 Jan 2027 | 28 Dec 2026 | Done. Old server is off |
| P-06 | Out-of-support systems | file, mail, web | Move file data. Retire mail and web | 27 Jan 2027 | 28 Dec 2026 | Done. Old servers are off |
| P-07 | Open file share | file | Require a login | 27 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-08 | Weak MariaDB password, no encryption | database | New password, require encryption | 27 Jan 2027 | 28 Dec 2026 | Done. Checked on the server. Neither scanner tests for it |
| P-09 | SMBv1, no signing, no NLA, open share | payroll | Change settings | 27 Jan 2027 | 28 Dec 2026 | Done. Checked on the server, confirmed in part by Nessus |
| P-10 | TLS 1.0, status page, SMB signing | web, file | Change settings | 27 Jan 2027 | 28 Dec 2026 | Done, confirmed |
| P-11 | Open relay, unencrypted mail login | mail | Change settings | 28 Mar 2027 | 28 Dec 2026 | Done. Checked on the server, which is now off |
| P-12 | Two possible false positives | mail, database | Check, then close or fix | 27 Jan 2027 | 29 Dec 2026 | Closed by Lanre, 28 Dec 2026 |
| P-13 | CVE-2013-3900, missed by the first plan | payroll | Turn on strict signature checking | 4 Jan 2027 | 28 Dec 2026 | Done, confirmed |

Deadlines come from the [fix plan](../reports/FIX-PLAN.md).
