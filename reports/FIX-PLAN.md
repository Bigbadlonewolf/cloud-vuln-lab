# Fix plan

**Lab simulation.** 28 December 2026. Patches and settings (items 1 to 18) approved by Lanre. **All items are done.** See the [results](RESULTS.md).

## Bottom line

**195 findings come down to 21 decisions, plus one added later. One Windows update covers 64 of them.**

## How the order was set

| Priority | Rule | Fix by |
|---|---|---|
| P1 | On the CISA KEV list with a confirmed finding, or proved by a scan | 4 Jan 2027 |
| P2 | CVSS 7 or higher, or EPSS 0.10 or higher | 27 Jan 2027 |
| P3 | CVSS 4 to 6.9, or a weak setting | 28 Mar 2027 |
| P4 | Low impact | 26 Jun 2027 |

Findings on High servers move up one level. KEV is the CISA list of flaws attackers are known to use.

| Server | Importance | Agreed by |
|---|---|---|
| payroll, database | High | Lanre, 28 Dec 2026 |
| file, mail, web | Medium | Lanre, 28 Dec 2026 |

Source: OpenVAS scan 04, confidence 70 and up, ranked with `vmtriage`. Items from Nessus or from the answer key are marked. KEV list dated 23 Dec 2026. EPSS scores dated 28 Dec 2026. EPSS is the estimated chance that a flaw is attacked in the next 30 days.

## Patches

| # | Server | Fix | Findings cleared | KEV flaws | Highest EPSS | Priority | Decision |
|---|---|---|---|---|---|---|---|
| 1 | payroll | Install the current Windows monthly update | up to 64 | 109 | 99.9% | P1 | Approved. Done 28 Dec |
| 2 | web | Update Drupal | 18 | 6 | 99.9% | P1 | Approved. Patched 28 Dec |
| 3 | database | Update Redis | 9 | 1 | 97% | P1 | Approved. Patched 28 Dec |
| 4 | file | Update Samba, includes the flaw found at 30% confidence | 11 | 2 | 99% | P1 | Approved. Patched 28 Dec |
| 5 | mail | Update Exim | 5 | 1 | 99.9% | P1 | Approved. Patched 28 Dec |
| 6 | mail, web, file | Update sudo | 12 | 1 | 99.9% | P1 | Approved. Patched 28 Dec |
| 7 | database | Update PolicyKit | 2 | 1 | 95% | P1 | Approved. Patched 28 Dec |
| 8 | payroll | Remove Adobe Flash | 4 | 0 | 10% | P1 | Approved. Done 28 Dec |
| 9 | payroll | Update .NET | 9 | 1 | 99% | P1 | Approved. Done 28 Dec |
| 10 | payroll | Update Defender | 8 | 1 | 40% | P1 | Approved. Done 28 Dec |
| 11 | mail, web, file | Update systemd | 3 | 0 | 0.5% | P2 | Approved. Patched 28 Dec |

Item 4 counts ten findings from scan 04 and one from the full results.

## Settings

| # | Server | Fix | Seen by | Priority | Decision |
|---|---|---|---|---|---|
| 12 | database | Set a Redis password | Both scanners | P1 | Approved |
| 13 | payroll | Turn off weak encryption: 3DES, TLS 1.0 and 1.1 | Both scanners | P1 | Approved |
| 14 | file | Close the share anyone can write to | Nessus | P2 | Approved |
| 15 | database | Strong MariaDB password, and encrypt its traffic | Answer key only | P2 | Approved |
| 16 | payroll | Turn off SMBv1, require SMB signing and NLA, limit the payroll share | Nessus in part | P2 | Approved |
| 17 | mail | Close the open relay, require encrypted login | OpenVAS in part | P3 | Approved |
| 18 | web, file | Hide the status page and file listing, turn off TLS 1.0, turn on SMB signing | Both scanners in part | P2 | Approved |

Item 18 moved from P3 to P2 when EPSS was added, because of TLS 1.0. The rest of item 18 is P3.

The payroll admin token setting (P6) stays until the last scan. The scan account needs it.

Added after the final payroll scan:

| # | Server | Fix | Seen by | Priority | Decision |
|---|---|---|---|---|---|
| 22 | payroll | Turn on strict signature checking (CVE-2013-3900, on the KEV list) | Nessus | P1 | Approved and done, 28 Dec |

Item 22 was missed at first. The plan was ranked from OpenVAS results, and only Nessus reported this flaw.

## Ranking both scanners together

Written on 29 December, after the lab was deleted. It uses the saved scans, so it shows what the plan would have caught. It did not drive the fixes.

[rank_both.py](../scripts/rank_both.py) puts Nessus scan 02 and OpenVAS scan 04 in one list, with the rules above.

| Test | Result |
|---|---|
| OpenVAS alone gives the same 195 scores as the original plan | Pass |
| OpenVAS alone does not contain CVE-2013-3900 | Pass |
| Both together contain it, ranked P1 | Pass |

The list has 429 findings and CVE-2013-3900 is number 110, because Windows updates fill the top. So the script also prints a short list of KEV flaws that only Nessus reported. There are three, all on payroll:

| Flaw | Where it was fixed |
|---|---|
| CVE-2013-3900 | Item 22, added late |
| CVE-2026-41091, Defender | Item 10, by the Defender update |
| CVE-2026-45498, Defender | Item 10, by the Defender update |

**Limits**

- The same problem can appear twice, once from each scanner.
- The Nessus trial report names updates, not CVEs. The script looks the CVEs up in OpenVAS's text for the same update. For 111 of 234 Nessus findings it found none, so those are ranked by CVSS only. PrintNightmare is one of them.
- I wrote it knowing which flaw it had to catch.

The full list: [ranked findings, both scanners](../data/2026-12-28_ranked-both-scanners.csv).

## Out of support

| # | Server | Problem | Fix | Priority | Decision |
|---|---|---|---|---|---|
| 19 | file, database, mail, web | The operating system is out of support | Build supported servers, move the data, shut the old ones down | P1 database, P2 others | **Approved by Lanre, 28 Dec 2026** |

Lanre's decision: no out-of-support server stays. Accepting the risk was suggested and rejected.

## Check first

| # | Server | Finding | What to check | Priority | Decision |
|---|---|---|---|---|---|
| 20 | mail | CVE-2023-42118 | Is the SPF add-on installed? If not, it is a false positive | P2 | Closed: false positive |
| 21 | database | OpenSSH version findings | Three are already fixed by Debian. Check the other eight | None yet | Closed. [All 11 checked by 29 Dec](SCANNER-COMPARISON.md#false-positives): 6 false, 5 minor |

## Left for later

Low-risk items, such as TCP timestamps, weak SSH settings, old jQuery files and processor flaws, are not planned for this week.

## Approval

| | |
|---|---|
| Approved by | Lanre Oluokun, vulnerability manager |
| Date | 28 December 2026 |
| Approved | Items 1 to 18 |
| Item 19 | Migrate the data and shut the old servers down |
| Item 20 | Closed by Lanre, 28 Dec 2026. False positive, proven |
| Item 21 | Closed by Lanre, 28 Dec 2026. Three proven false. Eight not checked at the time. Checked on 29 December |
