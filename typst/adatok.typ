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
  szerzok: ("Rózsa Botond", "Második Szerző"),   // ← a második nevet írd át
  targy: "Számítási és tárolási felhők",
  intezmeny: "MSc – Mérnökinformatikus szak",
  datum: "2026. december",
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
  "pmx-gcp": (avg: none, min: none, max: none, jitter: none),
  "pmx-aws": (avg: none, min: none, max: none, jitter: none),
  "gcp-aws": (avg: none, min: none, max: none, jitter: none),
)
// ugyanez publikus IP-n (Tailscale nélkül) – az overlay többletköltségéhez
#let rtt-publikus = (
  "pmx-gcp": none, "pmx-aws": none, "gcp-aws": none,
)
// kapcsolat típusa: "direct" vagy "DERP" (tailscale status / tailscale ping)
#let kapcsolat = (
  "pmx-gcp": none, "pmx-aws": none, "gcp-aws": none,
)

// RTT idősor (ms), pl. 60 perc, percenként egy átlag. none → helykitöltő
#let rtt-idosor = (
  "pmx-gcp": none,
  "pmx-aws": none,
  "gcp-aws": none,
)

// --- 2. Áteresztőképesség: iperf3 TCP (Mbit/s) --------------------------------
#let iperf = (
  "pmx-gcp": (overlay: none, publikus: none, retr: none),
  "pmx-aws": (overlay: none, publikus: none, retr: none),
  "gcp-aws": (overlay: none, publikus: none, retr: none),
)

// --- 3. Kubernetes API késleltetés (ms) --------------------------------------
//  A = 3× (server+agent egy node-on, beágyazott etcd)
//  B = 1 server + 2 agent (kine / SQLite)
#let api = (
  A: (
    get:    (p50: none, p95: none, p99: none),
    list:   (p50: none, p95: none, p99: none),
    create: (p50: none, p95: none, p99: none),
  ),
  B: (
    get:    (p50: none, p95: none, p99: none),
    list:   (p50: none, p95: none, p99: none),
    create: (p50: none, p95: none, p99: none),
  ),
)

// --- 4. etcd / datastore metrikák (ms) ----------------------------------------
#let etcd = (
  A: (wal-fsync-p99: none, commit-p99: none, peer-rtt-p99: none, leader-valtas: none),
  B: (wal-fsync-p99: none, commit-p99: none, peer-rtt-p99: none, leader-valtas: none),
)

// --- 5. Pod indítási idő (s): ütemezéstől Ready állapotig ---------------------
#let pod-start = (
  A: (pmx: none, gcp: none, aws: none),
  B: (pmx: none, gcp: none, aws: none),
)

// --- 6. Alkalmazás: webapp + PostgreSQL, k6 terheléses teszt -------------------
//  P1 = web és DB ugyanazon a node-on, P2 = web és DB különböző felhőben
#let http = (
  "A-P1": (p50: none, p95: none, p99: none, rps: none, hiba: none),
  "A-P2": (p50: none, p95: none, p99: none, rps: none, hiba: none),
  "B-P1": (p50: none, p95: none, p99: none, rps: none, hiba: none),
  "B-P2": (p50: none, p95: none, p99: none, rps: none, hiba: none),
)

// áteresztés a párhuzamos virtuális felhasználók (VU) függvényében (req/s)
#let vu-szintek = (1, 5, 10, 25, 50, 100)
#let skala = (
  "A-P1": none, "A-P2": none, "B-P1": none, "B-P2": none,
)

// --- 7. pgbench (TPS és átlagos késleltetés ms) ------------------------------
#let pgbench = (
  "P1": (tps: none, lat: none),
  "P2": (tps: none, lat: none),
)

// --- 8. Hibatűrés: egy node leállítása (s) -----------------------------------
#let failover = (
  A: (api-kiesés: none, node-notready: none, pod-ujraindulas: none),
  B: (api-kiesés: none, node-notready: none, pod-ujraindulas: none),
)

// --- 0. Telepítés: terraform apply → minden node Ready (perc) -------------------
#let telepites = (
  apply: none,        // a terraform apply futásideje (erőforrások létrehozása)
  pmx-ready: none,    // a k3s-pmx node Ready állapotba kerülése az apply kezdetétől
  gcp-ready: none,
  aws-ready: none,
  erőforrás: none,    // a terraform plan szerint létrehozott erőforrások száma (db)
)
