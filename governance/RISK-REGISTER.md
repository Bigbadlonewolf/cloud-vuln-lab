# Risk register

**Lab simulation.** Updated 29 December 2026. **The lab is deleted, so every risk below is closed.** The status column shows how each one ended. Owner names are roles. One person filled all of them.

Rating is likelihood times impact, each scored 1 to 5. High is 15 or more. Medium is 8 to 14. Low is under 8. The scores are my judgment.

| ID | Risk | Server | Score at start | Treatment | Score now | Status |
|---|---|---|---|---|---|---|
| R-01 | Attackers use known flaws in unpatched Linux servers | file, database, mail, web | 25 High | Mitigate: patch | 5 Low | Patched. All eight planted flaws confirmed fixed by a new scan |
| R-02 | Attackers use known flaws in an unpatched Windows server | payroll | 25 High | Mitigate: update | 5 Low | Updated. Both planted flaws confirmed fixed by a new scan |
| R-03 | Four servers run systems that get no more security updates | file, database, mail, web | 20 High | Avoid: move the data, shut them down | Closed | All four are off. Two were replaced |
| R-04 | Anyone on the network can read or change business data in Redis | database | 20 High | Mitigate: set a password | 4 Low | Done, confirmed by OpenVAS |
| R-05 | Anyone can write to the shared folder | file | 16 High | Mitigate: require a login | 4 Low | Done, confirmed by Nessus |
| R-06 | Weak encryption or none on database, mail, web and payroll traffic | database, mail, web, payroll | 12 Medium | Mitigate: require strong encryption | 4 Low | Done. Mail still allowed old versions, and is now shut down |
| R-07 | One scan password opens all five servers. It also leaked once | all | 15 High | Accept for the lab, see [RA-001](RA-001_risk-acceptance_shared-scan-password.md) | 10 Medium | Accepted by Lanre, 28 Dec 2026 |
| R-08 | Weak servers can send data out through DNS lookups | all targets | 6 Low | Accept: fake data, short life | 6 Low | Closed 29 Dec 2026, when the lab was deleted. Never fixed |
| R-09 | A scanner misses a real flaw and the report looks clean | all | 16 High | Mitigate: log in, use two scanners | 6 Low | Done. Together they found 10 of 10 |
| R-10 | Neither scanner flags weak settings | all | 12 Medium | Mitigate: check settings by hand | 8 Medium | 5 of 13 were missed by both. 12 of 13 are now closed by hand |
| R-11 | Ranking from one scanner leaves a dangerous flaw out of the plan | payroll | 15 High | Mitigate: rank both scanners together | 8 Medium | It happened once, with CVE-2013-3900. That flaw is fixed. [A script](../scripts/rank_both.py) now ranks both scanners together and catches it |
| R-12 | Payroll uses a self-signed certificate and default processor settings | payroll | 6 Low | None. Ends when the lab is deleted | 6 Low | Closed 29 Dec 2026, when the lab was deleted. Never fixed |
| R-13 | A flaw in a built-in Windows tool has no update (IExpress, CVE-2018-0598) | payroll | 8 Medium | Accept, see [RA-002](RA-002_risk-acceptance_iexpress.md) | 8 Medium | Accepted by Lanre, 29 Dec 2026 |

Every score assumes a real company. In this lab the servers are isolated and the data is fake.
