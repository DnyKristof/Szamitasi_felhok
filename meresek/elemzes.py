#!/usr/bin/env python3
"""Summarizes the raw results in eredmenyek/ into the values used in typst/adatok.typ."""
import glob, json, math, os, re
from datetime import datetime

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "eredmenyek"))
NODES = ["k3s-pmx", "k3s-gcp", "k3s-aws"]


def pct(xs, p):
    xs = sorted(xs)
    k = (len(xs) - 1) * p / 100
    lo, hi = math.floor(k), math.ceil(k)
    return xs[lo] + (xs[hi] - xs[lo]) * (k - lo)


def r(x, d=1):
    return None if x is None else round(x, d)


def prom_hist(text, name, labels=""):
    """Cumulative buckets of a Prometheus histogram, summed over series matching `labels`."""
    buckets = {}
    for m in re.finditer(rf'^{name}_bucket{{([^}}]*)}} (\S+)$', text, re.M):
        lab, val = m.group(1), float(m.group(2))
        if labels not in lab:
            continue
        le = float(re.search(r'le="([^"]+)"', lab).group(1).replace("+Inf", "inf"))
        buckets[le] = buckets.get(le, 0) + val
    return sorted(buckets.items())


def hist_quantile(buckets, q):
    total = buckets[-1][1] if buckets else 0
    if total == 0:
        return None
    rank, prev_le, prev_c = q * total, 0.0, 0.0
    for le, c in buckets:
        if c >= rank:
            if math.isinf(le):
                return prev_le
            return prev_le + (le - prev_le) * (rank - prev_c) / (c - prev_c)
        prev_le, prev_c = le, c


def metric(text, name):
    m = re.search(rf"^{name} (\S+)$", text, re.M)
    return float(m.group(1)) if m else None


def ts(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00")).timestamp()


if os.path.isdir("vezerlosik"):
    print("== M4: API latency (ms), client on each node -> local API server")
    pooled = {"get": [], "list": [], "create": []}
    for h in NODES:
        f = f"vezerlosik/api-{h}.json"
        if not os.path.exists(f) or os.path.getsize(f) == 0:
            continue
        d = json.load(open(f))
        for op in pooled:
            pooled[op] += d[op]
            print(f"  {h:8} {op:6} p50 {pct(d[op], 50):7.1f}  p95 {pct(d[op], 95):7.1f}  p99 {pct(d[op], 99):7.1f}")
    for op, xs in pooled.items():
        if xs:
            print(f"  ALL      {op:6} p50 {pct(xs, 50):7.1f}  p95 {pct(xs, 95):7.1f}  p99 {pct(xs, 99):7.1f}  (n={len(xs)})")

    print("== M5: etcd, p99 in ms; window = between the before/after snapshots (M4 load), total = since node start")
    for h in NODES:
        fa, fb = f"vezerlosik/etcd-after-{h}.prom", f"vezerlosik/etcd-before-{h}.prom"
        if not (os.path.exists(fa) and os.path.exists(fb)):
            continue
        a, b = open(fa).read(), open(fb).read()

        def p99(name, labels="", window=True):
            ha = prom_hist(a, name, labels)
            if window:
                hb = dict(prom_hist(b, name, labels))
                ha = [(le, c - hb.get(le, 0)) for le, c in ha]
            q = hist_quantile(ha, 0.99)
            return "-" if q is None else f"{q * 1000:.1f}"

        peers = sorted(set(re.findall(r'etcd_network_peer_round_trip_time_seconds_bucket{To="([^"]+)"', a)))
        rtt = lambda w: ", ".join(f"{p[:8]}:{p99('etcd_network_peer_round_trip_time_seconds', 'To=\"' + p + '\"', w)}" for p in peers)
        print(f"  {h:8} id={metric(a, 'etcd_server_id') or ''} leader={metric(a, 'etcd_server_is_leader'):.0f}"
              f" leader_changes_seen={metric(a, 'etcd_server_leader_changes_seen_total'):.0f}")
        for w, label in ((True, "window"), (False, "total ")):
            print(f"    {label} wal_fsync={p99('etcd_disk_wal_fsync_duration_seconds', '', w)}"
                  f"  commit={p99('etcd_disk_backend_commit_duration_seconds', '', w)}  peer_rtt=[{rtt(w)}]")

    print("== M6: pod start (s), creationTimestamp -> Ready")
    for h in NODES:
        f = f"vezerlosik/podstart-{h}.json"
        if not os.path.exists(f):
            continue
        items = json.load(open(f))["items"]
        d = [ts(next(c["lastTransitionTime"] for c in p["status"]["conditions"] if c["type"] == "Ready"))
             - ts(p["metadata"]["creationTimestamp"]) for p in items]
        first = min(ts(p["metadata"]["creationTimestamp"]) for p in items)
        last = max(ts(next(c["lastTransitionTime"] for c in p["status"]["conditions"] if c["type"] == "Ready")) for p in items)
        print(f"  {h:8} n={len(d)} p50 {pct(d, 50):.1f}  p95 {pct(d, 95):.1f}  max {max(d):.0f}  all ready after {last - first:.0f} s")

if os.path.isdir("alkalmazas"):
    print("== M7: k6 (ms, req/s, failed %)")
    for f in sorted(glob.glob("alkalmazas/k6-*.json"), key=lambda s: (s.split("-")[1:3], int(re.search(r"-(\d+)vu", s).group(1)), s)):
        if os.path.getsize(f) == 0:
            continue
        m = json.load(open(f))
        d = m["http_req_duration"]["values"]
        print(f"  {os.path.basename(f)[3:-5]:22} p50 {d['p(50)']:7.1f}  p95 {d['p(95)']:7.1f}  p99 {d['p(99)']:7.1f}"
              f"  {m['http_reqs']['values']['rate']:7.1f} req/s  failed {m['http_req_failed']['values']['rate'] * 100:.2f}%")
    print("== M8: pgbench")
    for f in sorted(glob.glob("alkalmazas/pgbench-*.txt")):
        t = open(f).read()
        tps = re.search(r"^tps = ([\d.]+)", t, re.M)
        lat = re.search(r"^latency average = ([\d.]+) ms", t, re.M)
        print(f"  {f[19:-4]:6} tps {tps and tps.group(1)}  latency {lat and lat.group(1)} ms")
