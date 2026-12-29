# Business brief

**Lab simulation. Fake data only.** 28 December 2026. One page, for a business owner.

## The short version

Five neglected servers had 190 serious security problems, by the count of our main scanner. By the end of the day that count was zero. A second scanner still showed one, which has no update and was accepted. The four oldest servers are switched off, and the two we still needed were replaced with new ones.

## The situation

The business ran five servers: payroll, database, files, mail and website. They had not been updated for years.

## The problem

Our first scan looked almost clean. It could not log in, so it missed what mattered. When it could log in, it found 190 serious problems on the same servers, the same day. Every one of the ten flaws we were tracking is on the US government's list of flaws that attackers are known to use.

## What we did

| Action | Result |
|---|---|
| Let the scanner log in | Serious findings went from 3 to 190 |
| Used two scanners | Each missed one flaw. Together they missed none |
| Fixed the most dangerous flaws first | All five servers updated the same day |
| Replaced servers that get no more security updates | Database and files moved. Mail and website retired |
| Scanned again | Serious findings are at 0 |

Customer records and shared files were compared before and after the move. They matched.

## What is still a risk

1. **One payroll flaw has no update.** It is in a tool built into Windows. Our second scanner rates it serious. Staff should not open self-extracting files from shared folders.
2. **Payroll's certificate is self-made.** Staff would see a browser warning. It needs a company certificate.
3. **Servers get old again.** Without monthly updates, this comes back.

## What we would need next

- A monthly update window, including a payroll restart.
- A rule that every scan logs in, and that someone checks it did.
- A new home for mail and the website, if the business still needs them.

"Serious" means rated Critical or High by Nessus.
