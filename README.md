# Cloud Vulnerability Lab

![Cloud Vulnerability Lab: Nessus found 0 of 10 planted flaws without a login and 9 of 10 with one](dashboard/social-preview.png)

**Status: in progress, 28 December 2026.** Network, servers and scanners are built. All four scans are done. The four Linux servers are patched, and a new scan confirmed it. Payroll is not patched yet.

**This is a lab simulation.** Fake data only. No real company, customer or employee data.

**Start here:** [What I set out to do](PRD.md) · [Network](architecture/NETWORK.md) · [Decisions](architecture/adr/README.md) · [Planted flaws](docs/KNOWN-ISSUES.md) · [Scan reports](scans/README.md) · [Evidence](evidence/README.md) · [Build log](docs/BUILD-LOG.md)

## Bottom line

I built five weak servers in a private Google Cloud network. I planted 10 flaws: 8 different CVEs, with the sudo flaw on three servers. I also planted 13 weak settings and one decoy. Then I scanned to see what the tools would find.

- **Patching cut Critical and High findings on the four Linux servers from 46 to 2 in one afternoon.** See the [results](reports/RESULTS-LINUX-PATCHING.md).
- **With a login, each scanner found 9 of 10 planted flaws. They missed different ones. Together they found all 10.**
- Without a login, Nessus found 0 of 10 and OpenVAS found 3 of 10.
- Nessus missed a Samba flaw. OpenVAS did not name PrintNightmare.
- OpenVAS found the Samba flaw at 30% confidence, so its default view hides it.
- OpenVAS raised false alarms on the decoy, a patched program with an old version number. Nessus did not.
- Five of the 13 weak settings were flagged by neither scanner.
- All four Linux servers are out of support. OpenVAS said so. Nessus did not.

Full results: [scanner comparison](reports/SCANNER-COMPARISON.md). Proof: [scan reports](scans/README.md).

## Why this matters to a business

A company can scan every week and still not know its real risk. If the scanner cannot log in, it reports very little, and the report looks good. This lab shows the size of that gap with an answer key written before the first scan.

## Nessus results

| Severity | Without login | With login |
|---|---|---|
| Critical | 1 | 57 |
| High | 2 | 133 |
| Medium | 16 | 43 |
| Low | 0 | 1 |

Scanner: Nessus Professional trial 10.12.7, 28 Dec 2026. Same five servers, same day.

The payroll server has 166 of the 234 rated findings. 148 of those are Windows, .NET and Defender updates.

## What is in the lab

| Server | Address | System | Job it plays |
|---|---|---|---|
| file | 10.20.2.4 | Debian 9 | Shared files |
| database | 10.20.2.5 | Debian 11 | Redis and MariaDB |
| mail | 10.20.2.6 | Debian 9 | Mail |
| web | 10.20.2.7 | Debian 9 | Drupal website |
| payroll | 10.20.2.8 | Windows Server 2019 | Fake payroll files |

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
| 5 | Compare the scanners with the answer key | [First version done](reports/SCANNER-COMPARISON.md) |
| 6 | Rank what to fix first | [Done](reports/FIX-PLAN.md) |
| 7 | Approve, reject or accept each risk | Patches approved, settings waiting |
| 8 | Fix | Linux patched 28 Dec, payroll next |
| 9 | Scan again and measure | [Linux done](reports/RESULTS-LINUX-PATCHING.md), except Samba |
| 10 | Report, then delete the lab | Planned |

## What went wrong

- **Rapid7 never scanned.** I installed it before checking that I could get a trial license. I could not. It is not counted as a scanner used here.
- **My first login scan failed.** I entered a wrong password. The login column showed it, so I stopped the scan and did not use its results.
- **The scan password was pasted into an AI chat.** I did not change it, because it works only inside an isolated lab that is deleted this week. In a real company I would change it at once.

The full list is in [BUILD-LOG.md](docs/BUILD-LOG.md).

## Limits

- This is a lab, not work for an employer.
- One person did every job. A real company would split them.
- Five servers is a small test. The percentages will not be the same elsewhere.
- I knew the answers before I scanned.
- The Nessus no-login result depends on the scan settings. I used Nessus's Basic Network Scan with its defaults. Some of its checks for the Exim and Drupal flaws were switched off or blocked. See [why the no-login scan missed them](scans/README.md#why-the-no-login-scan-missed-exim-and-drupal).
- I used AI to help write the code and documents. I ran the builds and scans and made the decisions.

## Documents

| For | Read |
|---|---|
| What I set out to do | [PRD.md](PRD.md) |
| How the network is built | [NETWORK.md](architecture/NETWORK.md) |
| Why I chose each thing | [Decision records](architecture/adr/README.md) |
| What could go wrong | [Threat model](architecture/THREAT-MODEL-STRIDE.md) |
| How it maps to security frameworks | [CONTROL-MAPPING.md](governance/CONTROL-MAPPING.md) |
| Who does what, and when | [PROGRAM-PLAN.md](program/PROGRAM-PLAN.md) |
| The one-page business view | [BUSINESS-BRIEF.md](business/BUSINESS-BRIEF.md) |
| The one-page executive view | [EXECUTIVE-RISK-REPORT.md](reports/EXECUTIVE-RISK-REPORT.md) |
| The risks and who owns them | [RISK-REGISTER.md](governance/RISK-REGISTER.md) |
| Work approved but not finished | [POAM.md](governance/POAM.md) |
| What comes next | [ROADMAP.md](program/ROADMAP.md) |
| How the scanners compare | [SCANNER-COMPARISON.md](reports/SCANNER-COMPARISON.md) |
| Every step taken | [BUILD-LOG.md](docs/BUILD-LOG.md) |
| The planted flaws | [KNOWN-ISSUES.md](docs/KNOWN-ISSUES.md) |

## Run it

Needs a Google Cloud project, Terraform and the Google Cloud CLI.

```bash
bash scripts/lab.sh start
bash scripts/lab.sh stop
bash scripts/lab.sh destroy
```

All servers stop by themselves at 1:00 a.m. New York time.
