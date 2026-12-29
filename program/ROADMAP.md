# Roadmap

**Lab simulation.** "Later" items are ideas. No date is promised.

| When | Work | Result |
|---|---|---|
| **Done**, 27 Dec 2026 | Build the network and prove it is isolated | 10 of 10 tests passed |
| **Done**, 28 Dec 2026 | Scan, compare, rank, fix, replace old servers, scan again | 190 serious findings in Nessus down to 0. One High in OpenVAS accepted |
| **Done**, 29 Dec 2026 | Delete the lab | [Proof](../evidence/2026-12-29_lab-deleted.txt) that nothing is left running |
| **Done**, 29 Dec 2026 | Rank the results of both scanners together | [Script](../scripts/rank_both.py) tested on the same scans. It catches the flaw our plan missed |
| **Later** | Check settings against a standard, such as the CIS Benchmarks | Finds the weak settings that both scanners missed |
| **Later** | Give each server its own scan password | One leaked password no longer opens every server |
| **Later** | Send DNS lookups through a server that filters and logs | Closes the one known gap in the network |
| **Later** | Run scans on a schedule | A trend over time instead of one result |
