// ============================================================================
//  Multi-cloud Kubernetes klaszter – prezentáció (16:9)
//  Fordítás:  typst compile prezentacio.typ
// ============================================================================
#import "adatok.typ": *
#import "diagramok.typ": *

#set document(title: meta.cim + " – prezentáció", author: meta.szerzok)
#set text(lang: "hu", font: "Noto Sans", size: 17pt, fill: szin.sotet)
#set par(justify: false, leading: 0.6em)
#show raw: set text(font: "Fira Code")
#set list(marker: text(fill: szin.ts)[▸], spacing: 0.75em)

#set page(
  width: 33.867cm, height: 19.05cm, margin: (x: 1.8cm, top: 2.9cm, bottom: 1.7cm),
  header: none,
  footer: context {
    set text(size: 10pt, fill: szin.szurke)
    grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      [#text(fill: szin.kek, weight: "bold", meta.cim) #h(0.6em)·#h(0.6em) #meta.szerzok.join(" · ")],
      box(fill: szin.kek, inset: (x: 8pt, y: 4pt), radius: 3pt, text(fill: white, weight: "bold")[#counter(page).display() / #counter(page).final().first()]),
    )
  },
)

// --- Diasablonok ---------------------------------------------------------------
#let fejlec(cim, szakasz: none) = place(top + left, dx: -1.8cm, dy: -2.9cm, block(width: 33.867cm, height: 2.3cm, {
  place(left + horizon, dx: 1.8cm, {
    if szakasz != none { text(size: 11pt, fill: szin.ts, weight: "bold", tracking: 1.5pt, upper(szakasz)); linebreak() }
    text(size: 25pt, weight: "bold", cim)
  })
  place(bottom + left, dx: 1.8cm, grid(columns: (2cm, 2cm, 2cm, 2cm), rows: 3pt,
    rect(width: 100%, height: 3pt, fill: szin.pmx), rect(width: 100%, height: 3pt, fill: szin.gcp),
    rect(width: 100%, height: 3pt, fill: szin.aws), rect(width: 100%, height: 3pt, fill: szin.ts)))
}))

#let dia(cim, szakasz: none, body) = page({
  fejlec(cim, szakasz: szakasz)
  body
})

#let kartya(cim, szin-k: szin.kek, magassag: auto, body) = block(width: 100%, height: magassag, fill: szin.halvany, radius: 6pt, inset: 14pt,
  stroke: (top: 3pt + szin-k), {
    text(weight: "bold", fill: szin-k, size: 15pt, cim)
    v(0.3em)
    set text(size: 14pt)
    body
  })

#let ures(v) = if v == none { box(fill: szin.halvany, inset: (x: 8pt, y: 2pt), radius: 2pt, text(fill: szin.szurke)[…]) } else [#v]

// ============================================================================
//  1. Címdia
// ============================================================================
#page(footer: none, margin: 0pt, fill: szin.sotet, {
  set text(fill: white)
  grid(columns: (1.05fr, 1fr), rows: 100%,
    block(inset: (left: 2cm, right: 0.5cm, y: 2.2cm), height: 100%, {
      text(size: 12pt, tracking: 2pt, fill: szin.ts.lighten(45%), upper(meta.targy))
      v(1.6cm)
      text(size: 34pt, weight: "bold", meta.cim)
      v(0.4cm)
      text(size: 16pt, fill: white.darken(20%), meta.alcim)
      v(1fr)
      grid(columns: (2cm, 2cm, 2cm, 2cm), rows: 4pt,
        rect(width: 100%, height: 4pt, fill: szin.pmx), rect(width: 100%, height: 4pt, fill: szin.gcp),
        rect(width: 100%, height: 4pt, fill: szin.aws), rect(width: 100%, height: 4pt, fill: szin.ts))
      v(0.5cm)
      text(size: 16pt, weight: "bold", meta.szerzok.join("  ·  "))
      linebreak()
      text(size: 12pt, fill: white.darken(30%))[#meta.intezmeny · #meta.datum]
    }),
    block(fill: white, height: 100%, width: 100%, inset: 0.8cm, align(center + horizon, scale(88%, reflow: true, architektura()))),
  )
})
#counter(page).update(1)

