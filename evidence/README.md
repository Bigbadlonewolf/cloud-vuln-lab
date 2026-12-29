# Evidence

**Lab simulation.** Screenshots and outputs behind the claims in this repo. The full scan reports are in [scans](../scans/README.md).

| Claim | Evidence |
|---|---|
| The network was isolated before any weak server was built | [Output](build/2026-12-27_isolation-test.txt): 10 of 10 checks passed |
| Google's open default network was deleted first | [Output](build/2026-12-27_default-network-deleted.txt) |
| Only one account can read the Terraform state | [Output](build/2026-12-27_state-bucket-private.txt) |
| Clean copies were taken before the first scan | [Output](build/2026-12-28_clean-snapshots.txt) |
| Data on the new servers matched the old ones | [Output](build/2026-12-28_data-move.txt) |
| The first login scan failed, and its results were not used | [Screenshot](2026-12-28_nessus-02-first-run-login-failed.png): 0 succeeded, 2 failed |
| The second login scan logged in to all five servers | [Scan 02 data](../scans/credentialed/nessus/2026-12-28_02-nessus-with-login.csv): five lines for plugin 141118, "Valid Credentials Provided" |
| OpenVAS was loaded and ready | [Screenshot](2026-12-28_openvas-ready.png): 199,550 checks |
| OpenVAS scan 03 was slow on the last server | [Screenshot](2026-12-28_openvas-03-at-99-percent.png) |
| Scan 03 was stopped at 99% and scan 04 started | [Screenshot](2026-12-28_openvas-03-stopped-04-started.png) |
| All five servers were patched and still worked | [Output](2026-12-28_patch-results.txt) |
| Weak settings were closed on all five servers | [Output](2026-12-28_settings-results.txt), including two failures and what caused them |
| A High finding on mail was a false positive | [Output](2026-12-28_false-positive-exim-spf.txt) |
| Internet access was opened for patching, then closed | [Output](2026-12-28_terraform-changes.txt) |
| The four old servers were shut down | [Output](migration/2026-12-28_old-servers-shut-down.txt) |
| The lab was deleted and nothing is left | [Output](2026-12-29_lab-deleted.txt) |
| Ranking both scanners together catches the flaw the plan missed | [Output](2026-12-29_rank-both-scanners.txt) |
| Missing Linux updates fell from 56 to 1 | [Screenshot](2026-12-28_nessus-05-after-patching.png) and [scan 05](../scans/README.md) |

Account names, passwords and license codes are left out on purpose.
