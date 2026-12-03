#!/usr/bin/env bash
# M9: hard-stop the Proxmox node (VM 320) and measure API outage, NotReady detection and pod failover.
set -euo pipefail
cd "$(dirname "$0")"
OUT=eredmenyek/hibaturas
mkdir -p "$OUT"
PVE=${PVE:-root@192.168.1.3}
VMID=${VMID:-320}
MAX_DOWN=${MAX_DOWN:-150}
SSH="ssh -o ConnectTimeout=10 -o BatchMode=yes"

# The default kubeconfig points at k3s-pmx, which is about to disappear.
KC=$(mktemp)
sed 's#server: https://[^:]*:6443#server: https://k3s-gcp:6443#' ~/.kube/config-multicloud >"$KC"
export KUBECONFIG=$KC
now() { date +%s.%N; }

kubectl create namespace failover --dry-run=client -o yaml | kubectl apply -f -
kubectl -n failover create configmap probe --dry-run=client -o yaml | kubectl apply -f -
kubectl -n failover apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: victim}
spec:
  replicas: 1
  selector: {matchLabels: {app: victim}}
  template:
    metadata: {labels: {app: victim}}
    spec:
      terminationGracePeriodSeconds: 0
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 100
              preference: {matchExpressions: [{key: cloud, operator: In, values: [proxmox]}]}
      tolerations:
        - {key: node.kubernetes.io/unreachable, operator: Exists, effect: NoExecute, tolerationSeconds: 30}
        - {key: node.kubernetes.io/not-ready, operator: Exists, effect: NoExecute, tolerationSeconds: 30}
      containers: [{name: p, image: rancher/mirrored-pause:3.10.2}]
EOF
kubectl -n failover rollout status deploy/victim --timeout=120s
node=$(kubectl -n failover get pods -l app=victim -o jsonpath='{.items[0].spec.nodeName}')
[[ $node == k3s-pmx ]] || { echo "victim pod is on $node, expected k3s-pmx" >&2; exit 1; }
for h in k3s-pmx k3s-gcp k3s-aws; do
  printf 'leader before: %s=%s\n' "$h" "$($SSH "toor@$h" "curl -s 127.0.0.1:2381/metrics | awk '/^etcd_server_is_leader /{print \$2}'")"
done

: >"$OUT/api.log"; : >"$OUT/node.log"; : >"$OUT/pod.log"
(while :; do t=$(now); if kubectl -n failover annotate configmap probe "t=$t" --overwrite --request-timeout=2s >/dev/null 2>&1; then r=ok; else r=fail; fi; echo "$t $r" >>"$OUT/api.log"; sleep 0.5; done) &
API=$!
(while :; do echo "$(now) $(kubectl get node k3s-pmx -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' --request-timeout=2s 2>/dev/null || echo err)" >>"$OUT/node.log"; sleep 1; done) &
NODE=$!
(while :; do echo "$(now) $(kubectl -n failover get pods -l app=victim -o jsonpath='{range .items[*]}{.spec.nodeName}:{.status.conditions[?(@.type=="Ready")].status}:{.metadata.deletionTimestamp},{end}' --request-timeout=2s 2>/dev/null || echo err)" >>"$OUT/pod.log"; sleep 1; done) &
POD=$!
trap 'kill $API $NODE $POD 2>/dev/null || true' EXIT
sleep 10

echo "stopping VM $VMID (k3s-pmx)"
T0=$(now)
$SSH "$PVE" "qm stop $VMID"
echo "$T0" >"$OUT/t0"

end=$(( $(date +%s) + MAX_DOWN ))
until grep -q "k3s-gcp:True\|k3s-aws:True" <(tail -n1 "$OUT/pod.log") && grep -q " Unknown\| False" "$OUT/node.log" \
      && awk -v t="$T0" '$1 > t && $2 == "fail" {f=1} f && $2 == "ok" {exit 0} END {exit !f}' "$OUT/api.log"; do
  (( $(date +%s) < end )) || { echo "timeout after ${MAX_DOWN}s"; break; }
  sleep 2
done
sleep 5
for h in k3s-gcp k3s-aws; do
  printf 'leader during outage: %s=%s\n' "$h" "$($SSH "toor@$h" "curl -s 127.0.0.1:2381/metrics | awk '/^etcd_server_is_leader /{print \$2}'")"
done

echo "starting VM $VMID again"
T1=$(now)
$SSH "$PVE" "qm start $VMID"
echo "$T1" >"$OUT/t1"
kubectl wait --for=condition=Ready node/k3s-pmx --timeout=600s
echo "$(now)" >"$OUT/t2"
kill $API $NODE $POD 2>/dev/null || true

python3 - "$OUT" <<'EOF'
import sys
out = sys.argv[1]
t0 = float(open(f"{out}/t0").read()); t1 = float(open(f"{out}/t1").read()); t2 = float(open(f"{out}/t2").read())
api = [(float(t) - t0, r) for t, r in (l.split() for l in open(f"{out}/api.log")) if float(t) > t0]
first_fail = next((t for t, r in api if r == "fail"), None)
recovered = next((t for t, r in api if first_fail is not None and t > first_fail and r == "ok"), None)
fails = sum(r == "fail" for t, r in api if recovered is None or t < recovered)
notready = next((float(l.split()[0]) - t0 for l in open(f"{out}/node.log") if float(l.split()[0]) > t0 and l.split()[1] in ("Unknown", "False")), None)
moved = next((float(l.split()[0]) - t0 for l in open(f"{out}/pod.log") if float(l.split()[0]) > t0 and ("k3s-gcp:True" in l or "k3s-aws:True" in l)), None)
fmt = lambda x: "n/a" if x is None else f"{x:.1f}"
print(f"API outage: first failed write at +{fmt(first_fail)} s, writes OK again at +{fmt(recovered)} s ({fails} failed probes)")
print(f"Node NotReady: +{fmt(notready)} s")
print(f"Pod Ready on another node: +{fmt(moved)} s")
print(f"k3s-pmx Ready again {t2 - t1:.1f} s after qm start")
EOF
kubectl delete namespace failover --wait=false
rm -f "$KC"