// ============================================================================
#dia([Motiváció és célkitűzés], szakasz: "Bevezetés")[
  #grid(columns: (1.1fr, 1fr), gutter: 1.2cm,
    [
      - *Multi-cloud:* vendor lock-in elkerülése, rendelkezésre állás, költség, adatszuverenitás @petcu2013multicloud
      - A Kubernetes klasztereket szinte mindig *egy régión belül* építik – a vezérlősík (etcd/Raft) érzékeny a késleltetésre @ongaro2014raft
      - *Kérdés:* mi történik, ha három különböző szolgáltató egy-egy VM-jéből építünk *egyetlen* klasztert?
      - Oktatási és próbakvóták (AWS Academy, Google Cloud kredit) + otthoni Proxmox → szinte költségmentes kapacitás
    ],
    kartya([Célok], szin-k: szin.ts)[
      + Irodalmi áttekintés: multi-cloud, k3s, overlay hálózatok
      + Klaszter Terraformmal: *k3s + Tailscale*, cloud-init
      + Két topológia mérése:\ *A:* 3 × master+worker \ *B:* 1 master + 2 worker
      + Webapp + PostgreSQL: az elhelyezés hatása
    ],
  )
]

// ============================================================================
#dia([Háttér: Kubernetes, etcd és Raft], szakasz: "Irodalom")[
  #grid(columns: (1fr, 1fr, 1fr), gutter: 0.8cm, rows: 11.2cm,
    kartya([Kubernetes @burns2016borg], szin-k: szin.kek, magassag: 100%)[
      - *Control plane:* kube-apiserver, etcd, scheduler, controller-manager
      - *Worker:* kubelet, containerd, kube-proxy, CNI
      - Minden vezérlőhurok az API szerveren keresztül ír/olvas → API-késleltetés = reakcióidő
    ],
    kartya([etcd és Raft @ongaro2014raft], szin-k: szin.gcp, magassag: 100%)[
      - Leader replikál, *többségi* visszaigazolás után commit
      - $t_"írás" gt.eq R_"min" + t_"fsync"$
      - 3 tagból 1 kiesése tolerálható
      - Írás *és* konzisztens olvasás is a leaderen át (ReadIndex) @k8sapiconcepts
      - etcd: 100/1000 ms, *k3s: 500/5000 ms* heartbeat/választás @k3ssource
    ],
    kartya([Kapcsolódó munkák], szin-k: szin.pmx, magassag: 100%)[
      - *Multi-cluster:* Karmada, Liqo, KubeFed @karmada @iorio2022liqo
      - *Stretched cluster:* egy vezérlősík, sok helyszín – ritkán vizsgált
      - k3s a könnyűsúlyú disztribúciók élmezőnyében @koziolek2023lightweight @bohm2021profiling
    ],
  )
]

// ============================================================================
#dia([k3s és Tailscale], szakasz: "Irodalom")[
  #grid(columns: (1fr, 1fr), gutter: 1cm, rows: 11.2cm,
    kartya([k3s – könnyűsúlyú Kubernetes @k3sdocs], szin-k: szin.kek, magassag: 100%)[
      - Egyetlen ~70 MB-os bináris, CNCF-tanúsított
      - *kine*: 1 szerver → SQLite; `--cluster-init` → beágyazott etcd
      - Beépítve: Flannel (VXLAN), CoreDNS, Traefik, local-path
      - `server` = control plane + worker, `agent` = worker
      - Új szerver előbb *learner* (nem szavaz), majd előléptetés @etcdlearner
    ],
    kartya([Tailscale – WireGuard mesh @donenfeld2017wireguard], szin-k: szin.ts, magassag: 100%)[
      - WireGuard: Curve25519 + ChaCha20-Poly1305, UDP, kernelszintű
      - Koordinációs szerver csak kulcsot és végpontot oszt
      - NAT-átjárás STUN-nal; ha nem megy → *DERP relé* @tailscale2020nat
      - Stabil `100.x.y.z` cím a `tailscale0`-n → k3s `--node-ip`
      - MTU 1280 → pod-hálózat 1230 (VXLAN)
    ],
  )
]

// ============================================================================
#dia([Architektúra: három felhő, három VM], szakasz: "Rendszerterv")[
  #grid(columns: (1.35fr, 1fr), gutter: 0.8cm, align: horizon,
    align(center, scale(112%, reflow: true, architektura(hossz: 0.82cm))),
    {
      set text(size: 14pt)
      table(columns: (auto, 1fr), stroke: none, inset: 6pt,
        fill: (_, y) => if calc.odd(y) { szin.halvany } else { white },
        ..csomopontok.map(c => (
          text(weight: "bold", fill: felho-szin(c.id), c.nev),
          [#c.vm \ #text(size: 11pt, fill: szin.szurke)[#c.hely · #c.arch]],
        )).flatten(),
      )
      v(0.4em)
      text(size: 13pt)[Ubuntu 24.04 · minden node k3s server · K8s portok csak a `tailscale0`-n · AWS a Learner Lab miatt `us-east-1` → transzatlanti RTT]
    },
  )
]

