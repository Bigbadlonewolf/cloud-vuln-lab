# Cloud Vulnerability Lab

![Cloud Vulnerability Lab: Nessus found 0 of 10 planted flaws without a login and 9 of 10 with one](dashboard/social-preview.png)

**Status: finished, 29 December 2026.** Built, scanned, fixed, scanned again and deleted. [Nothing is left running](evidence/2026-12-29_lab-deleted.txt).

**This is a lab simulation.** Fake data only. No real company, customer or employee data.

**Start here:** [What I set out to do](PRD.md) · [Network](architecture/NETWORK.md) · [Decisions](architecture/adr/README.md) · [Planted flaws](docs/KNOWN-ISSUES.md) · [Scan reports](scans/README.md) · [Evidence](evidence/README.md) · [Build log](docs/BUILD-LOG.md)

## Bottom line

I built five weak servers in a private Google Cloud network. I planted 10 flaws: 8 different CVEs, with the sudo flaw on three servers. I also planted 13 weak settings and one decoy. Then I scanned to see what the tools would find.

- **Critical and High findings in Nessus went from 190 to 0 in one day.** All ten planted flaws are confirmed fixed. See the [results](reports/RESULTS.md).
- **No out-of-support server is left running.** I moved the data from two servers to new ones, and shut down all four old ones.
- **With a login, each scanner found 9 of 10 planted flaws. They missed different ones. Together they found all 10.**
- Without a login, Nessus found 0 of 10 and OpenVAS found 3 of 10.
- Nessus missed a Samba flaw. OpenVAS did not name PrintNightmare.
- OpenVAS found the Samba flaw at 30% confidence, so its default view hides it.
- OpenVAS raised 11 low-confidence alerts on the decoy, a patched program with an old version number. [Six were false](reports/SCANNER-COMPARISON.md#false-positives). Five were probably right, but minor. Nessus raised none.
- Five of the 13 weak settings were flagged by neither scanner.
- All four Linux servers were out of support. OpenVAS said so. Nessus did not.
- **My fix plan missed one flaw on the CISA list.** I ranked the fixes from OpenVAS results, and only Nessus reported it. The final scan caught it and I fixed it. I then wrote [a script](scripts/rank_both.py) that ranks both scanners together. Run on the same scans, it catches the flaw.
- One High was still open on payroll at the end. I accepted it, because the lab was about to be deleted. Only OpenVAS reports it, and there is no update for it. See [what is left](reports/RESULTS.md#what-is-left).

Full results: [scanner comparison](reports/SCANNER-COMPARISON.md). Proof: [scan reports](scans/README.md).

## What to fix first

![Payroll holds 84% of the urgent findings: 231 of 274. 429 findings became 51 tickets. Critical and High findings in Nessus went from 190 to 0](dashboard/executive-view.png)

**[Open the live page](https://bigbadlonewolf.github.io/cloud-vuln-lab/worklist/views.html)**: one tab each for executives, system owners and analysts.

Both login scans gave 429 findings. Grouped by server and fix, they are 51 tickets, and 17 are urgent. I built this view after the lab was deleted, from the saved scans. It did not drive the fixes. [The work list and its limits](worklist/README.md).

## What this shows

| Vulnerability management duty | What I did, all in a lab |
|---|---|
| Credentialed scanning | **Lab:** ran Nessus with and without a login. It found 0 of 10 planted flaws without one and 9 of 10 with one. [Scans](scans/README.md) |
| Scanner comparison | **Lab:** checked Nessus and OpenVAS against an answer key, and traced the false alarms. [Comparison](reports/SCANNER-COMPARISON.md) |
| KEV and EPSS prioritisation | **Lab:** ranked fixes by known attacks, chance of attack, severity and server importance. [Fix plan](reports/FIX-PLAN.md), [script](scripts/rank_both.py) |
| Risk acceptance | **Lab:** accepted two risks in writing, each with a reason and an end date. [RA-001](governance/RA-001_risk-acceptance_shared-scan-password.md), [RA-002](governance/RA-002_risk-acceptance_iexpress.md) |
| Verifying fixes with a rescan | **Lab:** scanned again after the fixes. Critical and High findings in Nessus went from 190 to 0. [Results](reports/RESULTS.md) |

## Why this matters to a business

A company can scan every week and still not know its real risk. If the scanner cannot log in, it reports very little, and the report looks good. This lab shows the size of that gap with an answer key written before the first scan.

## Nessus results

| Severity | Without login | With login | After the fixes |
|---|---|---|---|
| Critical | 1 | 57 | 0 |
| High | 2 | 133 | 0 |
| Medium | 16 | 43 | 15 |
| Low | 0 | 1 | 0 |

Scanner: Nessus Professional trial 10.12.7, 28 Dec 2026. Same five servers, same day. "After" combines scan 07 for Linux and scan 08b for payroll. Eleven of the 15 Mediums were on servers that are now shut down.

Before the fixes, the payroll server had 166 of the 234 rated findings. 148 of those were Windows, .NET and Defender updates.

## What is in the lab

| Server | Address | System | Job it plays |
|---|---|---|---|
| file | 10.20.2.4 | Debian 9 | Shared files |
| database | 10.20.2.5 | Debian 11 | Redis and MariaDB |
| mail | 10.20.2.6 | Debian 9 | Mail |
| web | 10.20.2.7 | Debian 9 | Drupal website |
| payroll | 10.20.2.8 | Windows Server 2019 | Fake payroll files |
| database-new | 10.20.2.9 | Debian 13 | Replaced database |
| file-new | 10.20.2.10 | Debian 13 | Replaced file |

Two scanners do the work: Nessus and OpenVAS. Both run on one separate server.

All 8 planted CVEs are on the CISA list of flaws that attackers are known to use. See [KNOWN-ISSUES.md](docs/KNOWN-ISSUES.md).

## Progress

| Phase | Work | Status |
|---|---|---|
| 0 | Check billing, limits and rules | Done |
| 1 | Build the network and prove it is isolated | Done, 10 of 10 tests passed |
| 2 | Build and plant five servers | Done |
| 3 | Build the scanners | Done |
| 4 | Scan without a login, then with one | Done |
| 5 | Compare the scanners with the answer key | [Done](reports/SCANNER-COMPARISON.md) |
| 6 | Rank what to fix first | [Done](reports/FIX-PLAN.md) |
| 7 | Approve, reject or accept each risk | Done. Two risks accepted: [RA-001](governance/RA-001_risk-acceptance_shared-scan-password.md), [RA-002](governance/RA-002_risk-acceptance_iexpress.md) |
| 8 | Fix, and replace old servers | Done |
| 9 | Scan again and measure | [Done](reports/RESULTS.md) |
| 10 | Report, then delete the lab | Done. [Proof](evidence/2026-12-29_lab-deleted.txt) |

## What went wrong

- **Rapid7 never scanned.** I installed it before checking that I could get a trial license. I could not. It is not counted as a scanner used here.
- **My first login scan failed.** I entered a wrong password. The login column showed it, so I stopped the scan and did not use its results.
- **The scan password was pasted into an AI chat.** I did not change it, because it works only inside an isolated lab that is now deleted. In a real company I would change it at once.
- **Payroll's first update stopped halfway and nobody noticed for 90 minutes.** The connection to Windows dropped. The second method runs inside Windows.

The full list is in [BUILD-LOG.md](docs/BUILD-LOG.md).

## Limits

- This is a lab, not work for an employer.
- One person did every job. A real company would split them.
- Seven servers is a small test. The percentages will not be the same elsewhere.
- I knew the answers before I scanned.
- The Nessus no-login result depends on the scan settings. I used Nessus's Basic Network Scan with its defaults. Some of its checks for the Exim and Drupal flaws were switched off or blocked. See [why the no-login scan missed them](scans/README.md#why-the-no-login-scan-missed-exim-and-drupal).
- I used AI to help write the code and documents. I ran the builds and scans and made the decisions.

## Names used here

Nessus and Tenable are names owned by Tenable. OpenVAS and Greenbone are names owned by Greenbone. This project is not connected to or approved by either company. The results are from one small lab with default settings. They are not a product review.

## Documents

| For | Read |
|---|---|
| What I set out to do | [PRD.md](PRD.md) |
| How the network is built | [NETWORK.md](architecture/NETWORK.md) |
| Why I chose each thing | [Decision records](architecture/adr/README.md) |
| What could go wrong | [Threat model](architecture/THREAT-MODEL-STRIDE.md) |
| How it maps to security frameworks | [CONTROL-MAPPING.md](governance/CONTROL-MAPPING.md) |
| Who does what, and when | [PROGRAM-PLAN.md](program/PROGRAM-PLAN.md) |
| Before and after | [RESULTS.md](reports/RESULTS.md) |
| The one-page business view | [BUSINESS-BRIEF.md](business/BUSINESS-BRIEF.md) |
| The one-page executive view | [EXECUTIVE-RISK-REPORT.md](reports/EXECUTIVE-RISK-REPORT.md) |
| The risks and who owns them | [RISK-REGISTER.md](governance/RISK-REGISTER.md) |
| Work approved but not finished | [POAM.md](governance/POAM.md) |
| What comes next | [ROADMAP.md](program/ROADMAP.md) |
| How the scanners compare | [SCANNER-COMPARISON.md](reports/SCANNER-COMPARISON.md) |
| Every step taken | [BUILD-LOG.md](docs/BUILD-LOG.md) |
| The planted flaws | [KNOWN-ISSUES.md](docs/KNOWN-ISSUES.md) |
| The tickets, for executives, owners and analysts | [Work list](worklist/README.md) |

## Run it

Needs a Google Cloud project, Terraform and the Google Cloud CLI.

```bash
bash scripts/lab.sh start
bash scripts/lab.sh stop
bash scripts/teardown.sh bundle
bash scripts/teardown.sh destroy
```

The ranking needs only Python 3. It uses the scan files in this repo:

```bash
python3 scripts/rank_both.py --check
python3 scripts/rank_both.py
```

All servers stop by themselves at 1:00 a.m. New York time.
