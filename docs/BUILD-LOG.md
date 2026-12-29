# Build log: cloud-vuln-lab

**Lab simulation. Fake data only. Private project.**

Each entry records what was done, the command, the result and any problem.
Status is one of: DONE (output seen), OPEN (not finished or not confirmed), PLANNED (not run).
Account names, billing IDs and passwords are left out on purpose.

## Summary

| # | Step | Date | Status |
|---|---|---|---|
| 1 | Sign in with the domain account | 2026-12-27 | DONE |
| 2 | Read-only Phase 0 checks | 2026-12-27 | DONE (CPU quota checked in 7) |
| 3 | Open billing | 2026-12-27 | DONE |
| 4 | Budget alerts at $25 and $50 | 2026-12-27 | DONE (saved, confirmed by Lanre) |
| 5 | Check old projects for charges | 2026-12-27 | DONE |
| 6 | Install Terraform | 2026-12-27 | DONE |
| 7 | Create lab project, check CPU quota | 2026-12-27 | DONE |
| 8 | Delete the default network | 2026-12-27 | DONE |
| 9 | Approve the planted weaknesses | 2026-12-27 | DONE. **Phase 0 closed** |
| 10 | Phase 1: state bucket and network plan | 2026-12-27 | DONE (planned, not applied) |
| 11 | Phase 1: apply and isolation test | 2026-12-27 | DONE. 10 of 10 passed |
| 12 | Phase 1: remove the test servers | 2026-12-27 | DONE. **Phase 1 complete** |
| 13 | Phase 2: check the old package archives | 2026-12-27 | DONE. 10 of 10 online |
| 14 | Phase 2: review the server code and plan | 2026-12-27 | DONE (planned, not applied) |
| 15 | Phase 2: build the file server | 2026-12-28 | DONE. All checks passed |
| 16 | Phase 2: build mail, web and database | 2026-12-28 | DONE. All checks passed |
| 17 | Phase 2: build payroll (Windows) | 2026-12-28 | DONE. All checks passed |
| 18 | Phase 2: close access, stop, clean snapshots | 2026-12-28 | DONE. **Phase 2 complete** |
| 19 | Phase 3: build the two scanners | 2026-12-28 | DONE for Nessus, OpenVAS and Ansible. Rapid7 installed, no license |
| 20 | Phase 4: Nessus discovery scan | 2026-12-28 | DONE. 5 of 5 servers found |
| 21 | Phase 4: Nessus scan without login | 2026-12-28 | DONE |
| 22 | Phase 4: Nessus scan with login | 2026-12-28 | DONE |
| 23 | Phase 4: OpenVAS scan without login | 2026-12-28 | DONE for Linux, partial for payroll |
| 24 | Phase 4: OpenVAS scan with login | 2026-12-28 | DONE |
| 25 | Phases 5 and 6: compare and rank | 2026-12-28 | DONE |
| 26 | Remove Rapid7, open the patch window | 2026-12-28 | DONE |
| 27 | Phase 8: patch the four Linux servers | 2026-12-28 | DONE |
| 28 | Phase 9: Nessus rescan | 2026-12-28 | DONE. Samba still needs OpenVAS |
| 29 | Phase 8: update payroll | 2026-12-28 | DONE. No updates left |
| 30 | Phase 8: close weak settings on Linux | 2026-12-28 | DONE. New scan still to confirm |
| 31 | Phase 8: build two supported servers and move the data | 2026-12-28 | DONE |
| 32 | Phase 9: OpenVAS scan of old and new Linux servers | 2026-12-28 | DONE. Samba confirmed fixed |
| 33 | Phase 9: Nessus scan of all servers | 2026-12-28 | DONE. All ten planted flaws confirmed fixed |
| 34 | Phase 9: shut down the old servers | 2026-12-28 | DONE. Four servers off |
| 35 | Phase 8: close weak settings on payroll | 2026-12-28 | DONE. All nine checks passed |
| 36 | Phase 8: close the patch window | 2026-12-28 | DONE. 2 destroyed |
| 37 | Phase 9: final Nessus scan of payroll | 2026-12-28 | DONE. 1 High left |
| 38 | Phase 8: fix CVE-2013-3900 on payroll | 2026-12-28 | DONE. Four checks passed. Confirmed by Nessus |
| 39 | Phase 9: scan payroll again | 2026-12-28 | DONE. 0 Critical, 0 High |
| 40 | Phase 9: last OpenVAS scan of payroll | 2026-12-28 | STOPPED EARLY. Partial results only |
| 41 | Phase 10: save the evidence | 2026-12-29 | DONE. 92 files checked |
| 42 | Phase 10: delete the lab | 2026-12-29 | DONE. Nothing left |
| 43 | Phase 10: delete the project | 2026-12-29 | DONE. Delete requested |

All five target servers are built and planted. They have no external IPs.

## Phase 0: checks before building

### 1. Sign in with the domain account
- **Did:** opened Cloud Shell as the bigbadlonewolf.com account.
- **Problem:** the first run used a personal Gmail account and the wrong project.
- **Fix:** private browser window, signed in with the domain account only.
- **Result:** correct account active, organization visible.

### 2. Read-only Phase 0 checks
- **Did:** ran `phase0-checks.sh`. It changes nothing.
- **Result:**

