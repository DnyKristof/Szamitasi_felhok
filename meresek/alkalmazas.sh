#!/usr/bin/env bash
# M7–M8: k6 and pgbench. Web app and clients run on k3s-aws; the DB is on PMX (P2) or on AWS (P1).
set -euo pipefail
cd "$(dirname "$0")"
OUT=eredmenyek/alkalmazas
mkdir -p "$OUT"
export KUBECONFIG=${KUBECONFIG:-~/.kube/config-multicloud}
SSH="ssh -o ConnectTimeout=15 -o BatchMode=yes"
TOPO=${TOPO:-A}
VU_LEVELS=(1 5 10 25 50 100)

wait_pod() { # $1 = pod name; waits until it exists and is Ready
  until kubectl -n demo get pod "$1" >/dev/null 2>&1; do sleep 2; done
  kubectl -n demo wait --for=condition=Ready "pod/$1" --timeout=300s
}

place() { # $1 = cloud label for the database
  echo "placing DB on $1, web app on aws"
  kubectl -n demo patch deploy demo-app --type merge -p '{"spec":{"template":{"spec":{"nodeSelector":{"cloud":"aws"}}}}}'
  kubectl -n demo patch svc demo-app --type merge -p '{"spec":{"externalTrafficPolicy":"Local"}}'
  if [[ $(kubectl -n demo get sts postgres -o jsonpath='{.spec.template.spec.nodeSelector.cloud}') != "$1" ]]; then
    # local-path volumes cannot move between nodes, so the database starts empty on the new node.
    kubectl -n demo scale sts postgres --replicas=0
    kubectl -n demo wait --for=delete pod/postgres-0 --timeout=120s || true
    kubectl -n demo delete pvc data-postgres-0 --wait=true
    kubectl -n demo patch sts postgres --type merge -p "{\"spec\":{\"template\":{\"spec\":{\"nodeSelector\":{\"cloud\":\"$1\"}}}}}"
    kubectl -n demo scale sts postgres --replicas=1
  fi
  wait_pod postgres-0
  # The app creates its table at startup, so restart it after the database moved.
  kubectl -n demo rollout restart deploy/demo-app
  kubectl -n demo rollout status deploy/demo-app --timeout=300s
  kubectl -n demo get pods -o wide --no-headers | awk '{print "  " $1, $2, $7}'
}

run_k6() { # $1 = case, $2 = VUs, $3 = duration
  echo "k6 $1: $2 VU, $3"
  $SSH toor@k3s-aws "k6 run -q -e URL=http://\$(tailscale ip -4):30080/ -e VUS=$2 -e DURATION=$3 - && cat /tmp/k6-summary.json" \
    <k6.js >"$OUT/k6-$1-$2vu-$3.json"
  jq -r '"  p50 \(.http_req_duration.values["p(50)"]|round) ms, p99 \(.http_req_duration.values["p(99)"]|round) ms, \(.http_reqs.values.rate*10|round/10) req/s, failed \(.http_req_failed.values.rate*1000|round/10)%"' \
    "$OUT/k6-$1-$2vu-$3.json"
}

run_pgbench() { # $1 = case
  echo "pgbench $1: init -s 10, then -c 10 -T 120"
  kubectl -n demo delete pod pgbench --ignore-not-found --wait=true
  kubectl -n demo apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata: {name: pgbench}
spec:
  restartPolicy: Never
  nodeSelector: {cloud: aws}
  containers:
    - name: pgbench
      image: postgres:17-alpine
      command: [sh, -c, "pgbench -h postgres -U demo -i -s 10 -q demo && pgbench -h postgres -U demo -c 10 -j 2 -T 120 -P 10 demo"]
      env:
        - name: PGPASSWORD
          valueFrom: {secretKeyRef: {name: postgres, key: password}}
EOF
  local phase=""
  until [[ $phase == Succeeded || $phase == Failed ]]; do
    sleep 10
    phase=$(kubectl -n demo get pod pgbench -o jsonpath='{.status.phase}')
  done
  kubectl -n demo logs pgbench >"$OUT/pgbench-$1.txt"
  grep -E '^(tps|latency average)' "$OUT/pgbench-$1.txt" | sed 's/^/  /' || true
  kubectl -n demo delete pod pgbench --wait=false
  [[ $phase == Succeeded ]] || { echo "pgbench $1 failed, see $OUT/pgbench-$1.txt" >&2; exit 1; }
}

for c in P2 P1; do
  db=$([[ $c == P1 ]] && echo aws || echo proxmox)
  echo "## $TOPO-$c"
  place "$db"
  echo "## M7 $TOPO-$c: throughput per VU level (30 s each)"
  for v in "${VU_LEVELS[@]}"; do run_k6 "$TOPO-$c" "$v" 30s; done
  echo "## M7 $TOPO-$c: 50 VU, 5 min"
  run_k6 "$TOPO-$c" 50 5m
  echo "## M8 $TOPO-$c: pgbench"
  run_pgbench "$TOPO-$c"
done

echo "## restore: DB on proxmox, web app on all nodes"
place proxmox
kubectl -n demo patch deploy demo-app --type json -p '[{"op":"remove","path":"/spec/template/spec/nodeSelector"}]'
kubectl -n demo patch svc demo-app --type merge -p '{"spec":{"externalTrafficPolicy":"Cluster"}}'
kubectl -n demo rollout status deploy/demo-app --timeout=300s
echo "done"
