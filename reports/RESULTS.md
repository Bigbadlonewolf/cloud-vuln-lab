# Results: before and after

**Lab simulation.** 28 December 2026.

## Bottom line

**Critical and High findings in Nessus went from 190 to 0 in one day. All ten planted flaws are confirmed fixed.**

Four servers were out of support. Two were replaced and all four were shut down. Every service that was kept still worked.

## Before and after

Nessus, with a login. Before is scan 02. After is scan 07 for Linux and scan 08b for payroll.

| Server | Critical | High | Medium | What happened to it |
|---|---|---|---|---|
| file | 1 to 0 | 11 to 0 | 6 to 1 | Data moved, server shut down |
| database | 4 to 0 | 5 to 0 | 3 to 1 | Data moved, server shut down |
| mail | 4 to 0 | 6 to 0 | 1 to 5 | Shut down |
| web | 4 to 0 | 11 to 0 | 12 to 4 | Shut down |
| payroll | 44 to 0 | 100 to 0 | 21 to 4 | Updated, still in use |
| **database-new** | 0 | 0 | 0 | New, Debian 13 |
| **file-new** | 0 | 0 | 0 | New, Debian 13 |
| **Total** | **57 to 0** | **133 to 0** | **43 to 15** | |

Payroll also had one Low finding. It is gone.

Mail went up from 1 Medium to 5. Turning on encryption for mail logins also turned on old TLS versions and a self-signed certificate. My script caused that.

## The planted flaws

| ID | Server | Flaw | Confirmed fixed by |
|---|---|---|---|
| M1 | mail | Exim, CVE-2019-10149 | Nessus and OpenVAS |
| M2 | mail | sudo, CVE-2021-3156 | Nessus and OpenVAS |
| W1 | web | Drupal, CVE-2018-7600 | Nessus and OpenVAS |
| W2 | web | sudo, CVE-2021-3156 | Nessus and OpenVAS |
| D1 | database | Redis, CVE-2022-0543 | Nessus and OpenVAS |
| D2 | database | PolicyKit, CVE-2021-4034 | Nessus and OpenVAS |
| F2 | file | sudo, CVE-2021-3156 | Nessus and OpenVAS |
| F1 | file | Samba, CVE-2017-7494 | OpenVAS. Nessus never saw this flaw |
| P1 | payroll | PrintNightmare, CVE-2021-34527 | Nessus |
| P2 | payroll | Windows, CVE-2020-0601 | Nessus |

## The weak settings

Twelve of the 13 were closed, each checked by a test on the server. The last one, P6 on payroll, lets the scan account log in. It ended when the lab was deleted.

## Time

| Work | Found | Fixed | Confirmed by a scan |
|---|---|---|---|
| Linux updates | 12:29 p.m. | 3:21 to 3:27 p.m. | 4:09 p.m. |
| Samba, seen only by OpenVAS | 2:51 p.m. | 3:27 p.m. | 6:59 p.m. |
| Linux settings | 12:29 to 2:51 p.m. | By 6:10 p.m. | 6:59 to 7:41 p.m. |
| Windows updates | 12:29 p.m. | 8:02 p.m. | 8:50 p.m. |
| Windows settings | 12:29 to 2:51 p.m. | 8:25 p.m. | 8:50 p.m. |
| CVE-2013-3900 on payroll | 12:29 p.m. | 9:18 p.m. | 9:46 p.m. |

**On time: 20 of 20 fixes.** The shortest deadline was 7 days. All were done the same day. Two more items were closed after checking: one was a false positive, and one ended when its server was shut down.

## What went wrong

- **The plan missed a flaw on the KEV list.** I ranked the fixes from OpenVAS results. OpenVAS did not report CVE-2013-3900 on payroll. Nessus had reported it since the first login scan. The final scan caught it. The lesson: rank both scanners together. [A script](../scripts/rank_both.py) now does that. See the [fix plan](FIX-PLAN.md#ranking-both-scanners-together).
- **Payroll's first update stopped at 5:39 p.m. and nobody noticed until 7:09 p.m.** The connection to Windows dropped. The second method runs inside Windows, so a dropped connection cannot stop it.

## OpenVAS on payroll: not finished

The last OpenVAS scan of payroll was cut off, most likely by the 1:00 a.m. automatic stop. Its results are partial, so they are not used as proof that anything is fixed.

It did show one High that Nessus does not report: **CVE-2018-0598 in IExpress**, a tool built into Windows. Microsoft offers a workaround, not an update. OpenVAS had already found it in the first login scan. It was in the ranked list, but I left it out of the fix plan by mistake. I accepted it until the lab was deleted.

## False alarms

- OpenVAS rated an Exim flaw on mail as High. It was a [proven false positive](../evidence/2026-12-28_false-positive-exim-spf.txt).
- After patching, OpenVAS still listed sudo on three servers and Exim on mail, at 30% confidence. Those checks read only the version number. Debian fixes the flaw without changing that number. The stronger checks no longer reported either flaw.

## What is left

| Server | Finding | Severity | Why it is open |
|---|---|---|---|
| payroll | IExpress, CVE-2018-0598, OpenVAS only | High | No update exists. [Accepted](../governance/RA-002_risk-acceptance_iexpress.md) until the lab is deleted |
| payroll | USB keyboard and mouse service, CVE-2011-0638, OpenVAS only | Medium | No update exists. This is a cloud server with no USB ports |
| payroll | Self-signed certificate, two findings | Medium | Needs a company certificate authority |
| payroll | Processor flaw settings, two findings | Medium | Can slow the server. Needs testing first |

## Limits

- One day and seven small servers. A real company has change windows and more testing.
- I knew which flaws were there.
- The service checks were basic: the port answers, the page loads, the data is there.

Proof: [scan reports](../scans/README.md), [evidence](../evidence/README.md) and the [build log](../docs/BUILD-LOG.md).
