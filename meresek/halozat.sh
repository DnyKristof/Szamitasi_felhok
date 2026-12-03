#!/usr/bin/env bash
# M1–M3: RTT/jitter (overlay + public), Tailscale path type, iperf3 throughput.
# Run from a tailnet machine; needs `terraform apply` with benchmark_access = true.
set -euo pipefail
cd "$(dirname "$0")"
OUT=eredmenyek/halozat
mkdir -p "$OUT"
SSH="ssh -o ConnectTimeout=15 -o BatchMode=yes"

PUB_GCP=$(terraform -chdir=.. output -json public_ips | jq -r .gcp)
PUB_AWS=$(terraform -chdir=.. output -json public_ips | jq -r .aws)

# pair  client   overlay-target  public-target
PAIRS=(
  "pmx-gcp k3s-pmx k3s-gcp $PUB_GCP"
  "pmx-aws k3s-pmx k3s-aws $PUB_AWS"
  "gcp-aws k3s-gcp k3s-aws $PUB_AWS"
)

echo "## M1: ping -c 600 -i 0.2 (overlay and public in parallel, ~2 min)"
declare -A JOBS=()
for p in "${PAIRS[@]}"; do
  read -r name client target pub <<<"$p"
  $SSH "toor@$client" "ping -q -c 600 -i 0.2 \$(tailscale ip -4 $target)" >"$OUT/ping-$name-overlay.txt" &
  JOBS[$!]="ping-$name-overlay"
  $SSH "toor@$client" "ping -q -c 600 -i 0.2 $pub" >"$OUT/ping-$name-public.txt" &
  JOBS[$!]="ping-$name-public"
done
FAILED=0
for pid in "${!JOBS[@]}"; do
  if wait "$pid"; then echo "ok     ${JOBS[$pid]}"; else echo "FAILED ${JOBS[$pid]} (exit $?)"; FAILED=1; fi
done
[[ $FAILED == 0 ]] || { echo "M1 failed, stopping" >&2; exit 1; }

echo "## M2: tailscale ping"
for p in "${PAIRS[@]}"; do
  read -r name client target _ <<<"$p"
  $SSH "toor@$client" "tailscale ping -c 10 $target; tailscale status | grep -w $target" >"$OUT/tsping-$name.txt" 2>&1 || true
done

echo "## M3: iperf3 -t 30 -P 4, both directions (one test at a time)"
for h in k3s-pmx k3s-gcp k3s-aws; do
  $SSH "toor@$h" "pkill iperf3 || true; nohup iperf3 -s -D >/dev/null 2>&1"
done
for p in "${PAIRS[@]}"; do
  read -r name client target pub <<<"$p"
  for mode in overlay public; do
    dst=$([[ $mode == overlay ]] && echo "\$(tailscale ip -4 $target)" || echo "$pub")
    echo "iperf3 $name $mode fwd (30 s)"
    $SSH "toor@$client" "iperf3 -J -t 30 -P 4 -c $dst" >"$OUT/iperf-$name-$mode-fwd.json"
    echo "iperf3 $name $mode rev (30 s)"
    $SSH "toor@$client" "iperf3 -J -t 30 -P 4 -R -c $dst" >"$OUT/iperf-$name-$mode-rev.json"
  done
done
for h in k3s-pmx k3s-gcp k3s-aws; do $SSH "toor@$h" "pkill iperf3 || true"; done

echo "## Summary"
for p in "${PAIRS[@]}"; do
  read -r name _ <<<"$p"
  for mode in overlay public; do
    printf '%s %-7s ping: %s\n' "$name" "$mode" "$(grep -E 'rtt|loss' "$OUT/ping-$name-$mode.txt" | tr '\n' ' ')"
    for d in fwd rev; do
      jq -r --arg n "$name $mode $d" '"\($n) iperf: \(.end.sum_received.bits_per_second/1e6 | floor) Mbit/s, retr \(.end.sum_sent.retransmits)"' \
        "$OUT/iperf-$name-$mode-$d.json" 2>/dev/null || echo "$name $mode $d iperf: failed"
    done
  done
  grep -Eo 'via [^ ]+|DERP\([^)]*\)' "$OUT/tsping-$name.txt" | sort | uniq -c | sed "s/^/$name tailscale: /"
done