| Check | Result |
|---|---|
| Account and organization | OK |
| Roles | Owner and Organization Admin held |
| Billing | FAIL: account closed. Blocked the build |
| Organization policies | Several set, none blocks the build |
| Debian 9 and Windows Server 2019 images | Available |
| Old packages (exim4, samba, drupal7, redis) | Archive pages reachable |
| Terraform | Not installed |
| CPU quota | Not checked: script error |

- **Problem:** the quota command used an unsupported `--filter` option.
- **Fix:** replaced in entry 7.

### 3. Open billing
- **Problem:** the billing account was an expired free trial. It could not be reopened.
- **Fix:** upgraded to a paid account.
- **Check:**
```bash
gcloud billing accounts list --format="table(displayName,open)"
```
- **Result:** `OPEN: True`

### 4. Budget alerts
- **Plan:** monthly budget of $50 on all projects, alerts at $25 and $50.
- **Found:** an existing budget, "Lab cap $50 - My First Project", set to alerts only.
- **Set:** all projects, all services, credits not counted, $50 a month. Alerts at $25, $45 and $50 actual, and $50 forecast. Email to billing admins on.
- **Result:** settings seen on screen. Lanre confirmed the save.
- **Note:** alerts send email. They do not stop spending.

### 5. Check old projects for charges
- **Did:** listed servers, disks, addresses, forwarding rules, VPN tunnels, buckets and Cloud Run services in the five projects on the billing account. Read-only.
- **Result:**

| Project | Billing | Found |
|---|---|---|
| securevault-demo | Off | 4 buckets, 1 Cloud Run service |
| bankvault-demo | Off | 4 buckets, 2 Cloud Run services |
| skillful-portal (default project) | On | Nothing |
| cs-host | Off | Nothing |
| cs-hc | Off | Nothing |

- **Limits:** other services were not checked. Lists were cut at four items each.
- **Decision (Lanre, 28 Dec 2026):** leave billing off for securevault-demo and bankvault-demo.

### 6. Install Terraform
- **Did:** installed Terraform in the home folder, so it survives Cloud Shell restarts. Installed only after the checksum matched.
```bash
mkdir -p ~/bin ~/tfdl && cd ~/tfdl
V=$(curl -fsS https://checkpoint-api.hashicorp.com/v1/check/terraform | jq -r .current_version)
F=terraform_${V}_linux_amd64.zip
U=https://releases.hashicorp.com/terraform/$V
curl -fsSO $U/$F && curl -fsS $U/terraform_${V}_SHA256SUMS -o SUMS
grep " $F$" SUMS | sha256sum -c - && unzip -oq $F terraform -d ~/bin
grep -q 'HOME/bin:' ~/.bashrc || echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
export PATH="$HOME/bin:$PATH"; hash -r; cd ~
which terraform; terraform version
```
- **Result:** `terraform_1.17.3_linux_amd64.zip: OK`, then `Terraform v1.17.3`

### 7. Create lab project and check CPU quota
- **Did:** created `PROJECT-ID` in the organization, linked billing, turned on six services: Compute, IAP, Secret Manager, DNS, Logging, IAM.
- **Result:** billing `True`, all six services on.

| Limit (us-central1 unless noted) | Allowed | Needed | Result |
|---|---|---|---|
| CPUs, all regions | 32 | 18 | OK |
| CPUs | 200 | 18 | OK |
| E2 CPUs | 24 | 18 | OK |
| SSD and balanced disk, GB | 500 | To be set in the design | Watch |
| Standard disk, GB | 4096 | To be set in the design | OK |

- **Problem:** Google added a `default` network with SSH, RDP and ping open to 0.0.0.0/0.
- **Fix:** entry 8.
- **Evidence:** `07-project-and-quota.txt`

### 8. Delete the default network
- **Reason:** the lab allows no open login ports and uses its own network only.
- **Did:** deleted its four firewall rules (ICMP, internal, RDP, SSH), then the network.
- **Result:** a second check listed no networks and no firewall rules in the project.
- **Evidence:** `08-default-network-deleted.txt`

### 9. Approve the planted weaknesses
- **Change asked for:** at least two vulnerabilities on every server.
- **Did:** added named CVEs to database, file and payroll. Ten planted CVE findings, eight different CVEs, all on the CISA KEV list.
- **Result:** approved by Lanre, 2026-12-27. See `KNOWN-ISSUES.md`.

## Phase 1: network and isolation test

### 10. State bucket and network plan
- **Code:** one private network, two subnets, no peering, seven firewall rules (one only during patching), all logged, NAT for scanners only, private DNS zone, IAP login.
- **Checked before delivery:** valid against the Google provider 8.12.0. Dry plan: 13 resources, 16 with the three temporary test servers. Test script checked with a stand-in for gcloud, including leak and failed-login cases.
- **Known gap:** targets can still look up public DNS names through Google's DNS server. Firewall rules cannot block it. Goes in the risk register.
- **State bucket:** created in us-central1. Public access blocked, versioning on, uniform access on. One user on the project: Lanre.
- **Plan in the lab project:** 16 to add, 0 to change, 0 to destroy. Terraform 1.17.3, Google provider 8.12.0. Matches the dry run.
- **Evidence:** `phase-1/01-state-bucket.txt`, `phase-1/02-plan.txt`

