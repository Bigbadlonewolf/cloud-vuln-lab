# Known issues: cloud-vuln-lab

**Lab simulation. Fake data only. Status: APPROVED, 2026-12-27.**

This is the answer key. The scanners are measured against it: found, missed or false positive.
It lists only what we plant on purpose. Old servers will show many more findings, and those count too.

Each server has at least two named vulnerabilities (CVEs), plus weak settings.
All eight CVEs are on the CISA Known Exploited Vulnerabilities list (checked 2026-12-27 against the 2026-12-23 release).

"Login needed" means a scanner normally has to log in to see it. Those should appear only in the credentialed scan.

## Vulnerabilities (CVEs)

| ID | Server | Software planted | CVE | Fixed in | Login needed |
|---|---|---|---|---|---|
| M1 | mail | Exim 4.89-2+deb9u3 | CVE-2019-10149 | 4.89-2+deb9u4 | No |
| M2 | mail | sudo 1.8.19p1-2.1 | CVE-2021-3156 | 1.8.19p1-2.1+deb9u3 | Yes |
| W1 | web | Drupal 7.52-2 | CVE-2018-7600 | 7.52-2+deb9u3 | No |
| W2 | web | sudo 1.8.19p1-2.1 | CVE-2021-3156 | 1.8.19p1-2.1+deb9u3 | Yes |
| D1 | database | Redis 6.0.16-1+deb11u1 | CVE-2022-0543 | 6.0.16-1+deb11u2 | Yes. Wrong: see below |
| D2 | database | PolicyKit 0.105-31 | CVE-2021-4034 | 0.105-31+deb11u1 | Yes |
| F1 | file | Samba 4.5.8+dfsg-1 | CVE-2017-7494 | 4.5.8+dfsg-2 | No |
| F2 | file | sudo 1.8.19p1-2.1 | CVE-2021-3156 | 1.8.19p1-2.1+deb9u3 | Yes |
| P1 | payroll | Windows Server 2019, before July 2021 updates | CVE-2021-34527 | KB5004947 or any later monthly update | Yes |
| P2 | payroll | Windows Server 2019, before January 2020 updates | CVE-2020-0601 | KB4534273 or any later monthly update | Yes |

## Weak settings

| ID | Server | Weakness |
|---|---|---|
| M3 | mail | Open relay, inside the lab only |
| M4 | mail | Mail login without encryption |
| W3 | web | Directory listing and server status page open |
| W4 | web | TLS 1.0 allowed |
| D3 | database | Redis has no password |
| D4 | database | MariaDB remote admin login with a weak password |
| D5 | database | MariaDB traffic not encrypted |
| F3 | file | Share that anyone can write to |
| F4 | file | SMB signing off |
| P3 | payroll | SMBv1 on |
| P4 | payroll | Share that everyone can read (fake payroll data) |
| P5 | payroll | Remote Desktop without Network Level Authentication |
| P6 | payroll | Remote admin token filter off, needed for the scan account. Undo at the end |

## False-positive test

| ID | Server | What |
|---|---|---|
| X1 | database | OpenSSH 8.4p1 with all Debian fixes. The version number looks old. A scanner that flags an already fixed flaw is wrong |

## Proved on the running servers, 2026-12-28

- All ten planted CVE versions are installed. Each server checked its own on setup. See `BUILD-LOG.md`, entries 15 to 17.
- Payroll is Windows build 17763.914. The fixes start at 17763.973 (P2) and 17763.2029 (P1).
- P6 was set by the scan account script. It was not checked separately.
- "Login needed" was an expectation set before the scans. It was wrong for D1: OpenVAS proved the Redis flaw without a login. The original answer is kept in the table to show the change.

## Result, 2026-12-28

All ten CVEs are confirmed fixed. Twelve of the 13 weak settings are closed. P6 ended when the lab was deleted on 29 December. See [RESULTS.md](../reports/RESULTS.md).

## Approval

Approved by: Lanre Oluokun, vulnerability manager
Date: 2026-12-27
