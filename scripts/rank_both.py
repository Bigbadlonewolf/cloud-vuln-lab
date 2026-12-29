#!/usr/bin/env python3
"""Ranks Nessus and OpenVAS results in one list. Lab simulation.

Uses the same priority rules as reports/FIX-PLAN.md. Needs only Python 3.

  python3 scripts/rank_both.py             rank both scans, write data/2026-12-28_ranked-both-scanners.csv
  python3 scripts/rank_both.py --check     prove the result, exit 1 if any test fails
  python3 scripts/rank_both.py --threat-data kev.json epss.csv     rebuild data/threat-data.csv
"""
import csv, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NESSUS = ROOT / "scans/credentialed/nessus/2026-12-28_02-nessus-with-login.csv"
OPENVAS = ROOT / "scans/credentialed/openvas/2026-12-28_04-openvas-with-login_qod70.csv"
OLD_PLAN = ROOT / "data/2026-12-28_ranked-findings.csv"
THREAT = ROOT / "data/threat-data.csv"
OUT = ROOT / "data/2026-12-28_ranked-both-scanners.csv"
TIERS = ["P1", "P2", "P3", "P4"]
MISSED = "CVE-2013-3900"
NO_SCORE = {"Critical": 9.0, "High": 7.0, "Medium": 4.0, "Low": 0.1}  # Nessus gave no score: use the bottom of its band
CVE = re.compile(r"CVE-\d{4}-\d{4,}")
ADVISORY = re.compile(r"\b(?:DSA-\d+|DLA-\d+|KB\d+)")
# Words that mean the scanner proved the flaw, not only read a version number.
PROOF = re.compile(r"\bactive check\b|\bbackdoor\b|\bdefault credentials\b|\bbrute force logins?\b|\bremote shell\b|"
                   r"\bcommand execution\b|\brce\b|\bremote execution service\b|\btheft of\b|\bdangerous methods\b|"
                   r"\bit was possible to\b")


def read(path):
    csv.field_size_limit(10**8)
    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        return list(csv.DictReader(f))


def find(pattern, text):
    return set(pattern.findall(text.upper()))


def openvas():
    for r in read(OPENVAS):
        if float(r["QoD"]) < 70:
            continue
        sure = float(r["QoD"]) >= 95
        yield {"ip": r["IP"], "scanner": "OpenVAS", "title": r["NVT Name"], "cvss": float(r["CVSS"] or 0),
               "cves": find(CVE, r["CVEs"]), "advisories": find(ADVISORY, r["NVT Name"]), "confirmed": sure,
               "proven": sure and bool(PROOF.search((r["NVT Name"] + " " + r["Specific Result"]).lower()))}


def nessus(advisory_cves):
    """The trial's report names updates, not CVEs. Look the CVEs up in OpenVAS's text for the same update."""
    for r in read(NESSUS):
        if r["severity"] == "Info":
            continue
        ads, cves = find(ADVISORY, r["name"]), find(CVE, r["name"])
        for a in ads:
            cves |= advisory_cves.get(a, set())
        yield {"ip": r["host"], "scanner": "Nessus", "title": r["name"], "cves": cves,
               "cvss": float(r["cvss3"]) if r["cvss3"] != "N/A" else NO_SCORE[r["severity"]],
               "advisories": ads, "confirmed": True, "proven": bool(PROOF.search(r["name"].lower()))}


def rank(findings):
    assets = {a["ip"]: a for a in read(ROOT / "config/assets.csv")}
    threat = {t["cve"]: t for t in read(THREAT)}
    for f in findings:
        known = [threat[c] for c in f["cves"] if c in threat]
        kev = sorted(t["cve"] for t in known if t["kev"] == "Y")
        epss = max((float(t["epss"]) for t in known), default=0.0)
        if (kev and f["confirmed"]) or f["proven"]: t = 0
        elif f["cvss"] >= 7 or epss >= 0.10: t = 1
        elif f["cvss"] >= 4: t = 2
        else: t = 3
        a = assets[f["ip"]]
        if a["criticality"] == "High": t = max(0, t - 1)  # important servers move up one level
        weight = {"High": 3, "Medium": 2, "Low": 1}[a["criticality"]]
        f.update(tier=TIERS[t], server=a["hostname"], kev=kev, epss=epss,
                 score=round((1000 if kev else 0) + round(epss, 5) * 100 + f["cvss"] * 5 + weight, 2))
    return sorted(findings, key=lambda f: (f["tier"], -f["score"], f["server"], f["title"]))


