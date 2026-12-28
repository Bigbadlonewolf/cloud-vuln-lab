#!/usr/bin/env python3
"""Reads a Nessus HTML 'vulnerabilities by host' report into CSV. For the trial, which has no CSV export."""
import csv, html, re, sys

SEV = ("Critical", "High", "Medium", "Low", "Info")

def rows(text):
    t = re.sub(r"<(script|style).*?</\1>", "", text, flags=re.S)
    t = re.sub(r"</(div|tr|td|h\d|li|p)>|<br/?>", "\n", t)
    lines = [x.strip() for x in html.unescape(re.sub(r"<[^>]+>", "", t)).split("\n") if x.strip()]
    host, stated = None, {}
    i = 0
    while i < len(lines):
        # A host block starts with its address, then five counts, then the severity names.
        if re.fullmatch(r"\d+(\.\d+){3}", lines[i]) and i + 6 < len(lines) and all(x.isdigit() for x in lines[i + 1:i + 6]) and lines[i + 6] == "Critical":
            host = lines[i]; stated[host] = dict(zip(SEV, map(int, lines[i + 1:i + 6]))); i += 11; continue
        if host and lines[i] in SEV and i + 5 < len(lines) and lines[i + 4].isdigit():
            yield host, lines[i], lines[i + 1].rstrip("*"), lines[i + 2], lines[i + 3], lines[i + 4], lines[i + 5]; i += 6; continue
        i += 1
    rows.stated = stated

if __name__ == "__main__":
    data = list(rows(open(sys.argv[1], encoding="utf-8", errors="replace").read()))
    for h, want in rows.stated.items():  # the report's own totals must match what was read
        got = {s: sum(1 for r in data if r[0] == h and r[1] == s) for s in SEV}
        if got != want: sys.exit(f"STOP: {h} report says {want}, read {got}")
    w = csv.writer(sys.stdout); w.writerow(["host", "severity", "cvss3", "vpr", "epss", "plugin", "name"]); w.writerows(data)
    print(f"read {len(data)} findings on {len(rows.stated)} hosts, totals match the report", file=sys.stderr)
