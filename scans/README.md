# Scan reports

**Lab simulation.** Reports exported from Nessus Professional trial 10.12.7 on 28 December 2026.

| Scan | Report | Data |
|---|---|---|
| 01, no login | [HTML](non-credentialed/nessus/2026-12-28_01-nessus-no-login.html) | [CSV](non-credentialed/nessus/2026-12-28_01-nessus-no-login.csv) |
| 02, with login | [HTML](credentialed/nessus/2026-12-28_02-nessus-with-login.html) | [CSV](credentialed/nessus/2026-12-28_02-nessus-with-login.csv) |

The HTML files are as Nessus made them. The trial cannot export CSV, so [nessus_html.py](../scripts/nessus_html.py) reads the HTML. It stops if its counts do not match the report's own totals.

## Planted flaws: found or missed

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

An earlier run of scan 02 failed to log in and was not used. See [BUILD-LOG.md](../docs/BUILD-LOG.md), entry 22.
