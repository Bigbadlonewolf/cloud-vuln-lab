# Scan reports

**Lab simulation.** Four scans before the fixes and five after, 28 December 2026. Nessus Professional trial 10.12.7 and OpenVAS (Greenbone Community).

The two scanners side by side: [scanner comparison](../reports/SCANNER-COMPARISON.md).

| Nessus scan | Report | Data |
|---|---|---|
| 01, no login | [HTML](non-credentialed/nessus/2026-12-28_01-nessus-no-login.html) | [CSV](non-credentialed/nessus/2026-12-28_01-nessus-no-login.csv) |
| 02, with login | [HTML](credentialed/nessus/2026-12-28_02-nessus-with-login.html) | [CSV](credentialed/nessus/2026-12-28_02-nessus-with-login.csv) |
| 05, with login, after patching Linux | [HTML](credentialed/nessus/2026-12-28_05-nessus-after-patching.html) | [CSV](credentialed/nessus/2026-12-28_05-nessus-after-patching.csv) |
| 07, with login, after all Linux fixes | [HTML](credentialed/nessus/2026-12-28_07-nessus-final.html) | [CSV](credentialed/nessus/2026-12-28_07-nessus-final.csv) |
| 08, with login, payroll after all its fixes | [HTML](credentialed/nessus/2026-12-28_08-nessus-final-payroll.html) | [CSV](credentialed/nessus/2026-12-28_08-nessus-final-payroll.csv) |
| 08b, the same scan again, after the last payroll fix | [HTML](credentialed/nessus/2026-12-28_08b-nessus-final-payroll-rescan.html) | [CSV](credentialed/nessus/2026-12-28_08b-nessus-final-payroll-rescan.csv) |
| 11, OpenVAS with login, final payroll. Cut off, partial | | [Text](../evidence/2026-12-28_openvas-11-payroll-partial.txt) |

| OpenVAS scan | Data | Note |
|---|---|---|
| 03, no login | [CSV](non-credentialed/openvas/2026-12-28_03-openvas-no-login.csv) | All confidence levels. Stopped at 99%, partial for payroll |
| 04, with login | [CSV](credentialed/openvas/2026-12-28_04-openvas-with-login_qod70.csv) | Confidence 70 and up. Same 195 findings as the final report |
| 06, with login, after all Linux fixes | [CSV](credentialed/openvas/2026-12-28_06-openvas-final-linux.csv) | All confidence levels. Old and new servers |
| 04, planted flaws | [Text](credentialed/openvas/2026-12-28_04-planted-flaws-all-confidence.txt) | All confidence levels, read from the OpenVAS database |

The HTML files are as Nessus made them. The trial cannot export CSV, so [nessus_html.py](../scripts/nessus_html.py) reads the HTML. It stops if its counts do not match the report's own totals.

## Nessus: planted flaws found or missed

| ID | Server | Flaw | No login | With login | Proof in scan 02 |
|---|---|---|---|---|---|
| M1 | mail | Exim, CVE-2019-10149 | Missed | Found | Debian DSA-4456-1, plugin 125742 |
| M2 | mail | sudo, CVE-2021-3156 | Missed | Found | Debian DLA-2534-1, plugin 145475 |
| W1 | web | Drupal, CVE-2018-7600 | Missed | Found | Debian DSA-4156-1, plugin 108698 |
| W2 | web | sudo, CVE-2021-3156 | Missed | Found | Debian DLA-2534-1, plugin 145475 |
| D1 | database | Redis, CVE-2022-0543 | Missed | Found | Debian DSA-5081-1, plugin 158200 |
| D2 | database | PolicyKit, CVE-2021-4034 | Missed | Found | Debian DSA-5059-1, plugin 157259 |
| F1 | file | Samba, CVE-2017-7494 | Missed | **Missed** | No matching line |
| F2 | file | sudo, CVE-2021-3156 | Missed | Found | Debian DLA-2534-1, plugin 145475 |
| P1 | payroll | Windows, CVE-2021-34527 | Missed | Found | KB5004947, plugin 151473 |
| P2 | payroll | Windows, CVE-2020-0601 | Missed | Found | KB4534273, plugin 132859 |
| | | **Total** | **0 of 10** | **9 of 10** | |

The reports name Debian advisories and Microsoft updates, not CVE numbers. The matches above were made from the advisory or update that fixes each flaw.

**Why was F1 missed?** Likely cause: Debian never published a security notice for this flaw on Debian 9, and Nessus checks Debian servers against those notices. See [Debian's tracker](https://security-tracker.debian.org/tracker/CVE-2017-7494). This is an inference, not proved.

## Why the no-login scan missed Exim and Drupal

My answer key says Exim, Drupal and Samba should show without a login. Nessus has checks that work from outside for Exim and Drupal. These are the likely reasons they did not report:

| Check | What Tenable says it needs | In this lab |
|---|---|---|
| Exim, [plugin 125737](https://www.tenable.com/plugins/nessus/125737) | Paranoid mode | Off. Accuracy was set to Normal |
| Exim, [plugin 127100](https://www.tenable.com/plugins/nessus/127100) | The mail server must ping the scanner | Blocked. Weak servers cannot reach the scanner |
| Drupal, [plugin 109041](https://www.tenable.com/plugins/nessus/109041) | Thorough checks | Off |

So 0 of 10 is a fair result for a default scan. It is not the best Nessus can do without a login. The settings were read from scan 02, which uses the same template. I have not tested other settings yet.

## Failed run

An earlier run of scan 02 failed to log in and was not used. See [BUILD-LOG.md](../docs/BUILD-LOG.md), entry 22.