### 11. Apply and isolation test
- **Approved and run by:** Lanre.
- **Apply:** 16 added, 0 changed, 0 destroyed.

| # | Check | Expected | Result |
|---|---|---|---|
| 1 | Scanner to target A, SSH | Open | PASS |
| 2 | Scanner to target A, port 8080 | Open | PASS |
| 3 | Scanner to target B, SSH | Open | PASS |
| 4 | Scanner to internet | Open | PASS |
| 5 | Target A to scanner, SSH | Blocked | PASS |
| 6 | Target A to target B, SSH | Blocked | PASS |
| 7 | Target A to internet, HTTPS | Blocked | PASS |
| 8 | Target A to internet, HTTP | Blocked | PASS |
| 9 | Servers with an external IP | None | PASS |
| 10 | Blocked attempts are logged | Yes | PASS |

- **Proof in the log:** blocks from target A to the scanner and to target B, both by rule `targets-deny-internal-out`.
- **Limits:** outgoing tests ran from target A only, over TCP. Target B, UDP and ping are covered by the same rules but were not tested.
- **Evidence:** `phase-1/03-apply.txt`, `phase-1/04-isolation-test.txt`

### 12. Remove the test servers
- **Did:** Lanre ran the clean-up plan. 0 added, 0 changed, 3 destroyed.
- **Result:** no servers and no disks left in the project. The network stays.
- **Evidence:** `phase-1/05-cleanup.txt`

## Phase 2: target servers

### 13. Check the old package archives
- **Reason:** Debian 9 is out of support and Debian 11 is past its long-term support. The build fails if the old versions or their fixes are gone.
- **Change:** Lanre did not want servers running yet, so the planned two-server test was dropped. The check ran from Cloud Shell instead.
- **Result:** all ten archives answered, for the planted versions and for the fixes.
- **Limit:** this proves they are online, not that they install. The first real server proves that.
- **Evidence:** `phase-2/00-archives-online.txt`

### 14. Review the server code and plan
- **Code:** five servers, `scansvc` account, shared password in Secret Manager, stop at 1:00 a.m. New York time, one command each to start, stop and destroy. Servers can be built one at a time.
- **New Terraform provider:** `random`, approved by Lanre 2026-12-27.
- **Checked before delivery:** valid against the real providers. Four plan tests passed, including no external IPs and web access closed after the build. Weak settings for file, database, mail and web ran against current versions of the same software. PowerShell syntax checked.
- **Not checked:** the old versions themselves, the Drupal 7.52 site install, TLS 1.0, and anything on Windows. Only the real servers can show these.
- **Exception to the password rule:** the weak MariaDB password is in the code on purpose. It is planted weakness D4.
- **Note:** old Debian signing keys may have expired. If so, those downloads run without signature checks. Accepted only because the servers are isolated and fake.
- **Images pinned:** debian-9-stretch-v20220621, debian-11-bullseye-v20260831, windows-server-2019-dc-v20191210. The Windows image is older than both missing updates.
- **Plan in the lab project:** 26 to add, 0 to change, 0 to destroy, for all five servers.
- **Evidence:** `phase-2/01-plan-review.txt`

### 15. Build the file server
- **Reason for going first:** the old software is untested on a real server. One server shows the problems before five are built.
- **Approved and run by:** Lanre, 2026-12-28.
- **Apply:** 18 added, 0 changed, 0 destroyed. `file` running, internal address only.
- **Worked:** old sudo planted (F2). `scansvc` account ready.
- **Problem 1:** Cloud Shell lost its Google sign-in while waiting. The server was not affected. **Fix:** the wait command now spots this and stops with a clear message.
- **Problem 2:** old Samba did not install, so F1, F3, F4 and F4b failed.
- **Cause:** the Debian 9 image already has the last security updates. The package list did not include that archive, so a Python library Samba needs could not match the one already installed.
- **Fix:** added the last Debian 9 security archive to the list. The same change protects mail and web. A similar change for database was reversed in entry 16.
- **Expected:** Debian's old signing keys have expired, so these downloads ran without signature checks.
- **Expected:** the server was refused permission to write Google Cloud logs. Its account has no project permissions, by design.
- **Evidence:** `phase-2/02-build-file.txt`, `phase-2/03-samba-problem.txt`, `phase-2/04-file-fix.txt`
- **Result after the fix:** 0 added, 1 changed, 0 destroyed. Setup rerun on the same server. F1, F2, F3, F4 and F4b all passed.

### 16. Build mail, web and database
- **Approved and run by:** Lanre, 2026-12-28. 6 added, 0 changed, 0 destroyed.
- **Mail:** all six checks passed first time.
- **Web:** old Drupal, sudo, open listing and TLS 1.0 passed. The Drupal page itself failed (W1b).
  - **Cause:** Debian's package points Drupal at MySQL. The lab uses a small built-in database. The install also ran without Drupal's install mode set.
  - **Fix:** set the database and install mode in the setup script. Tested on Drupal 7.103 with a current PHP. The old check could also pass on an error page, so it now looks for the real form.
- **Database:** PolicyKit passed. Redis and MariaDB did not install, so six checks failed.
  - **Cause:** an extra download address added that morning lists a file that has been removed. One missing file stopped the whole install.
  - **Fix:** removed that address. The dated 2026-08-30 snapshot stays.
