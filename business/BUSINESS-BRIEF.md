# Business brief

**Lab simulation. Fake data only.** 28 December 2026. One page, for a business owner.

## The short version

We patched four of five servers in one afternoon. The most serious problems on them fell from 46 to 2. The payroll server is being updated now. Four servers are too old to keep and should be replaced.

## The situation

The business runs five servers: payroll, database, files, mail and website. They had not been updated for years.

## The problem

Our first scan looked almost clean. It could not log in, so it missed what mattered. When it could log in, it found 190 serious problems on the same servers, the same day. Every one of the ten flaws we were tracking is on the US government's list of flaws that attackers are known to use.

## What we did

| Action | Result |
|---|---|
| Let the scanner log in | Serious findings went from 3 to 190 |
| Used two scanners | Each missed one flaw. Together they missed none |
| Fixed the most dangerous flaws first | Four servers patched the same day |
| Scanned again | The fixes are confirmed, except one that needs the second scanner |

No service went down for longer than a restart.

## What is still a risk

1. **Payroll.** It holds staff pay data and is not finished.
2. **Four old servers.** The makers no longer send security updates. Patching today does not protect them tomorrow.
3. **Weak settings.** The database needs a password and the shared folder needs a login. Both fixes are approved.

## What we need

- Approval to replace the four old servers. **Given by Lanre, 28 December 2026.**
- A short payroll outage while it restarts.
- A rule that every scan logs in, and that someone checks it did.

"Serious" means rated Critical or High by Nessus.
