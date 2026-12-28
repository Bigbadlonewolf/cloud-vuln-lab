# Network

**Lab simulation.** Built in Google Cloud with Terraform, 27 and 28 December 2026.

![Lab network](lab-network.png)

## Who can talk to whom

| From | To | Allowed? |
|---|---|---|
| Me, through Google's IAP tunnel | Scanner server | Yes, login and scanner pages only |
| Me, through Google's IAP tunnel | Weak servers | Yes, SSH and Remote Desktop only |
| Internet | Any server | No |
| Scanner server | Weak servers | Yes, all ports |
| Scanner server | Internet | Yes, for scanner updates |
| Weak server | Scanner server | No |
| Weak server | Another weak server | No |
| Weak server | Internet | No. Opened only while building or patching |

Every firewall rule writes a log.

## Proof

| Test | Date | Result |
|---|---|---|
| Isolation test with temporary servers, before any weak software | 27 Dec 2026 | 10 of 10 passed |
| File, mail, web and database each tried the internet and another server | 28 Dec 2026 | 8 of 8 blocked |

Payroll was not tested directly. The same rules cover it.

## Known gap

Weak servers can still look up public website names through Google's DNS. Firewall rules cannot block this. It goes in the risk register.
