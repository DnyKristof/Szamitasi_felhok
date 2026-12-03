#!/usr/bin/env python3
"""M4: client-side API latency against the local API server (run on a node as root)."""
import base64, http.client, json, os, re, ssl, sys, tempfile, time

N = int(sys.argv[1]) if len(sys.argv) > 1 else 200
NODE = os.uname().nodename
NS = "bench"

cfg = open("/etc/rancher/k3s/k3s.yaml").read()
def field(name):
    return base64.b64decode(re.search(rf"{name}: (\S+)", cfg).group(1))

tmp = tempfile.mkdtemp()
paths = {}
for name in ("certificate-authority-data", "client-certificate-data", "client-key-data"):
    paths[name] = os.path.join(tmp, name)
    with open(paths[name], "wb") as f:
        f.write(field(name))
ctx = ssl.create_default_context(cafile=paths["certificate-authority-data"])
ctx.load_cert_chain(paths["client-certificate-data"], paths["client-key-data"])
ctx.check_hostname = False
conn = http.client.HTTPSConnection("127.0.0.1", 6443, context=ctx)


def call(method, path, body=None):
    t = time.perf_counter()
    conn.request(method, path, body=json.dumps(body) if body else None,
                 headers={"Content-Type": "application/json"})
    resp = conn.getresponse()
    resp.read()
    ms = (time.perf_counter() - t) * 1000
    if resp.status >= 300:
        raise SystemExit(f"{method} {path}: HTTP {resp.status}")
    return ms


def pod(i):
    # Unschedulable on purpose: measures the API/etcd path, not the kubelet.
    return {"apiVersion": "v1", "kind": "Pod",
            "metadata": {"name": f"api-{NODE}-{i}", "labels": {"src": NODE}},
            "spec": {"nodeSelector": {"bench": "none"},
                     "containers": [{"name": "p", "image": "rancher/mirrored-pause:3.10.2"}]}}


base = f"/api/v1/namespaces/{NS}/pods"
res = {"node": NODE, "n": N}
res["create"] = [call("POST", base, pod(i)) for i in range(N)]
res["get"] = [call("GET", f"{base}/api-{NODE}-{i}") for i in range(N)]
res["list"] = [call("GET", f"{base}?labelSelector=src%3D{NODE}") for i in range(N)]
print(json.dumps(res))
