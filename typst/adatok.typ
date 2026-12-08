// ============================================================================
//  MÉRÉSI ADATOK – egyetlen helyen, a beszámoló és a prezentáció is innen olvas
// ----------------------------------------------------------------------------
//  Minden `none` érték "kihagyott hely": a táblázatokban szürke kitöltendő
//  mezőként, a diagramokon szaggatott "szellem" oszlopként jelenik meg.
//  Ha beírod a számot (pl. 23.4), a táblázat és a diagram automatikusan frissül.
// ============================================================================

// --- Általános adatok --------------------------------------------------------
#let meta = (
  cim: "Multi-cloud Kubernetes klaszter kialakítása és mérése",
  alcim: "k3s, Tailscale és három felhő: Proxmox VE – Google Cloud – AWS",
  szerzok: ("Rózsa Botond", "Danyi Kristóf"),
  targy: "Számítási és tárolási felhők",
  intezmeny: "MSc – Mérnökinformatikus szak",
  datum: "2026. 12. 08.",
)

// --- Csomópontok -------------------------------------------------------------
#let csomopontok = (
  (id: "pmx", nev: "Proxmox VE", hely: "on-prem (otthoni labor)", vm: "4 vCPU / 8 GB / 64 GB", arch: "amd64"),
  (id: "gcp", nev: "Google Compute Engine", hely: "europe-west3-a (Frankfurt)", vm: "e2-medium 2 vCPU / 4 GB / 30 GB pd-balanced", arch: "amd64"),
  (id: "aws", nev: "AWS (Learner Lab)", hely: "us-east-1 (N. Virginia)", vm: "t3.medium 2 vCPU / 4 GB / 30 GB gp3", arch: "amd64"),
)

// --- 1. Hálózat: ICMP RTT a Tailscale overlay-en (ms) -------------------------
//  pár: (átlag, min, max, jitter=mdev)
#let rtt = (
  "pmx-gcp": (avg: 22.5, min: 21.6, max: 24.6, jitter: 0.36),
  "pmx-aws": (avg: 119.8, min: 119.2, max: 123.6, jitter: 0.28),
  "gcp-aws": (avg: 87.4, min: 86.7, max: 100.9, jitter: 0.68),
)
// ugyanez publikus IP-n (Tailscale nélkül) – az overlay többletköltségéhez
#let rtt-publikus = (
  "pmx-gcp": (avg: 23.3, min: 22.0, max: 26.1, jitter: 0.99),
  "pmx-aws": (avg: 114.3, min: 113.6, max: 115.7, jitter: 0.28),
  "gcp-aws": (avg: 87.5, min: 87.0, max: 101.6, jitter: 0.65),
)
// kapcsolat típusa: "direct" vagy "DERP" (tailscale status / tailscale ping)
#let kapcsolat = (
  "pmx-gcp": "direct", "pmx-aws": "direct", "gcp-aws": "direct",
)

// Áteresztőképesség idősora (Mbit/s): iperf3 overlay, 1 s-os intervallumok (30 s),
// a két irány átlaga – forrás: meresek/eredmenyek/halozat/iperf-*-overlay-{fwd,rev}.json
#let iperf-idosor = (
  "pmx-gcp": (786.5, 801.1, 856.1, 857.8, 869.6, 870.8, 859.8, 873.1, 869.6, 874.1, 864.5, 869.5, 869.9, 858, 875.4, 876.2, 854.9, 880.2, 851.9, 834.8, 817.8, 820.6, 840.8, 799.8, 780.6, 834.8, 823.1, 836.4, 841.2, 852.9),
  "pmx-aws": (133.1, 412.6, 482.2, 525.1, 538.5, 547, 567.4, 568.2, 571.3, 577.6, 567.4, 580.6, 572.1, 583.5, 581.8, 581, 511.6, 437.9, 485.6, 507.9, 535.5, 543.9, 574.5, 583.3, 568.8, 584.3, 464.7, 433, 470, 459),
  "gcp-aws": (315.5, 759.7, 667.9, 694.1, 694.2, 741.3, 717.9, 717.7, 681, 676.9, 674.8, 683.3, 657, 697.5, 705.2, 715, 707.4, 725.9, 731, 763.9, 783.2, 794.9, 820.5, 854.6, 906.2, 923.2, 951.1, 889.2, 788.9, 773.6),
)

