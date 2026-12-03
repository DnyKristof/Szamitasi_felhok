#!/usr/bin/env bash
# M4–M6: API latency per node, etcd metrics, pod start time. Run from a tailnet machine.
set -euo pipefail
cd "$(dirname "$0")"
OUT=eredmenyek/vezerlosik
mkdir -p "$OUT"
export KUBECONFIG=${KUBECONFIG:-~/.kube/config-multicloud}
SSH="ssh -o ConnectTimeout=15 -o BatchMode=yes"
NODES=(k3s-pmx k3s-gcp k3s-aws)
PODS=${PODS:-100}

etcd_snapshot() {
  for h in "${NODES[@]}"; do
    $SSH "toor@$h" "curl -sf 127.0.0.1:2381/metrics" >"$OUT/etcd-$1-$h.prom"
    printf '%s %s leader=%s\n' "$1" "$h" "$(grep -E '^etcd_server_is_leader ' "$OUT/etcd-$1-$h.prom" | awk '{print $2}')"
  done
}

echo "## M5: etcd metrics before"
etcd_snapshot before

echo "## M4: API latency, ${N:-200} x CREATE/GET/LIST per node against its local API server"
kubectl create namespace bench --dry-run=client -o yaml | kubectl apply -f -
for h in "${NODES[@]}"; do
  echo "api bench on $h"
  $SSH "toor@$h" "sudo python3 - ${N:-200}" <api_bench.py >"$OUT/api-$h.json"
done
# One deletecollection call; the namespace controller alone needs minutes for 600 pods.
kubectl -n bench delete pods --all --wait=false >/dev/null
kubectl delete namespace bench --wait=true

echo "## M5: etcd metrics after"
etcd_snapshot after

echo "## M6: pod start, $PODS pause pods per node (one node at a time)"
kubectl create namespace podstart --dry-run=client -o yaml | kubectl apply -f -
for h in "${NODES[@]}"; do
  echo "pod start on $h"
  for i in $(seq 1 "$PODS"); do
    cat <<EOF
---
apiVersion: v1
kind: Pod
metadata: {name: start-$h-$i, labels: {bench: podstart, node: $h}}
spec:
  nodeSelector: {kubernetes.io/hostname: $h}
  terminationGracePeriodSeconds: 0
  containers: [{name: p, image: rancher/mirrored-pause:3.10.2, resources: {requests: {cpu: 1m, memory: 4Mi}}}]
EOF
  done | kubectl -n podstart apply -f - >/dev/null
  kubectl -n podstart wait --for=condition=Ready pod -l node=$h --timeout=600s >/dev/null
  kubectl -n podstart get pods -l node=$h -o json >"$OUT/podstart-$h.json"
  kubectl -n podstart delete pods -l node=$h --wait=true >/dev/null
done
kubectl delete namespace podstart --wait=true
echo "done"