- **Evidence:** `phase-2/05-build-three.txt`, `phase-2/06-web-db-problem.txt`, `phase-2/07-web-db-fix.txt`
- **Result after the fixes:** 0 added, 2 changed, 0 destroyed. Web passed 6 of 6. Database passed 7 of 7.
- **Decoy X1:** openssh-server 1:8.4p1-5+deb11u7, the newest version offered.

### 17. Build payroll (Windows)
- **Approved and run by:** Lanre, 2026-12-28. 2 added, 0 changed, 0 destroyed.
- **Result:** six of six checks passed first time. `scansvc` account ready.
- **Proof the updates are missing:** Windows build is 17763.914. The fixes start at 17763.973 (January 2020) and 17763.2029 (July 2021).
- **Evidence:** `phase-2/08-build-payroll.txt`

### 18. Close access, stop the servers, take clean snapshots
- **Problem:** the first plan showed 5 removals, not 7. Cloud Shell had lost its connection for a moment. The safety check stopped it and nothing changed.
- **Second run:** 7 destroyed: the web access rule, its internet gateway and five password permissions.
- **Test on the real servers:** file, mail, web and database each tried the internet and one other server. Eight of eight blocked.
- **Password:** no server can read `scansvc` any more.
- **Limit:** payroll was not tested directly. The same rules cover it.
- **Snapshots, taken with the servers stopped:** clean-file, clean-mail, clean-web, clean-database, clean-payroll. All READY.
- **Evidence:** `phase-2/09-close-access.txt`, `phase-2/10-snapshots.txt`

| Server | Address | System | Checks passed |
|---|---|---|---|
| file | 10.20.2.4 | Debian 9 | 5 of 5 |
| database | 10.20.2.5 | Debian 11 | 7 of 7 |
| mail | 10.20.2.6 | Debian 9 | 6 of 6 |
| web | 10.20.2.7 | Debian 9 | 6 of 6 |
| payroll | 10.20.2.8 | Windows Server 2019 | 6 of 6 |

## Phase 3: scanner servers

### 19. Build the two scanners
- **Time available:** Monday to Thursday, 6:00 a.m. to 4:00 p.m.
- **Sizes checked against the vendors' own pages, 2026-12-28:** Rapid7 asks for 4 CPUs and 16 GB. Its 1 TB disk figure is for up to 5,000 devices. This lab scans five, so 200 GB is used. OpenVAS recommends 4 CPUs, 8 GB and 60 GB of disk.
- **Code:** scanner-1 (Nessus Professional trial, OpenVAS, Ansible) and scanner-2 (Rapid7 InsightVM). Ubuntu 24.04, no external IP, own accounts with no project permissions.
- **New tool:** Docker, because Greenbone ships OpenVAS as containers.
- **Passwords:** OpenVAS and Rapid7 admin passwords are generated and kept in Secret Manager. The OpenVAS default login is replaced during setup.
- **Checked before delivery:** valid against the real providers, five plan tests passed, OpenVAS compose file valid. The installs themselves are not tested.
- **Approved and run by:** Lanre, 2026-12-28. 12 added, 0 changed, 0 destroyed.
- **Rapid7:** ready. Checksum matched, service running, web page listening.
- **Nessus 10.12.7:** ready. Checksum matched, web page listening.
- **Ansible core 2.16.3:** installed. The check failed because the setup script used a language setting Ansible refuses. **Fix:** corrected the check.
- **Problem:** OpenVAS did not start. Some of its downloads were cut off while many ran at once.
- **Fix:** download one part at a time and retry up to ten times.
- **Problem:** the check command showed nothing new for scanner-2 although it had finished. **Fix:** read the results from the server itself, not the console log.
- **Evidence:** `phase-3/01-build-scanners.txt`, `phase-3/02-scanner-problem.txt`
- **Second OpenVAS problem:** the parts downloaded, but the first start failed while two parts created the same folder. **Fix:** started it again by hand, and all parts came up. The script now retries the start.
- **Nessus edition:** the plan was Essentials. Lanre chose the Professional trial before the first scan. Every scan used the trial. It allows exports and has current checks. Valid until 2027-01-04.
- **Nessus "Unknown scanner" error:** Nessus was restarted, which made it compile its checks again.
- **Rapid7:** first start took more than an hour. The console is up to date but not activated. The self-service trial page now leads only to a sales demo request. Lanre asked for a key on 2026-12-28 and none was available. Rapid7 was deployed and updated but never ran a scan. The comparison uses Nessus and OpenVAS.
- **Scanner-1 result:** N1, N2, O1, O2, O3 and A1 all passed. The OpenVAS default password was replaced.
- **Decision (Lanre):** the scanners keep read access to their own admin passwords. Accepted for a short lab with no external access. Not acceptable in production.
- **Access:** scanner pages open through IAP tunnels from Cloud Shell, with `scripts/tunnels.sh`. Web Preview kept dropping, so Nessus now opens from the Windows PC: Google Cloud CLI installed, tunnel on local port 18834.
- **Status:** DONE. Rapid7 closed out without a license. scanner-2 to be deleted.

## Phase 4: scans

