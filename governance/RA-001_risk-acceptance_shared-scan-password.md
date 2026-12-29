# RA-001: Risk acceptance, shared scan password

**Lab simulation. Accepted. Ended on 29 December 2026, when the lab was deleted.**

| | |
|---|---|
| Risk | R-07 in the [risk register](RISK-REGISTER.md) |
| What is accepted | One account, `scansvc`, has admin rights and the same password on all five servers |
| What could happen | Anyone who gets the password can control every server they can reach |
| It already leaked once | It was pasted into an AI chat on 28 December 2026 and was not changed |
| Reason, from Lanre | Easier scanning with a login. He did not want to enter a different username and password for each server |

## Conditions

1. The servers stay isolated, with no external addresses.
2. On the Linux servers, the account works only from the scanner network.
3. The data is fake.
4. The lab is deleted when the work is finished, planned for 28 December 2026.

If any condition stops being true, the password is changed that day.

## In a real company

This would not be accepted. Each server would have its own password, changed on a schedule, and a leak would mean changing it at once.

## Decision

| | |
|---|---|
| Accepted by | Lanre Oluokun |
| Role | Risk owner |
| Date | 28 December 2026 |
| Expires | When the lab is deleted, and no later than 31 December 2026 |
