# Threat model (STRIDE)

**Lab simulation.** Scope: the lab as built on 28 December 2026.

STRIDE is a checklist of six ways a system can be attacked. This page asks what could go wrong with the lab itself. The planted flaws are in [KNOWN-ISSUES.md](../docs/KNOWN-ISSUES.md).

## What needs protecting

| Item | Why |
|---|---|
| The network boundary | It keeps weak servers away from the internet |
| The scanner server | It can reach every weak server |
| The `scansvc` account | It has admin rights on all five servers |
| The Google Cloud account | It controls everything, including the bill |
| Scan reports and logs | Every claim here rests on them |

## Threats

| Type | What could go wrong | What stops it | Status |
|---|---|---|---|
| Spoofing: pretending to be someone | Someone signs in as me | Access is limited to one domain account, through Google's tunnel | In place |
| Spoofing | Someone uses the stolen `scansvc` password | On the Linux servers, it works only from the scanner subnet | In place |
| Tampering: changing something | Old Debian packages are swapped for bad ones. Their signing keys have expired, so signatures were not checked | Servers are isolated and hold fake data | Accepted for this lab |
| Tampering | Someone changes the Terraform state | Private bucket, one user, old versions kept | In place |
| Repudiation: denying an action | Nobody can show who connected or what was blocked | Every firewall rule is logged. A build log records each step | In place |
| Information disclosure: leaking data | A password ends up in code or output | Passwords are generated and kept in Secret Manager | One leak, see below |
| Information disclosure | A weak server sends data out through DNS lookups | Nothing blocked it. Data was fake | Not fixed. Closed when the lab was deleted (R-08) |
| Denial of service: stopping or draining it | A forgotten lab runs up a bill | Nightly stop at 1:00 a.m. and budget alerts | In place |
| Denial of service | A scan crashes a server | Nessus safe checks are on. Clean snapshots exist | In place |
| Elevation of privilege: gaining more access | One broken server is used to attack the others | Weak servers cannot connect to each other or the scanner | Tested |
| Elevation of privilege | A broken server is used to reach Google Cloud | Each server's account has no project permissions | In place |

## What was still open at the end

The lab was deleted on 29 December 2026, so all four ended with it.

1. **DNS lookups from weak servers.** Low risk with fake data. In a real network, use a DNS server that filters and logs.
2. **One password for five servers.** If it leaks, all five are open to anyone on the scanner subnet. See [ADR-004](adr/ADR-004-use-one-scan-password-on-all-servers.md).
3. **The password leaked once.** It was pasted into an AI chat on 28 December. It was not changed, because the lab was isolated and about to be deleted. In a real company it would be changed at once.
4. **One weak password is in the code on purpose.** It is planted flaw D4 on the database server.