### 20. Nessus discovery scan
- **Scan:** `00-Discovery`, Host Discovery, target 10.20.2.0/24, no login.
- **Time:** 10:42 to 10:46, 4 minutes.
- **Result:** five servers found, five expected. No unknown servers. Payroll was identified as Windows Server 2019 Datacenter, build 17763.
- **Compared with Google's own list:** Google shows seven servers. The two scanners sit on another network and were not in scope.
- **Limit:** the ports shown are not complete. Web services were not listed. The full port scan is entry 21.

### 21. Nessus scan without login
- **Status:** done. Result below.

### Result: 01 Nessus - no login

Source: Nessus HTML report. The trial does not export CSV, so `scripts/nessus_html.py` reads the HTML and stops if its counts differ from the report's own totals.

| Server | Critical | High | Medium | Low | Info |
|---|---|---|---|---|---|
| file | 0 | 1 | 2 | 0 | 35 |
| database | 1 | 0 | 0 | 0 | 24 |
| mail | 0 | 0 | 1 | 0 | 24 |
| web | 0 | 0 | 7 | 0 | 40 |
| payroll | 0 | 1 | 6 | 0 | 39 |

- Planted CVEs found: 0 of 10. Seven need a login. M1, W1 and F1 were expected without one and were missed.
- Weak settings rated Medium or higher: 6 of 13 (D3, F3, F4, W3, W4, P5). W3 is partial: server status page found, directory listing not reported.
- P3 (SMBv1) was seen but rated Info only.
- Not reported: M3, M4, D4, D5, P4, P6.
- X1 decoy: not flagged. No false positive in this scan.
- 13 rated findings were not planted. Triage in Phase 5.

### 22. Nessus scan with login
- **First run, 11:55 to 12:02:** stopped. The Auth column showed Fail on database and mail. A wrong password had been entered. Zero logins worked, two failed. Results not used.
- **Second run, started 12:07:** login passed on all five servers.
- **Password exposure:** the `scansvc` password was pasted into the AI chat used to run this lab. Not rotated. The account works only from inside an isolated lab that is destroyed this week. In production it would be rotated at once.

| Severity | Without login | With login |
|---|---|---|
| Critical | 1 | 57 |
| High | 2 | 133 |
| Medium | 16 | 43 |
| Low | 0 | 1 |
| Info | 162 | 404 |

| Server | Critical | High | Medium | Low |
|---|---|---|---|---|
| file | 1 | 11 | 6 | 0 |
| database | 4 | 5 | 3 | 0 |
| mail | 4 | 6 | 1 | 0 |
| web | 4 | 11 | 12 | 0 |
| payroll | 44 | 100 | 21 | 1 |

- Planted CVEs found: 9 of 10, matched by advisory or update number: M1 DSA-4456; M2, W2, F2 DLA-2534; W1 DSA-4156; D1 DSA-5081; D2 DSA-5059; P1 KB5004947; P2 KB4534273.
- **Missed: F1, Samba CVE-2017-7494.** The server runs the affected version. Debian's tracker lists advisories for Debian 7 and 8 and a fix in unstable, but no advisory for Debian 9. Nessus's Debian checks follow advisories, which is the likely reason. Source: security-tracker.debian.org/tracker/CVE-2017-7494
- Weak settings: no change from scan 01. Still not reported: M3, M4, D4, D5, P4, P6.
- X1 decoy: not flagged. No false positive.
- Debian 9 is out of support on three servers. The report has no finding that says so.
- 234 rated findings, but few fixes. Payroll has 166; 148 are Windows, .NET and Defender updates.

### 23. OpenVAS scan without login

- **Status:** stopped by Lanre at 99%, about 1:45 p.m. Complete for the four Linux servers. Partial for payroll.
- **Reason:** one web check had been running on payroll for 17 minutes. At the time we believed payroll had no website. That was wrong: it runs a small web page, so the check was valid but slow. The scan with a login ran the same outside checks and finished.

| | QoD 70 and up (default view) | All results |
|---|---|---|
| Rated findings | 27 | 317 |
| Critical | 5 | 54 |
| Planted CVEs found | 1 of 10 (D1) | 3 of 10 (D1, M1, F1) |

- **D1 Redis:** confirmed by an active check, QoD 100. The answer key said a login was needed. That was wrong.
- **M1 Exim and F1 Samba:** found by version number only, QoD 30, so hidden in the default view. Nessus missed F1 even with a login.
- **W1 Drupal:** missed. OpenVAS read the version only as "7", not 7.52.
- **Weak settings:** D3, M4, W3 (status page and directory listing) and W4 found. M4 was never flagged by Nessus. Not found: M3, D4, D5, F3, F4, P3, P4, P5, P6.
- **X1 decoy: false positives.** At QoD 30, OpenVAS lists 11 version-only OpenSSH findings on database. At least three are already fixed in the installed 1:8.4p1-5+deb11u7: CVE-2023-38408 (fixed in deb11u2), CVE-2021-41617 and CVE-2023-48795 (fixed in deb11u3). The rest are not checked yet. Sources: security-tracker.debian.org
- **Out of support:** reported on all four Linux servers. Debian 11 ended 2026-08-31.
- **To check:** CVE-2023-42118 on mail, QoD 80, version only. It needs libspf2.

### 24. OpenVAS scan with login

- **Finished:** 1:45 to 2:51 p.m., all five servers complete. This was before any patching, which began at 3:21 p.m.

