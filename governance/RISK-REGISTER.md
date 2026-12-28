# Risk register

**Lab simulation.** Updated 28 December 2026. Owner names are roles. One person filled all of them.

Rating is likelihood times impact, each scored 1 to 5. High is 15 or more. Medium is 8 to 14. Low is under 8. The scores are my judgment.

| ID | Risk | Server | Score at start | Treatment | Score now | Status |
|---|---|---|---|---|---|---|
| R-01 | Attackers use known flaws in unpatched Linux servers | file, database, mail, web | 25 High | Mitigate: patch | 5 Low | Patched. Seven of eight planted flaws confirmed by a new scan. Samba waiting for OpenVAS |
| R-02 | Attackers use known flaws in an unpatched Windows server | payroll | 25 High | Mitigate: update | 25 High | Update running |
| R-03 | Four servers run systems that get no more security updates | file, database, mail, web | 20 High | Avoid: move the data, shut them down | 20 High | Planned |
| R-04 | Anyone on the network can read or change business data in Redis | database | 20 High | Mitigate: set a password | 20 High | Approved, not done |
| R-05 | Anyone can write to the shared folder | file | 16 High | Mitigate: require a login | 16 High | Approved, not done |
| R-06 | Weak encryption or none on database, mail, web and payroll traffic | database, mail, web, payroll | 12 Medium | Mitigate: require strong encryption | 12 Medium | Approved, not done |
| R-07 | One scan password opens all five servers. It also leaked once | all | 15 High | Accept for the lab, see [RA-001](RA-001_risk-acceptance_shared-scan-password.md) | 10 Medium | Accepted by Lanre, 28 Dec 2026 |
| R-08 | Weak servers can send data out through DNS lookups | all targets | 6 Low | Accept: fake data, short life | 6 Low | Open |
| R-09 | A scanner misses a real flaw and the report looks clean | all | 16 High | Mitigate: log in, use two scanners | 6 Low | Done. Together they found 10 of 10 |
| R-10 | Neither scanner flags weak settings | all | 12 Medium | Mitigate: check settings by hand | 12 Medium | 5 of 13 were missed by both |

Every score assumes a real company. In this lab the servers are isolated and the data is fake.