def both():
    ov = list(openvas())
    lookup = {}
    for f in ov:
        for a in f["advisories"]:
            lookup.setdefault(a, set()).update(f["cves"])
    return rank(ov), rank(ov + list(nessus(lookup)))


def kev_by(rows, scanner):
    return {(f["server"], c) for f in rows if f["scanner"] == scanner for c in f["kev"]}


def make_threat_data(kev_file, epss_file):
    """Keep only the CVEs named in these two scans, so the repo does not carry the full lists."""
    want = set()
    for p in (NESSUS, OPENVAS): want |= find(CVE, Path(p).read_text(encoding="utf-8", errors="replace"))
    kev = {v["cveID"] for v in json.load(open(kev_file))["vulnerabilities"]}
    lines = [x for x in open(epss_file) if not x.startswith("#")]
    epss = {r["cve"]: r["epss"] for r in csv.DictReader(lines)}
    with open(THREAT, "w", newline="") as f:
        w = csv.writer(f); w.writerow(["cve", "kev", "epss"])
        w.writerows([c, "Y" if c in kev else "N", epss.get(c, "0")] for c in sorted(want))


def check(old, new):
    plan = read(OLD_PLAN)
    count = lambda rows: [sum(r["tier"] == t for r in rows) for t in TIERS]
    hit = [f for f in new if MISSED in f["cves"]]
    tests = [
        ("OpenVAS alone gives the same tier counts as the original plan", count(old) == count(plan)),
        ("OpenVAS alone gives the same scores as the original plan",
         sorted(f["score"] for f in old) == sorted(float(r["score"]) for r in plan)),
        (f"OpenVAS alone does not contain {MISSED}", not any(MISSED in f["cves"] for f in old)),
        (f"Both scanners together contain {MISSED}", bool(hit)),
        (f"{MISSED} is ranked P1", bool(hit) and hit[0]["tier"] == "P1"),
    ]
    for name, ok in tests: print("PASS" if ok else "FAIL", name)
    return all(ok for _, ok in tests)


if __name__ == "__main__":
    if sys.argv[1:2] == ["--threat-data"]:
        make_threat_data(*sys.argv[2:4]); sys.exit()
    old, new = both()
    if "--check" in sys.argv:
        sys.exit(0 if check(old, new) else 1)
    with open(OUT, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["rank", "tier", "score", "server", "scanner", "cvss", "highest_epss", "kev_cves", "cves_known", "title"])
        for i, r in enumerate(new, 1):
            w.writerow([i, r["tier"], r["score"], r["server"], r["scanner"], r["cvss"], round(r["epss"], 5),
                        " ".join(r["kev"]), "Y" if r["cves"] else "N", r["title"]])
    ne = [f for f in new if f["scanner"] == "Nessus"]
    print(f"OpenVAS {len(old)} + Nessus {len(ne)} = {len(new)} findings")
    for t in TIERS: print(f"  {t}: {sum(f['tier'] == t for f in new)}")
    print(f"Nessus findings with no CVE that could be looked up: {sum(not f['cves'] for f in ne)}. Ranked by CVSS only.")
    print("KEV flaws that only Nessus reported:")
    for server, cve in sorted(kev_by(new, "Nessus") - kev_by(new, "OpenVAS")):
        i, f = next((i, f) for i, f in enumerate(new, 1) if cve in f["kev"] and f["server"] == server)
        print(f"  {server}  {cve}  {f['tier']}, rank {i} of {len(new)}  {f['title']}")