- **Login check, 2:26 p.m.:** SSH worked on file, database, mail and web. SMB worked on payroll. WinRM to payroll failed.
- **Result, confidence 70 and up:** 195 rated findings: 56 Critical, 77 High, 49 Medium, 13 Low. The export at 2:29 p.m. and the final report show the same 195.
- **All results, read from the database at 2:44 p.m.:** 948 rated findings, 753 of them below QoD 70.
- **Planted CVEs named: 9 of 10** in all results, 8 of 10 in the default view. M1, M2, W1, W2, D1, D2, F2, P2. The sudo flaw was confirmed by an active check, QoD 100, on all three servers.
- **P1 PrintNightmare:** not named. OpenVAS reported the July 2021 monthly update, KB5004244, as missing.
- **F1 Samba:** found at QoD 30, hidden in the default view.
- **Weak settings:** D3, M4, W3 (status page) and W4. No change from scan 03 in the default view.
- **X1 decoy:** no version-only findings in the default view.

## Phase 5 to 8: compare, rank, approve, fix

### 25. Compare and rank
- **Comparison:** each scanner named 9 of 10 planted CVEs with a login. Together, all 10. See `reports/SCANNER-COMPARISON.md`.
- **Ranking:** `vmtriage` with CISA KEV (23 Dec 2026), EPSS (28 Dec 2026), CVSS and server importance. 195 findings became 21 decisions. See `reports/FIX-PLAN.md`.
- **Server importance, agreed by Lanre:** payroll and database High. File, mail and web Medium.
- **Decision (Lanre):** "We won't leave any out-of-support server. We migrate the data and shut down the server." This replaces the suggested risk acceptance.

### 26. Remove Rapid7 and open the patch window
- **Rapid7:** scanner-2, its DNS record and two password-read permissions removed. 0 added, 0 changed, 4 destroyed.
- **First attempt to open the window stopped itself:** the plan showed two extra deletions. Nothing changed. Removing Rapid7 first cleared it.
- **Window opened:** 2 added, 0 changed, 0 destroyed.

### 27. Patch the four Linux servers
- **Decision (Lanre, 28 Dec):** patch today, one server after another. Mail went first as a trial.
- **How:** `scripts/patch.sh`, Ansible from scanner-1. Snapshot first, then all waiting updates, then version and service checks.
- **New tool:** `sshpass` on scanner-1, so Ansible can log in with a password.

| Server | Patched (New York time) | Fixed | Service check |
|---|---|---|---|
| mail | 3:21 p.m. | CVE-2019-10149, CVE-2021-3156 | SMTP and IMAP working |
| database | 3:24 p.m. | CVE-2022-0543, CVE-2021-4034 | Redis and MariaDB working |
| file | 3:25 p.m. | CVE-2017-7494, CVE-2021-3156 | Share working |
| web | 3:27 p.m. | CVE-2018-7600, CVE-2021-3156 | Drupal working |

- **Result:** eight of ten planted CVEs patched by version check. No updates waiting on any of the four.
- **Not proved yet:** a new scan must confirm it. Mail, file and web need a restart for the new kernel.
- **Still open:** payroll, and all weak settings.
- **Window closed again:** 0 added, 0 changed, 2 destroyed.
- **Snapshots:** before-fix-mail, before-fix-database, before-fix-file, before-fix-web. Delete at the end.

## Phase 9: scan again

### 28. Nessus scan after patching Linux
- **Scan:** `05 Nessus - Linux after patching`, 3:48 to 4:09 p.m., with login. Payroll was included by accident and was not patched.
- **Login:** worked on all five servers.
- **Result, four Linux servers:** Critical and High from 46 to 2. Missing Debian updates from 56 to 1. No new findings.
- **Confirmed fixed:** M1, M2, W1, W2, D1, D2, F2.
- **Not confirmed:** F1 Samba. Nessus never reported it. OpenVAS must confirm.
- **Left:** `libdbi-perl` on database. The server uses Debian archives frozen at 30 August 2026, which is the likely reason.
- **Details:** `reports/RESULTS-LINUX-PATCHING.md`

## Second round of fixes

### 29. Update payroll
- **Started:** about 4:37 p.m., with `scripts/patch-payroll.sh`. Snapshot first. Windows build before: 17763.914.
- **First attempt stopped at 5:39 p.m.** Ansible lost its connection to Windows during a long install. Nobody noticed until 7:09 p.m., because the check still said "running" the last time it was used.
- **Fix:** `scripts/payroll-update.sh`. Windows runs the updates itself from a startup task and writes a log.
- **Found at the restart, 7:14 p.m.:** the first attempt had moved Windows from build 17763.914 to 17763.9245. Three updates were left.
- **Finished, 8:02 p.m.:** five updates installed in two rounds. The third round found none. Build is now 17763.9625.
- **Checks:** all five passed. CVE-2020-0601 fixed, CVE-2021-34527 fixed, share and file present, web page works, Flash gone.
- **Problem at 8:15 p.m.:** the check printed a blank result once. The next run worked. The cause is not known. The check now prints the raw result when it gets nothing back.

### 30. Close weak settings on the Linux servers
- **Approved by Lanre:** items 12 to 18, 28 December 2026.
- **Did:** `scripts/settings.sh` on each server, 5:04 to 5:12 p.m. Snapshot first. New passwords are kept in Secret Manager.