// ============================================================================
#dia([Két vizsgált topológia], szakasz: "Rendszerterv")[
  #align(center, scale(165%, reflow: true, topologiak()))
  #v(0.3cm)
  #grid(columns: (1fr, 1fr), gutter: 1cm,
    [*A:* HA vezérlősík, 1 node kiesését túléli – de minden írás felhőközi Raft-kör.],
    [*B:* lokális SQLite-írás, egyszerű – de a master *egyetlen hibapont*.],
  )
]

// ============================================================================
#dia([Infrastruktúra kódként: Terraform], szakasz: "Megvalósítás")[
  #grid(columns: (1.7fr, 1fr), gutter: 0.6cm, align: horizon,
    align(center, scale(112%, reflow: true, terraform-felepites())),
    {
      set text(size: 14pt)
      kartya([Egy `terraform apply` = teljes klaszter], szin-k: szin.kek)[
        - 3 provider: `bpg/proxmox`, `hashicorp/aws`, `hashicorp/google` (+ opcionális `oracle/oci`)
        - Közös `cloud-init.tf`: egy sablonból node-onkénti user data
        - k3s token: `random_password` – nincs kézi titok
        - Titkok: `secrets.auto.tfvars` (gitignore, `sensitive`)
        - Tűzfal: csak SSH (`admin_cidr`) + UDP 41641
        - ≈ 5–10 perc a 3 Ready node-ig
      ]
    },
  )
]

// ============================================================================
#dia([Bootstrap: cloud-init → Tailscale → k3s], szakasz: "Megvalósítás")[
  #align(center, scale(150%, reflow: true, bootstrap-folyamat()))
  #v(0.5cm)
  #grid(columns: (1.2fr, 1fr), gutter: 0.8cm,
    block(fill: rgb("#f6f8fa"), inset: 12pt, radius: 6pt, stroke: (left: 3pt + szin.ts), width: 100%, {
      set text(size: 10.5pt)
      ```yaml
      # /etc/rancher/k3s/config.yaml (bootstrap.sh.tftpl)
      cluster-init: true            # csak k3s-pmx
      server: "https://$INIT_IP:6443"  # többi node
      node-ip: "$NODE_IP"           # tailscale ip -4
      flannel-iface: tailscale0
      node-label: ["topology.kubernetes.io/region=${provider}"]
      disable: ["traefik"]
      ```
    }),
    {
      set text(size: 13pt)
      kartya([Platform-sajátosságok], szin-k: szin.gcp)[
        - *Proxmox:* LVM gyökér → kézi `lvextend`; snippet SSH-n
        - *GCP:* `europe-west3-a`, e2-medium, user data a `user-data` metaadatban
        - *AWS Learner Lab:* `us-east-1`, IMDSv2, munkamenet végén leáll
      ]
    },
  )
]

// ============================================================================
#dia([Üzemeltetés és biztonság], szakasz: "Megvalósítás")[
  #grid(columns: (1fr, 1fr, 1fr), gutter: 0.8cm, rows: 10.5cm,
    kartya([„B” topológia], szin-k: szin.kek, magassag: 100%)[
      - A Terraform alapból *3 × server*
      - „B”-hez: `role` mező a node-leírásban
      - agent: `sh -s - agent`, nincs `cluster-init`
      - Csere: `terraform apply -replace=...`
    ],
    kartya([Learner Lab = hibateszt], szin-k: szin.aws, magassag: 100%)[
      - Munkamenet vége → AWS node leáll
      - A többség megmarad (PMX + GCP)
      - Lemezen lévő állapot → automatikus visszacsatlakozás
    ],
    kartya([Titkok], szin-k: szin.gcp, magassag: 100%)[
      - Tailscale-kulcs + k3s token a user data-ban és a state-ben
      - Lejáró auth kulcs, védett state
      - cloud-init csak első indításkor fut → node csere
    ],
  )
]

