# Control mapping

**Lab simulation.** This shows which control each piece of work supports. It is a guide for a lab, not an audit opinion.

| Lab work | Status | NIST CSF 2.0 | NIST SP 800-53 Rev. 5 | CIS Controls v8 | ISO/IEC 27001:2022 | NYDFS 23 NYCRR 500 |
|---|---|---|---|---|---|---|
| Find and list every server | Done | ID.AM-01 | CM-8 | 1.1 | A.5.9 | 500.13 |
| Build from code, review the plan first | Done | PR.PS-01 | CM-2, CM-3 | 4.1 | A.8.9 | 500.2 |
| Isolate weak servers and test it | Done | PR.IR-01 | SC-7 | 12.2 | A.8.22 | 500.2 |
| Connect only through a checked tunnel | Done | PR.AA-05 | AC-17 | 12.2 | A.8.20 | 500.7 |
| Give server accounts no project permissions | Done | PR.AA-05 | AC-6 | 5.4 | A.8.2 | 500.7 |
| Keep passwords in Secret Manager | Done, one leak recorded | PR.AA-01 | IA-5 | 5.2 | A.5.17 | 500.7 |
| Log firewall traffic | Done | PR.PS-04 | AU-2, AU-12 | 8.2 | A.8.15 | 500.6 |
| Scan without a login | Nessus done | ID.RA-01 | RA-5 | 7.5 | A.8.8 | 500.5 |
| Scan with a login | Nessus done | ID.RA-01 | RA-5(5) | 7.5 | A.8.8 | 500.5 |
| Rank by CVSS, EPSS and CISA KEV | Planned | ID.RA-05 | RA-3, RA-5 | 7.2 | A.8.8 | 500.5, 500.9 |
| Approve each fix before it is made | Planned | ID.RA-07 | CM-3 | 7.2 | A.8.32 | 500.5 |
| Take a snapshot before each fix | Clean copies done, pre-fix copies planned | PR.DS-11 | CP-9 | 11.2 | A.8.13 | 500.16 |
| Fix, then scan again to confirm | Planned | ID.RA-06 | SI-2 | 7.7 | A.8.8 | 500.5 |
| Sign off any risk that stays open | Planned | GV.RM-04, ID.RA-07 | RA-7 | 7.2 | Clause 6.1.3 | 500.9 |
| Isolate unsupported Debian 9 servers | Done | ID.AM-08 | SA-22 | 2.2 | A.8.8 | 500.5 |
| Keep dated evidence | Under way | GV.OV-03 | CA-7 | 7.1 | A.5.36 | 500.4 |

Editions: NIST CSF 2.0 (2024), NIST SP 800-53 Rev. 5, CIS Controls v8, ISO/IEC 27001:2022, NYDFS Part 500 as amended in 2023.