| Server | Result |
|---|---|
| database | Redis needs a password. MariaDB has a new password and accepts encrypted logins only |
| file | Guests refused, signing required, SMBv1 refused |
| mail | Relay closed, encrypted mailbox login required |
| web | File listing and status page closed, TLS 1.0 and 1.1 refused |

- **Problem 1:** MariaDB could not read its new certificate. The script made the folder readable by root only. **Fix:** corrected the folder permission and ran it again.
- **Problem 2:** the check said TLS 1.0 was still accepted on web. The check was wrong. A direct test returned `Cipher is (NONE)` for TLS 1.0 and 1.1, and a real cipher for TLS 1.2. **Fix:** corrected the check.

### 31. Build two supported servers
- **Did:** `database-new` and `file-new`, Debian 13. 2 added, 0 changed, 0 destroyed.
- **Setup:** all checks passed on both. No updates waiting.
- **Data moved through scanner-1**, the only server allowed to reach both sides.
- **Compared:** customer data 2 rows, same checksum. Redis 0 keys on both. Shared files 1 file, same checksum.
- **Old servers:** kept running until the last scans were done. Shut down in entry 34.

### 32. OpenVAS scan of old and new Linux servers
- **Scan:** `06 OpenVAS - final Linux`, 6:11 to 6:59 p.m., with login, started with `scripts/openvas.sh`.
- **Login:** worked on all six.
- **F1 Samba:** no longer reported at any confidence. All eight planted flaws on Linux are now confirmed fixed.
- **New servers:** no Critical and no High.
- **Old servers:** the only Critical on each is the unsupported system.
- **Settings confirmed closed:** Redis password, unencrypted mail login, web status page, TLS 1.0 on web.
- **Problem:** encryption on the mail server allows old TLS versions and weak ciphers. The settings script did not set a minimum. Not fixed, because mail is being retired.
- **False positive proven:** CVE-2023-42118 on mail, rated High. Exim is built without SPF and libspf2 is not installed.
- **Lost time:** the script stopped an earlier scan started by hand from the web page, because it had a different name.
- **Second password exposure:** the OpenVAS admin password was pasted into the AI chat. Not changed. The page opens only through Google's tunnel and the lab is deleted the same day.

### 33. Nessus scan of all servers
- **Scan:** `07 Nessus - final Linux`, 7:18 to about 7:41 p.m., with login. Payroll was included by accident, in the middle of its updates.
- **Login:** worked on all seven.

| Server | Critical and High in scan 02 | Critical and High in scan 07 |
|---|---|---|
| file | 12 | 0 |
| database | 9 | 0 |
| mail | 10 | 0 |
| web | 15 | 0 |
| payroll | 144 | 12, updates not finished |
| database-new | New | 0 |
| file-new | New | 0 |

- **New servers:** no rated finding of any level.
- **Confirmed fixed on payroll:** P1 PrintNightmare and P2. All ten planted flaws are now confirmed fixed.
- **Confirmed closed:** open share, SMB signing on file, Redis password, web status page, TLS 1.0 on web.
- **New on mail:** old TLS versions, caused by the settings script. See entry 32.

### 34. Shut down the old servers
- **Command:** `migrate.sh retire`, about 7:50 p.m., after the final scans.
- **Safety check:** the script reads the saved result of the data move. It stops if that result is not three passes.
- **Result:** database, file, mail and web show TERMINATED. database-new, file-new, payroll and scanner-1 show RUNNING.
- **Still there:** the disks and snapshots of the old servers. They are deleted with the lab.

### 35. Close weak settings on payroll
- **Command:** `scripts/settings-payroll.sh start`. Finished 8:25 p.m.
- **Snapshot first:** `before-settings-payroll`, READY.
- **Changed:** TLS 1.0, TLS 1.1, 3DES and SMBv1 off. SMB signing required. Remote Desktop asks for a login first (NLA). Payroll share closed to Everyone.
- **Restarted** once.
- **Result:** all nine checks passed. The share, the file and the web page still work.
- **Next:** confirm with a scan.

### 36. Close the patch window
- **Command:** `scripts/window.sh close`, about 8:28 p.m.
- **Plan:** 0 to add, 0 to change, 2 to destroy: the outbound web rule and the internet gateway for the weak servers.
- **Applied:** 0 added, 0 changed, 2 destroyed.
- **Open for:** just under four hours, from about 4:37 p.m. Payroll's failed first update is why it was that long.

### 37. Final Nessus scan of payroll
- **Scan:** `08 Nessus - final payroll`, with login. Report time 8:50 p.m. The login worked.

| Scan | Critical | High | Medium | Low |
|---|---|---|---|---|
| 02, before the fixes | 44 | 100 | 21 | 1 |
| 08, after the fixes | 0 | 1 | 4 | 0 |

- **High left:** CVE-2013-3900. Windows needs a setting turned on. Updates do not turn it on.
- **Medium left:** two for the self-signed certificate, two for processor flaw settings.
- **Our mistake:** CVE-2013-3900 is on the CISA KEV list, and Nessus had reported it since scan 02. The fix plan was ranked from OpenVAS results, and OpenVAS did not report it. It never got into the plan.
- **Lesson:** rank the results of both scanners together, not one.