// --- 2. Áteresztőképesség: iperf3 TCP (Mbit/s) --------------------------------
//  a két irány átlaga; retr = újraküldések, két irány összesen
#let iperf = (
  "pmx-gcp": (overlay: 845.1, publikus: 862.2, retr: 3545, retr-publikus: 1855),
  "pmx-aws": (overlay: 516.3, publikus: 624.8, retr: 9507, retr-publikus: 4204),
  "gcp-aws": (overlay: 739.1, publikus: 834.6, retr: 4176, retr-publikus: 4264),
)

// --- 3. Kubernetes API késleltetés (ms) --------------------------------------
//  kliensoldali mérés, node-onként 200 kérés a helyi API-szerverre, 3 node összevonva (n = 600)
#let api = (
  get:    (p50: 49.9, p95: 287.5, p99: 289.7),
  list:   (p50: 68.7, p95: 287.8, p99: 302.1),
  create: (p50: 55.5, p95: 153.8, p99: 252.0),
)

// node-onkénti mediánok (ms), n = 200 / művelet – forrás: meresek/eredmenyek/vezerlosik/api-k3s-*.json
//  r-leader: RTT az API-szerver node-ja és az etcd leader (PMX) között; fsync: WAL fsync p99 (ms)
#let api-node = (
  pmx: (r-leader: 0,     get: 24.2,  list: 30.9,  create: 27.6,  fsync: 12.2),
  gcp: (r-leader: 22.5,  get: 49.9,  list: 68.5,  create: 55.3,  fsync: 6.5),
  aws: (r-leader: 119.8, get: 146.3, list: 160.4, create: 151.8, fsync: 7.3),
)

// --- 4. etcd metrikák (ms)---------------------------------------------------
//  a leader (PMX) értékei az M4 mérés ablakában; peer RTT: leader → GCP / AWS (2×-es hisztogram-vödrök)
#let etcd = (wal-fsync-p99: 12.2, commit-p99: 6.6, peer-rtt-p99: "≈101 / ≈405", leader-valtas: 0)

// --- 5. Pod indítási idő (s): ütemezéstől Ready állapotig ---------------------
//  medián, node-onként 100 pause pod
#let pod-start = (pmx: 1.0, gcp: 19.0, aws: 19.0)

// --- 6. Alkalmazás: webapp + PostgreSQL, k6 terheléses teszt -------------------
//  P1 = web és DB ugyanazon a node-on, P2 = web és DB különböző felhőben
#let http = (
  "P1": (p50: 647.7, p95: 1049.6, p99: 1201.8, rps: 73.9, hiba: 0),
  "P2": (p50: 861.7, p95: 896.8, p99: 1088.9, rps: 57.3, hiba: 0),
)

// áteresztés a párhuzamos virtuális felhasználók (VU) függvényében (req/s)
#let vu-szintek = (1, 5, 10, 25, 50, 100)
#let skala = (
  "P1": (7.2, 35.0, 66.4, 73.7, 74.0, 72.8),
  "P2": (1.2, 5.8, 11.6, 28.2, 55.3, 99.6),
)

// --- 7. pgbench (TPS és átlagos késleltetés ms) ------------------------------
#let pgbench = (
  "P1": (tps: 1459.9, lat: 6.6),
  "P2": (tps: 11.2, lat: 888.6),
)

// --- 8. Hibatűrés: a Proxmox node (etcd leader) leállítása (s) ------------------
#let failover = (api-kiesés: 6.2, node-notready: 83.5, pod-ujraindulas: 118.0)

// --- 0. Telepítés: terraform apply → minden node Ready (perc) -------------------
#let telepites = (
  apply: 0.6,         // a terraform apply futásideje (erőforrások létrehozása)
  pmx-ready: 0.8,     // a k3s-pmx node Ready állapotba kerülése az apply kezdetétől
  gcp-ready: 3.1,     // külön apply-jal került be, a GCE-példány létrehozásától mérve
  aws-ready: 3.0,
  erőforrás: 23,     // a terraform plan szerint létrehozott erőforrások száma (db)
)