// ============================================================================
#dia([Tesztalkalmazás és mérési módszertan], szakasz: "Módszertan")[
  #align(center, scale(150%, reflow: true, meresi-folyamat()))
  #v(0.6cm)
  #grid(columns: (1fr, 1fr), gutter: 1cm,
    kartya([Alkalmazás], szin-k: szin.aws)[
      - *webapp:* FastAPI REST, 2 replika
      - *db:* PostgreSQL 16 StatefulSet, local-path PV
      - *P1:* web + DB ugyanazon node-on (AWS)
      - *P2:* web AWS-en, DB a Proxmoxon
    ],
    kartya([Eszközök], szin-k: szin.kek)[
      - `ping`, `mtr`, `iperf3`, `tailscale ping`
      - Prometheus: `apiserver_request_duration_seconds`, etcd metrikák
      - k6 (1–100 VU) @k6docs, `pgbench`
      - 3 ismétlés, p50 / p95 / p99
    ],
  )
]

// ============================================================================
#dia([Hálózat: késleltetés és jitter], szakasz: "Eredmények")[
  #grid(columns: (1fr, 1.6fr), gutter: 1cm, align: horizon,
    align(center, scale(150%, reflow: true, rtt-hoterkep(rtt, hossz: 0.75cm))),
    scale(145%, reflow: true, vonaldiagram(rtt-idosor, x-cimke: [idő (perc)], y-cimke: [RTT (ms)], w: 11, h: 4.4, hossz: 0.7cm)),
  )
  #v(0.3cm)
  #set text(size: 14pt)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm,
    ..(("pmx-gcp", "PMX ↔ GCP"), ("pmx-aws", "PMX ↔ AWS"), ("gcp-aws", "GCP ↔ AWS")).map(((k, n)) =>
      block(fill: szin.halvany, radius: 5pt, inset: 10pt, width: 100%)[
        *#n* \ RTT #ures(rtt.at(k).avg) ms · jitter #ures(rtt.at(k).jitter) ms \
        iperf3 #ures(iperf.at(k).overlay) Mbit/s · #ures(kapcsolat.at(k))
      ]),
  )
]

// ============================================================================
#dia([Vezérlősík: Kubernetes API késleltetés], szakasz: "Eredmények")[
  #let api-ertekek = ("get", "list", "create").map(m => (api.A.at(m).p50, api.A.at(m).p99, api.B.at(m).p50, api.B.at(m).p99))
  #grid(columns: (1.7fr, 1fr), gutter: 1cm, align: horizon,
    scale(150%, reflow: true, oszlopdiagram(("GET pod", "LIST pods", "CREATE pod"), ("A – p50", "A – p99", "B – p50", "B – p99"), api-ertekek,
      y-cimke: [késleltetés (ms)], w: 16, h: 7.5, hossz: 0.66cm)),
    kartya([etcd („A”)], szin-k: szin.gcp)[
      WAL fsync p99: #ures(etcd.A.wal-fsync-p99) ms \
      commit p99: #ures(etcd.A.commit-p99) ms \
      peer RTT p99: #ures(etcd.A.peer-rtt-p99) ms \
      leader-váltás: #ures(etcd.A.leader-valtas)
      #v(0.6em)
      #text(size: 12pt, fill: szin.szurke)[Várakozás: „A”-ban CREATE és GET is ≥ 1 PMX–GCP RTT; az AWS API-szerverén vagy AWS-leaderrel ≥ 1 transzatlanti RTT.]
    ],
  )
]

// ============================================================================
#dia([Alkalmazás: webapp + PostgreSQL], szakasz: "Eredmények")[
  #let esetek = ("A-P1", "A-P2", "B-P1", "B-P2")
  #grid(columns: (1fr, 1fr), gutter: 1cm, align: horizon,
    scale(150%, reflow: true, oszlopdiagram(esetek, ("p50", "p95", "p99"), esetek.map(e => (http.at(e).p50, http.at(e).p95, http.at(e).p99)),
      y-cimke: [válaszidő (ms)], w: 12, h: 7, hossz: 0.66cm, szinek: (szin.pmx, szin.kek, szin.gcp))),
    scale(150%, reflow: true, vonaldiagram(skala, x: vu-szintek, x-cimke: [VU (log)], y-cimke: [req/s], log-x: true, w: 12, h: 7, hossz: 0.66cm)),
  )
  #v(0.2cm)
  #align(center, text(size: 14pt)[pgbench: P1 #ures(pgbench.P1.tps) TPS · P2 #ures(pgbench.P2.tps) TPS #h(1em) | #h(1em) $Delta t approx n_"SQL" dot R_"AWS–PMX"$])
]

