"""Offline cohort report from Sentry Logs CSV. See PHASE6.md for required columns."""
import argparse
import csv
from collections import defaultdict
from datetime import date, datetime, timezone, timedelta
from pathlib import Path

def report(records, through):
    installs = {}
    sources = {}
    active = defaultdict(set)
    funnel = defaultdict(set)
    for r in records:
        uid = r['anon_id']
        if not uid or r.get("sentry.environment", "production") != "production":
            continue
        event = r["event"]
        if event == "first_open":
            installs[uid] = date.fromisoformat(r["cohort"])
        elif event == "install_attributed":
            sources[uid] = (r["source"],r["campaign"])
        elif event == "active_day":
            active[uid].add(date.fromisoformat(r["play_day"]))
        funnel[event].add(uid)
    groups = defaultdict(set)
    for uid, cohort in installs.items():
        if cohort <= through:
            groups[sources.get(uid,("unattributed",""))].add(uid)
    for group, members in sorted(groups.items()):
        metrics = []
        for age in (1,7,30):
            mature = [u for u in members if installs[u]+timedelta(days=age) <= through]
            hits = sum(installs[u]+timedelta(days=age) in active[u] for u in mature)
            metrics.append(f"{hits}/{len(mature)} ({hits/len(mature):.1%})" if mature else "pending")
        yield [*group,len(members),*[len(members & funnel[e]) for e in ("first_placement","first_fusion","share_sheet_open")],*metrics]

if __name__ == "__main__":
    import sys
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    parser.add_argument("--through", type=date.fromisoformat,default=datetime.now(timezone.utc).date()-timedelta(days=1))
    args = parser.parse_args()
    with args.file.open(encoding="utf-8-sig",newline="") as f:
        rows = csv.DictReader(f)
        missing = set("anon_id event cohort source campaign play_day".split())-set(rows.fieldnames or [])
        if missing:
            parser.error("Missing CSV columns: "+", ".join(sorted(missing)))
        writer=csv.writer(sys.stdout,lineterminator="\n")
        writer.writerow(["source","campaign","new opens","played","fused","opened sharing","D1","D7","D30"])
        writer.writerows(report(rows,args.through))