### 38. Fix CVE-2013-3900 on payroll
- **Command:** `scripts/signature-fix.sh`, 9:18 p.m. Run by Lanre, which approved it as item 22.
- **Changed:** `EnableCertPaddingCheck` set to 1 in both places, 64-bit and 32-bit. One restart.
- **Result:** four of four checks passed. Share, file and web page still work.
- **To undo:** delete the two values.
- **OpenVAS scans 09 and 10:** started before this fix and spoiled by the restart. Not used.

### 39. Scan payroll again
- **Scan:** second run of `08 Nessus - final payroll`, 9:21 to 9:46 p.m., with login. Saved as 08b.
- **Result:** 0 Critical, 0 High, 4 Medium, 0 Low. CVE-2013-3900 is gone.
- **OpenVAS** scanned the same server at the same time. That broke our own rule of one scanner at a time. We accepted it to save time.
- **Not deleted on 28 December as planned.** The servers stopped by themselves at 1:00 a.m. The report was downloaded on 29 December, with only scanner-1 running.

### 40. Last OpenVAS scan of payroll
- **Scan:** `11 OpenVAS - final payroll`, started about 9:28 p.m. Status on 29 December: Interrupted. Most likely the 1:00 a.m. automatic stop cut it off.
- **Not run again.** Nessus had already confirmed payroll.
- **Partial result:** no planted flaw reported. One High, CVE-2018-0598 in IExpress, listed twice. It has a workaround, no update.
- **Our mistake:** this flaw was in the ranked list from scan 04 but was left out of the fix plan. It is now in the risk register as R-13.
- **Decision (Lanre, 29 Dec 2026):** accept R-13 until the lab is deleted. See RA-002.

### 41. Save the evidence
- **Command:** `scripts/teardown.sh bundle`. 92 files, downloaded to the PC.
- **Checked:** no passwords or keys in it. The account email and project number were removed from what is published here.
- **Code compared:** the Terraform files match this repo. Eight scripts here have small later corrections, such as a better TLS check and a second try when OpenVAS starts.
- **Missing:** the outputs of phase 0 steps 1 to 6 were never saved to a file. Their results are in entries 1 to 6 of this log.

### 42. Delete the lab
- **Command:** `scripts/teardown.sh destroy`, three runs, 7:11 to 7:21 a.m. Lanre typed DELETE each time.
- **Why three:** Cloud Shell lost its connection to Google twice. Each run picked up what was left: 42, then 20, then 14 to destroy.
- **Result:** 0 servers, 0 disks, 0 snapshots, 0 networks, 0 firewall rules, 0 addresses, 0 routers, 0 secrets.
- **Passwords:** the scan and OpenVAS passwords that leaked into the AI chat no longer open anything.

### 43. Delete the project
- **Command:** `scripts/teardown.sh project`, about 7:24 a.m. Lanre typed the project name.
- **Result:** project state DELETE_REQUESTED. Google removes it for good after about 30 days. The private bucket with the Terraform state goes with it.
- **The project is closed.**

### 44. Review the repo before publishing
- **Fixed:** the executive headline now says the 190 to 0 count is from Nessus. The risk register no longer says "Open" for closed risks. The Rapid7 server is out of the Terraform code. The project ID is replaced with `PROJECT-ID`.
- **Built:** `scripts/rank_both.py`, which ranks both scanners together. Five of five tests pass. It catches CVE-2013-3900.
- **Checked:** the eight OpenSSH findings left over from entry 23. Three are false, two are real but Debian rates them unimportant, and three are probably real but minor. With the first three, that makes six false of 11.
- **Not run:** the Terraform code was checked but not applied after the Rapid7 server was removed. The lab is gone.

## Decisions so far

| Decision | Reason |
|---|---|
| Google Cloud, not VirtualBox | I already ran a vulnerability management program on VirtualBox. This lab shows I can do the same work on-site and in the cloud |
| Cloud Shell, not the Windows PC | gcloud was crashing on the PC |
| New project, separate from the others | Isolation and clean teardown |
| Scanners on two servers | Rapid7 needs a lot of memory on its own (16 GB minimum). I split the scanners instead of putting everything on one server. It also makes it possible for one scanner server to scan the other. The firewall blocks that today, so it needs a rule first |
| One `scansvc` password on all servers | Easier credentialed scanning. I did not want to enter a different username and password for each server. Trade-off: one leaked password opens every server |
| Fixes run only after approval | A patch can break a service. I approve each fix so someone accountable decides what changes and when, with a rollback ready. It also keeps the result close to the specification I defined |
| Keep Debian 9 on mail, web and file | Approved by Lanre, 2026-12-27. The approved flaws exist in its own packages |
| Out-of-support servers: isolate them. If access is a must, only through a secure server, with approval | Lanre, 2026-12-27. Today the approved path is Google's IAP tunnel, one account only |

## Evidence to save

| Entry | Evidence | Saved |
|---|---|---|
| 2 | Phase 0 check output | [ ] |
| 3 | Billing `OPEN: True` | [ ] |
| 4 | Budget screenshot: projects, amount, alerts | [ ] |
| 5 | Old project check output | [ ] |
| 6 | Checksum and version output | [ ] |
| 7 | Project, quota and network output | [x] |
| 8 | Default network deleted | [x] |

Remove email addresses and billing IDs before saving evidence to the repo.