// ============================================================================
#dia([Hibatűrés: a Proxmox node leállítása], szakasz: "Eredmények")[
  #grid(columns: (1.4fr, 1fr), gutter: 1cm, align: horizon,
    scale(150%, reflow: true, oszlopdiagram(("API kiesés", "NotReady", "pod újraindulás"), ("„A”", "„B”"),
      (
        (failover.A.api-kiesés, failover.B.api-kiesés),
        (failover.A.node-notready, failover.B.node-notready),
        (failover.A.pod-ujraindulas, failover.B.pod-ujraindulas),
      ), y-cimke: [idő (s)], w: 14, h: 7.5, hossz: 0.66cm, szinek: (szin.kek, szin.gcp), szellem-max: 60)),
    [
      - *„A”:* a maradék 2 etcd-tag többséget alkot; ha a leader esett ki, új választás ≥ 5 s után (k3s)
      - *„B”:* a master kiesésével az API a node visszatéréséig elérhetetlen; a futó pod-ok tovább szolgálnak
      - A `local-path` kötet node-hoz kötött → DB failoverhez replikáció kell
    ],
  )
]

// ============================================================================
#dia([Összevetés], szakasz: "Értékelés")[
  #set text(size: 15pt)
  #table(
    columns: (1.2fr, 1.5fr, 1.5fr), inset: 10pt, stroke: none,
    fill: (_, y) => if y == 0 { szin.kek } else if calc.odd(y) { szin.halvany } else { white },
    table.header(..([Szempont], [„A” – 3 × master+worker], [„B” – 1 master + 2 worker]).map(c => text(fill: white, weight: "bold", c))),
    [Rendelkezésre állás], [1 node kiesését tolerálja], [master = SPOF],
    [Írási késleltetés], [felhőközi Raft-kör], [lokális SQLite],
    [Erőforrásigény], [etcd minden node-on], [kisebb],
    [Hálózati érzékenység], [magas (kvórum)], [közepes],
    [Javasolt], [HA, alacsony RTT], [labor, fejlesztés, olcsó],
  )
]

// ============================================================================
#dia([Összegzés], szakasz: "Konklúzió")[
  #grid(columns: (1fr, 1fr), gutter: 0.8cm, rows: (5.2cm, 5.2cm), row-gutter: 0.6cm,
    kartya([Működik], szin-k: szin.pmx, magassag: 100%)[NAT, eltérő hálózat- és tűzfalmodellek, laborkorlátok – kódként leírva, egy `terraform apply` ≈ 5–10 perc.],
    kartya([A hálózat dönt], szin-k: szin.kek, magassag: 100%)[Felhőközi RTT #ures(none) ms, jitter #ures(none) ms – megjelenik a vezérlősík írásaiban és a válaszidőben.],
    kartya([Topológia = kompromisszum], szin-k: szin.gcp, magassag: 100%)[„A” HA-t ad, „B” gyorsabb írást – de SPOF.],
    kartya([Elhelyezés > topológia], szin-k: szin.aws, magassag: 100%)[Web + DB egy felhőben: p95 #ures(none) → #ures(none) ms. Nagy léptékben: föderáció (Karmada, Liqo).],
  )
]

// ============================================================================
#page(footer: none, fill: szin.sotet, margin: 2cm, {
  set text(fill: white)
  align(center + horizon, {
    text(size: 44pt, weight: "bold")[Köszönjük a figyelmet!]
    v(0.4cm)
    text(size: 18pt, fill: white.darken(25%))[Kérdések?]
    v(1cm)
    grid(columns: (2.5cm,) * 4, rows: 4pt,
      rect(width: 100%, height: 4pt, fill: szin.pmx), rect(width: 100%, height: 4pt, fill: szin.gcp),
      rect(width: 100%, height: 4pt, fill: szin.aws), rect(width: 100%, height: 4pt, fill: szin.ts))
    v(1cm)
    text(size: 16pt, weight: "bold", meta.szerzok.join("  ·  "))
  })
})

// --- Irodalom ------------------------------------------------------------------
#dia([Hivatkozások])[
  #set text(size: 11pt)
  #columns(2, bibliography("hivatkozasok.bib", title: none, style: "ieee"))
]
