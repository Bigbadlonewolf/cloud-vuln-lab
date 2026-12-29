# Results: patching the Linux servers

**Lab simulation.** 28 December 2026.

## Bottom line

**Critical and High findings on the four Linux servers went from 46 to 2 in one afternoon. Every service still worked.**

The two that are left are weak settings, not missing patches. They are waiting for approval.

## Before and after

Same scanner, same settings, both with a login.

| Server | Critical | High | Medium | Total |
|---|---|---|---|---|
| file | 1 to 0 | 11 to 1 | 6 to 2 | 18 to 3 |
| database | 4 to 1 | 5 to 0 | 3 to 1 | 12 to 2 |
| mail | 4 to 0 | 6 to 0 | 1 to 1 | 11 to 1 |
| web | 4 to 0 | 11 to 0 | 12 to 7 | 27 to 7 |
| **All four** | **13 to 1** | **33 to 1** | **22 to 11** | **68 to 13** |

Missing Debian updates went from 56 to 1. No new findings appeared.

Payroll was in the scan but had not been patched. Its count did not change: 166.

## The planted flaws

| ID | Server | Flaw | Fixed version installed | Confirmed by a new scan |
|---|---|---|---|---|
| M1 | mail | Exim, CVE-2019-10149 | Yes | Yes |
| M2 | mail | sudo, CVE-2021-3156 | Yes | Yes |
| W1 | web | Drupal, CVE-2018-7600 | Yes | Yes |
| W2 | web | sudo, CVE-2021-3156 | Yes | Yes |
| D1 | database | Redis, CVE-2022-0543 | Yes | Yes |
| D2 | database | PolicyKit, CVE-2021-4034 | Yes | Yes |
| F2 | file | sudo, CVE-2021-3156 | Yes | Yes |
| F1 | file | Samba, CVE-2017-7494 | Yes | Yes, by OpenVAS |
| P1 | payroll | PrintNightmare, CVE-2021-34527 | No | Planned |
| P2 | payroll | Windows, CVE-2020-0601 | No | Planned |

## OpenVAS confirms it

OpenVAS found the Samba flaw, so OpenVAS had to confirm the fix. Scan 06 ran from 6:11 to 6:59 p.m. with a login, on the four old servers and the two new ones.

| Server | Critical, before and after | High, before and after |
|---|---|---|
| file | 2 to 1 | 11 to 0 |
| database | 5 to 1 | 4 to 0 |
| mail | 5 to 1 | 7 to 1 |
| web | 5 to 1 | 11 to 0 |
| **database-new** | **0** | **0** |
| **file-new** | **0** | **0** |

Confidence 70 and up. The one Critical left on each old server says the system is out of support. The one High, on mail, is a [proven false positive](../evidence/2026-12-28_false-positive-exim-spf.txt).

**A good example of a false alarm.** After patching, OpenVAS still listed sudo on three servers and Exim on mail, at 30% confidence. Those checks read only the version number. Debian fixes the flaw without changing that number. The stronger checks, at 97% and 100% confidence, no longer report either flaw.

**One fix created new findings.** Turning on encryption for mail logins also turned on old TLS versions and weak ciphers on the mail server. OpenVAS rated them Medium. The script did not set a minimum version. Mail is being retired, so it will not be fixed there.

## Time

| Step | Time |
|---|---|
| Scan that found the flaws | 12:07 to 12:29 p.m. |
| First server patched | 3:21 p.m. |
| Last server patched | 3:27 p.m. |
| Scan that confirmed it | 3:48 to 4:09 p.m. |

The deadline for these was 7 days. All were done the same day.

## What is left on Linux

| Server | Finding | Severity | Plan |
|---|---|---|---|
| database | Redis has no password | Critical | Item 12, waiting for approval |
| file | Anyone can write to the share | High | Item 14, waiting for approval |
| file | SMB signing off | Medium | Item 18, waiting for approval |
| web | TLS 1.0 and 1.1, status page | Medium | Item 18, waiting for approval |
| web | Self-signed certificate, no HSTS | Medium | Not in the plan yet |
| file, mail, web | SSH Terrapin, CVE-2023-48795 | Medium | Replace the server |
| database | libdbi-perl update | Medium | Replace the server |

All four servers are still out of support. The plan is to move their data to supported servers and shut them down.

## Limits

- One afternoon and four small servers. A real company has change windows and more testing.
- I knew which flaws were there.
- The service checks were basic: the port answers, the page loads, the data is there.

Proof: [scan reports](../scans/README.md) and [BUILD-LOG.md](../docs/BUILD-LOG.md), entry 27.
