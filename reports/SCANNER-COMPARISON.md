# Scanner comparison: Nessus and OpenVAS

**Lab simulation.** Scans run 28 December 2026 against the same five servers.

## Bottom line

**Each scanner found 9 of 10 planted flaws with a login. They missed different ones. Together they found all 10.**

| Scanner | No login | With login |
|---|---|---|
| Nessus | 0 of 10 | 9 of 10 |
| OpenVAS, default view | 1 of 10 | 8 of 10 |
| OpenVAS, all results | 3 of 10 | 9 of 10 |

OpenVAS gives each finding a confidence score, called QoD. The default view hides anything under 70.

## The ten planted flaws

Y means found. Low means OpenVAS found it only at 30% confidence, so the default view hides it.

| ID | Server | Flaw | Nessus, no login | OpenVAS, no login | Nessus, login | OpenVAS, login |
|---|---|---|---|---|---|---|
| M1 | mail | Exim, CVE-2019-10149 | No | Low | Y | Y |
| M2 | mail | sudo, CVE-2021-3156 | No | No | Y | Y |
| W1 | web | Drupal, CVE-2018-7600 | No | No | Y | Y |
| W2 | web | sudo, CVE-2021-3156 | No | No | Y | Y |
| D1 | database | Redis, CVE-2022-0543 | No | Y | Y | Y |
| D2 | database | PolicyKit, CVE-2021-4034 | No | No | Y | Y |
| F1 | file | Samba, CVE-2017-7494 | No | Low | **No** | Low |
| F2 | file | sudo, CVE-2021-3156 | No | No | Y | Y |
| P1 | payroll | PrintNightmare, CVE-2021-34527 | No | No | Y | **No** |
| P2 | payroll | Windows, CVE-2020-0601 | No | No | Y | Y |

**F1:** Debian's tracker shows no security notice for this flaw on Debian 9. Nessus checks Debian servers against those notices. This is the likely reason, not a proven one.

**P1:** OpenVAS did not name the flaw. It did report the July 2021 monthly update as missing.

## The 13 weak settings

A login made no difference here. Nessus rated 6 and OpenVAS found 4. Together they covered 7.

| ID | Weak setting | Nessus | OpenVAS |
|---|---|---|---|
| M3 | Open mail relay | No | No |
| M4 | Mail login without encryption | No | **Y** |
| W3 | Directory listing and status page | Status page only | Y, listing at low confidence |
| W4 | TLS 1.0 allowed | Y | Y |
| D3 | Redis has no password | Y | Y |
| D4 | Weak MariaDB password | No | No |
| D5 | MariaDB traffic not encrypted | No | No |
| F3 | Share anyone can write to | **Y** | No |
| F4 | SMB signing off | **Y** | No |
| P3 | SMBv1 on | Information only | No |
| P4 | Payroll share everyone can read | No | No |
| P5 | Remote Desktop without NLA | **Y** | No |
| P6 | Remote admin token filter off | No | No |

**Five were flagged by neither scanner:** M3, D4, D5, P4 and P6. These need a manual check or a settings audit.

OpenVAS results in this table come from scan 03, and from scan 04 in the default view.

## False positives

The database server has a decoy: OpenSSH 8.4p1 with all Debian fixes. Its version number looks old.

- **Nessus did not flag it.**
- **OpenVAS did, at 30% confidence, in scan 03.** It listed 11 OpenSSH findings from the version number alone.

I checked all 11 on 28 and 29 December. **Six were wrong. Five were probably right, but minor.** The server ran `1:8.4p1-5+deb11u7`.

**Six false positives.** Debian had already fixed them:

| Finding | OpenVAS rating | Fixed by Debian in |
|---|---|---|
| [CVE-2023-38408](https://security-tracker.debian.org/tracker/CVE-2023-38408) | Critical | deb11u2 |
| [CVE-2021-41617](https://security-tracker.debian.org/tracker/CVE-2021-41617) | High | deb11u3 |
| [CVE-2023-48795](https://security-tracker.debian.org/tracker/CVE-2023-48795) | Medium | deb11u3 |
| [CVE-2025-26465](https://security-tracker.debian.org/tracker/CVE-2025-26465) | Medium | deb11u4 |
| [CVE-2025-32728](https://security-tracker.debian.org/tracker/CVE-2025-32728) | Low | deb11u5 |
| [CVE-2025-61984](https://security-tracker.debian.org/tracker/CVE-2025-61984) and [CVE-2025-61985](https://security-tracker.debian.org/tracker/CVE-2025-61985), one finding | Low | deb11u7 |

**Two real, but Debian chose not to fix them.** It rates both "unimportant":

| Finding | OpenVAS rating | What it is |
|---|---|---|
| [CVE-2020-15778](https://security-tracker.debian.org/tracker/CVE-2020-15778) | High | A person running `scp` with a harmful file name can run a command |
| [CVE-2016-20012](https://security-tracker.debian.org/tracker/CVE-2016-20012) | Medium | An outsider can test whether a user name and public key go together. The CVE is disputed |

**Three probably real, with no CVE number.** I compared the original OpenSSH 8.4p1 code with each fix:

| Finding | In the 8.4p1 code? | When it matters |
|---|---|---|
| Three memory bugs, fixed in 9.1 | Two of three. The `ssh-keysign` bug was added in 2022, after 8.4p1 | Running `ssh-keyscan` against a hostile server, or a read error while signing a file |
| Host name check, fixed in 9.2 | Yes | Only if two CNAME options are turned on |
| Out-of-bounds read, fixed in 9.3 | Yes | Only if `VerifyHostKeyDNS` is turned on |

Debian's update notes from deb11u2 to deb11u7 do not mention these three. I did not test them on the server, which was already deleted, and I could not open Debian's own copy of the code. All three are in client tools, not in the part that accepts logins.

**What this changes:** I planted this decoy expecting every alert on it to be wrong. Nearly half were not. "Debian patched it" is a good first check, not proof.

**A false positive in the default view:** OpenVAS rated mail High for CVE-2023-42118, at 80% confidence. That flaw is in a library called libspf2. I checked the server: its Exim is built without SPF, and the library is not installed. The flaw cannot apply. [Proof](../evidence/2026-12-28_false-positive-exim-spf.txt).

## Out-of-support systems

OpenVAS reported all four Linux servers as out of support. Nessus reported none.

## What this means

1. **Scan with a login.** It took Nessus from 0 to 9.
2. **Use more than one scanner.** Each missed a flaw the other found.
3. **Do not ignore low-confidence findings, and do not trust them either.** The same list held a real Samba flaw and six false alarms. Check them.
4. **Scanners are weak on settings.** Five of 13 were missed by both.

## Limits

- OpenVAS scan 03 was stopped at 99%. It is complete for the Linux servers and partial for payroll.
- The full-confidence results for OpenVAS scan 04 were read seven minutes before it finished. The count at 70 and up did not change after that.
- Both scanners used their standard settings.
- Five servers and ten flaws is a small test.
