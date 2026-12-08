// ============================================================================
//  Multi-cloud Kubernetes klaszter – prezentáció (16:9, kb. 10 perc)
//  Fordítás:  typst compile prezentacio.typ
//  Előadói jegyzet és időbeosztás: eloadas-jegyzet.md
// ============================================================================
#import "@preview/cetz:0.5.2"
#import "adatok.typ": *
#import "diagramok.typ": *

#set document(title: meta.cim + " – prezentáció", author: meta.szerzok)
#set text(lang: "hu", font: "Noto Sans", size: 17pt, fill: szin.sotet)
#set par(justify: false, leading: 0.6em)
#show raw: set text(font: "Fira Code")
#set list(marker: text(fill: szin.ts)[▸], spacing: 0.7em)

#let szam(v) = if type(v) == str { v } else { str(v).replace(".", ",") }

#set page(
  width: 33.867cm, height: 19.05cm, margin: (x: 1.8cm, top: 3.3cm, bottom: 1.6cm),
  header: none,
  footer: context {
    set text(size: 10pt, fill: szin.szurke)
    let n = counter(page).get().first()
    let osszes = counter(page).at(<vege>).first()
    grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      [#text(fill: szin.kek, weight: "bold", meta.cim) #h(0.6em)·#h(0.6em) #meta.szerzok.join(" · ")],
      if n <= osszes {
        box(fill: szin.kek, inset: (x: 8pt, y: 4pt), radius: 3pt, text(fill: white, weight: "bold")[#n / #osszes])
      },
    )
  },
)

// --- Diasablonok ---------------------------------------------------------------
// A cím egy állítás: a dia egyetlen fő üzenete.
#let fejlec(cim, szakasz: none) = place(top + left, dx: -1.8cm, dy: -3.3cm, block(width: 33.867cm, height: 2.9cm, {
  place(left + horizon, dx: 1.8cm, {
    if szakasz != none { text(size: 11pt, fill: szin.ts, weight: "bold", tracking: 1.5pt, upper(szakasz)); linebreak() }
    v(0.1em)
    text(size: 26pt, weight: "bold", cim)
  })
  place(bottom + left, dx: 1.8cm, line(length: 30.27cm, stroke: 0.6pt + szin.racs))
}))

#let dia(cim, szakasz: none, kozep: true, body) = page({
  fejlec(cim, szakasz: szakasz)
  if kozep { block(width: 100%, height: 100%, align(horizon, body)) } else { body }
})

#let kartya(cim, szin-k: szin.kek, magassag: auto, body) = block(width: 100%, height: magassag, fill: szin.halvany, radius: 6pt, inset: 14pt,
  stroke: (top: 3pt + szin-k), {
    text(weight: "bold", fill: szin-k, size: 15pt, cim)
    v(0.3em)
    set text(size: 14pt)
    body
  })

// Nagy szám + magyarázat (KPI csempe)
#let stat(ertek, cimke, szin-k: szin.kek, meret: 30pt) = block(width: 100%, fill: szin.halvany, radius: 6pt,
  inset: (x: 14pt, y: 12pt), stroke: (left: 4pt + szin-k), {
    text(size: meret, weight: "bold", fill: szin-k, ertek)
    linebreak()
    text(size: 13pt, cimke)
  })

// Kiemelt tanulság a dia alján
#let uzenet(body) = block(width: 100%, fill: szin.sotet, radius: 6pt, inset: (x: 16pt, y: 11pt),
  text(fill: white, size: 15pt, body))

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
      text(size: 16pt, weight: "bold", meta.szerzok.join("  ·  "))
      linebreak()
      text(size: 12pt, fill: white.darken(30%))[#meta.intezmeny · #meta.datum]
    }),
    block(fill: white, height: 100%, width: 100%, inset: 0.8cm, align(center + horizon, scale(88%, reflow: true, architektura()))),
  )
})
#counter(page).update(1)

// ============================================================================
//  2. Kérdés
// ============================================================================
#dia([Működhet egy klaszter három felhőn és két kontinensen át?], szakasz: "Motiváció")[
  #grid(columns: (1.15fr, 1fr), gutter: 1.2cm,
    [
      - *Multi-cloud:* kevesebb szolgáltatófüggés, nagyobb rendelkezésre állás @petcu2013multicloud
      - Az ökölszabály: egy klaszter = *egy régió*, mert az etcd (Raft) minden írása többségi visszaigazolásra vár @ongaro2014raft
      - Mi ezt szándékosan megszegjük: *Proxmox (otthon) + Google Cloud (Frankfurt) + AWS (Virginia)*
      - Hallgatói haszna: oktatási kvóták + otthoni szerver = ingyenes kapacitás
      #v(0.4cm)
      #uzenet[*Kérdések:* reprodukálhatóan felépíthető-e? Mennyibe kerül a távolság a vezérlősíkban és az alkalmazásban? Mi történik, ha egy node kiesik?]
    ],
    grid(columns: (1fr, 1fr), gutter: 0.5cm, row-gutter: 0.5cm,
      stat([3], [szolgáltató], szin-k: szin.pmx, meret: 40pt),
      stat([2], [kontinens], szin-k: szin.gcp, meret: 40pt),
      stat([1], [klaszter, 1 vezérlősík], szin-k: szin.aws, meret: 40pt),
      stat([≈ 3 perc], [`terraform apply` → kész klaszter], szin-k: szin.kek, meret: 28pt),
    ),
  )
]

// ============================================================================
//  3. Háttér
// ============================================================================
#dia([Az etcd minden írása a többség visszaigazolására vár], szakasz: "Háttér")[
  #grid(columns: (1fr, 1.25fr), gutter: 1cm, align: horizon,
    align(center, scale(190%, reflow: true, topologiak())),
    [
      #kartya([Raft: mitől lesz lassú?], szin-k: szin.gcp)[
        - A *leader* ír, és 3 tagból *2* visszaigazolására vár
        - A konzisztens olvasás is a leaderen megy át (ReadIndex) @k8sapiconcepts
        #v(0.2em)
        #align(center, text(size: 17pt)[$t_"olvasás" gt.eq R_"API→leader" + R_"leader→legközelebbi"$])
      ]
      #v(0.35cm)
      #grid(columns: (1fr, 1fr), gutter: 0.5cm,
        kartya([k3s @k3sdocs], szin-k: szin.kek)[
          - beágyazott etcd, 1 bináris
          - időzítés: *500 / 5000 ms* (etcd: 100 / 1000) @k3ssource
        ],
        kartya([Tailscale @tailscale2020nat], szin-k: szin.ts)[
          - WireGuard mesh, NAT-átjárás
          - minden node stabil `100.x` címet kap
        ],
      )
    ],
  )
]

// ============================================================================
//  4. Architektúra
// ============================================================================
#dia([Három szolgáltató, három VM – egy Tailscale-hálózaton], szakasz: "Rendszerterv")[
  #grid(columns: (1.35fr, 1fr), gutter: 0.8cm, align: horizon,
    align(center, scale(118%, reflow: true, architektura(hossz: 0.82cm))),
    {
      set text(size: 14pt)
      table(columns: (auto, 1fr), stroke: none, inset: 7pt,
        fill: (_, y) => if calc.odd(y) { szin.halvany } else { white },
        ..csomopontok.map(c => (
          text(weight: "bold", fill: felho-szin(c.id), c.nev),
          [#c.vm \ #text(size: 11pt, fill: szin.szurke)[#c.hely]],
        )).flatten(),
      )
      v(0.4em)
      [- mindhárom node *k3s server*: control plane + etcd + worker
       - K8s-portok csak a `tailscale0`-n, kívülről zárva
       - AWS: a Learner Lab csak `us-east-1`-et enged → transzatlanti út]
    },
  )
]

// ============================================================================
//  5. Megvalósítás
// ============================================================================
#dia([Egyetlen `terraform apply` kb. 3 perc alatt kész klasztert ad], szakasz: "Megvalósítás")[
  #grid(columns: (1.6fr, 1fr), gutter: 0.8cm, align: horizon,
    align(center, scale(115%, reflow: true, terraform-felepites())),
    {
      set text(size: 14pt)
      kartya([Infrastruktúra mint kód], szin-k: szin.kek)[
        - 3 provider egy projektben, platform ki/be egy kapcsolóval
        - közös cloud-init sablon → Tailscale → k3s
        - a csatlakozó node-ok megvárják az init node API-ját
        - titkok: generált token, gitből kizárt `tfvars`
      ]
      v(0.4cm)
      grid(columns: (1fr, 1fr), gutter: 0.4cm,
        stat([#szam(telepites.erőforrás)], [erőforrás], szin-k: szin.pmx, meret: 26pt),
        stat([#szam(telepites.gcp-ready) perc], [az utolsó node `Ready`], szin-k: szin.aws, meret: 26pt),
      )
    },
  )
]

// ============================================================================
//  6. Módszertan
// ============================================================================
#dia([Négy szinten mértünk: hálózat, vezérlősík, alkalmazás, hibatűrés], szakasz: "Módszertan")[
  #align(center, scale(175%, reflow: true, meresi-folyamat()))
  #v(0.8cm)
  #grid(columns: (1fr, 1fr), gutter: 1cm,
    kartya([Mérések (M0–M9)], szin-k: szin.kek)[
      - `ping`, `iperf3`, `tailscale ping` – overlay és publikus IP
      - API: 200 GET / LIST / CREATE node-onként; etcd-metrikák
      - k6 (1–100 VU) @k6docs és `pgbench`; leader node leállítása
      - percentilisek (p50/p95/p99), a leader helye rögzítve
    ],
    kartya([Tesztalkalmazás: webapp + PostgreSQL], szin-k: szin.aws)[
      - *P1:* webapp és adatbázis is az AWS node-on
      - *P2:* webapp az AWS-en, adatbázis a Proxmoxon (Európában)
      - kérésenként új DB-kapcsolat + 1 `INSERT`
    ],
  )
]

// ============================================================================
//  7. Hálózat
// ============================================================================
#dia([A késleltetés nagy, de kiszámítható], szakasz: "Eredmények · hálózat")[
  #grid(columns: (1fr, 1.7fr), gutter: 1cm, align: horizon,
    align(center, scale(150%, reflow: true, rtt-hoterkep(rtt, hossz: 0.85cm))),
    scale(140%, reflow: true, vonaldiagram(
      (("PMX – GCP"): iperf-idosor.at("pmx-gcp"), ("PMX – AWS"): iperf-idosor.at("pmx-aws"), ("GCP – AWS"): iperf-idosor.at("gcp-aws")),
      x: range(1, 31), x-lepes: 5, jelmagyarazat-koz: 3,
      x-cimke: [idő (s) – iperf3 a Tailscale overlay-en], y-cimke: [Mbit/s], w: 11.5, h: 5.2, hossz: 0.72cm)),
  )
  #v(0.5cm)
  #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 0.5cm,
    stat([22–120 ms], [RTT Európán belül / az óceánon át], szin-k: szin.kek, meret: 24pt),
    stat([< 1 ms], [jitter, 0% csomagvesztés], szin-k: szin.pmx, meret: 24pt),
    stat([3 / 3], [közvetlen WireGuard-kapcsolat, nincs relé], szin-k: szin.ts, meret: 24pt),
    stat([2–17%], [az overlay ára az áteresztésben], szin-k: szin.aws, meret: 24pt),
  )
]

// ============================================================================
//  8. Vezérlősík
// ============================================================================
#dia([A leader helye dönt, nem a leglassabb tag], szakasz: "Eredmények · vezérlősík")[
  #grid(columns: (1.5fr, 1fr), gutter: 1cm, align: horizon,
    scale(150%, reflow: true, oszlopdiagram(("PMX (leader)", "GCP (+22 ms)", "AWS (+120 ms)"), ("GET", "LIST", "CREATE"),
      ("pmx", "gcp", "aws").map(k => (api-node.at(k).get, api-node.at(k).list, api-node.at(k).create)),
      y-cimke: [medián (ms)], w: 12, h: 7.2, hossz: 0.68cm)),
    {
      kartya([Modell vs. mérés (GET medián)], szin-k: szin.gcp)[
        #set text(size: 14pt)
        #table(columns: (1fr, auto, auto), stroke: none, inset: 5pt,
          table.header[*API-szerver*][*becslés*][*mért*],
          [PMX (leader)], [22,5], [*24,2*],
          [GCP], [45,0], [*49,9*],
          [AWS], [142,3], [*146,3*],
        )
        #text(size: 12pt, fill: szin.szurke)[becslés: RTT-k összege, ms – 10%-on belül]
      ]
      v(0.4cm)
      set text(size: 14pt)
      [- *0 leader-váltás* – a k3s időzítése elég türelmes
       - a többséget a 2 európai tag adja → az AWS nem lassítja a commitot]
    },
  )
  #v(0.2cm)
  #uzenet[Javaslat: a leader legyen Európában (`etcdctl move-leader`), a kliensek közeli API-szervert használjanak.]
]

// ============================================================================
//  9. Alkalmazás
// ============================================================================
#dia([Felhőközi adatbázis: 130-szor kevesebb tranzakció], szakasz: "Eredmények · alkalmazás")[
  #grid(columns: (1fr, 1.5fr), gutter: 1cm, align: horizon,
    {
      stat([#szam(calc.round(pgbench.P1.tps)) TPS], [P1 – adatbázis helyben (#szam(pgbench.P1.lat) ms)], szin-k: szin.pmx, meret: 30pt)
      v(0.3cm)
      stat([#szam(pgbench.P2.tps) TPS], [P2 – adatbázis az óceán túloldalán (#szam(pgbench.P2.lat) ms)], szin-k: szin.gcp, meret: 30pt)
      v(0.3cm)
      set text(size: 14pt)
      [Egy tranzakció = 7 egymás utáni SQL-kör: \ 7 × 119,8 ms ≈ *839 ms* (mért: 889 ms)]
    },
    {
      scale(140%, reflow: true, vonaldiagram(skala, x: vu-szintek, x-cimke: [párhuzamos felhasználók (VU, log skála)], y-cimke: [req/s (k6)], log-x: true, w: 12, h: 5.6, hossz: 0.66cm))
      v(0.3cm)
      set text(size: 14pt)
      [P1 a `t3.medium` 2 vCPU-ján telítődik, P2 csak a hálózatra vár.]
    },
  )
  #v(0.3cm)
  #uzenet[*Meglepetés:* P1-ben is 137 ms a medián, mert az egyetlen CoreDNS a Proxmoxon fut – minden névfeloldás átkel az óceánon.]
]

// ============================================================================
//  10. Hibatűrés
// ============================================================================
#let idovonal() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let w = 27.5
  let px(t) = t / 125 * w
  // sávok
  rect((px(1.0), 1.1), (px(6.2), 1.9), fill: szin.gcp, stroke: none)
  content((px(6.2) + 0.25, 1.5), text(size: 12pt, fill: szin.gcp, weight: "bold")[etcd: nincs írás (5,2 s)], anchor: "west")
  rect((px(0), -0.1), (px(118), 0.7), fill: szin.aws.lighten(55%), stroke: none)
  content((px(59), 0.3), text(size: 12pt, fill: szin.sotet, weight: "bold")[a tesztpod nem fut (118 s)])
  // tengely
  line((0, -0.6), (w, -0.6), stroke: 1.2pt + szin.sotet, mark: (end: "stealth", fill: szin.sotet))
  for t in (0, 20, 40, 60, 80, 100, 120) {
    line((px(t), -0.5), (px(t), -0.7), stroke: 0.8pt + szin.sotet)
    content((px(t), -1.0), text(size: 11pt, fill: szin.szurke)[#t s])
  }
  // események
  let esemenyek = (
    (0, "leállítás", szin.sotet),
    (6.2, "új leader (GCP)\nírás újra OK", szin.gcp),
    (83.5, "node NotReady", szin.kek),
    (118, "pod Ready\nmásik node-on", szin.pmx),
  )
  for (i, (t, l, c)) in esemenyek.enumerate() {
    line((px(t), -0.6), (px(t), -1.6), stroke: (paint: c, thickness: 1.2pt, dash: "dashed"))
    circle((px(t), -0.6), radius: 0.16, fill: c, stroke: white + 1pt)
    let (pos, anc) = if i == 0 { ((px(t) - 0.15, -1.9), "east") } else if i == 1 { ((px(t) + 0.15, -1.9), "west") } else { ((px(t), -2.4), "center") }
    content(pos, anchor: anc, align(if anc == "east" { right } else if anc == "west" { left } else { center }, text(size: 12pt, weight: "bold", fill: c, l)))
  }
})

#dia([A vezérlősík 6 s, az alkalmazás 2 perc alatt áll helyre], szakasz: "Eredmények · hibatűrés")[
  #text(size: 15pt)[A Proxmox node (az etcd leadere) hirtelen leállítása – `qm stop`, mintha kihúznánk a tápkábelt.]
  #v(0.5cm)
  #align(center, idovonal())
  #v(0.6cm)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 0.5cm,
    kartya([etcd], szin-k: szin.gcp)[A k3s 5 s-os választási időkorlátja után a maradék két tag új leadert választ.],
    kartya([Kubernetes], szin-k: szin.kek)[A node-hiba észlelése és a pod kiszorítása lassú – ez határozza meg a kiesést.],
    kartya([Adat], szin-k: szin.aws)[A `local-path` kötetű adatbázis nem költözhet: replikáció nélkül a node kiesése adatkiesés.],
  )
]

// ============================================================================
//  11. Összegzés
// ============================================================================
#dia([Működik – ha tudjuk, mi hol fut], szakasz: "Összegzés")[
  #grid(columns: (1fr, 1fr), gutter: 0.8cm, rows: (4.6cm, 4.6cm), row-gutter: 0.5cm,
    kartya([Reprodukálható], szin-k: szin.pmx, magassag: 100%)[NAT, eltérő felhőmodellek, laborkorlátok – kódként leírva, egy `terraform apply`, kb. 3 perc.],
    kartya([A hálózat kiszámítható], szin-k: szin.kek, magassag: 100%)[22–120 ms RTT, 1 ms alatti jitter; az egyszerű RTT-modell 10%-on belül jósolja a késleltetést.],
    kartya([A leader helye dönt], szin-k: szin.gcp, magassag: 100%)[API 24 ms a leaderen, 146 ms az óceán túloldalán. Leader-váltás nem volt; kiesésnél 6 s alatt új leader.],
    kartya([Az elhelyezés dönt], szin-k: szin.aws, magassag: 100%)[Az összetartozó komponensek (app, DB, DNS) egy felhőbe valók: különben 130× lassulás.],
  )
  #v(0.5cm)
  #uzenet[Kis léptékben a kifeszített klaszter egyszerű és működik; sok régió és szigorú késleltetési igény esetén a föderáció (Karmada, Liqo) a jobb út @karmada @iorio2022liqo.]
]

// ============================================================================
//  12. Zárás
// ============================================================================
#page(footer: none, fill: szin.sotet, margin: 2cm, {
  set text(fill: white)
  align(center + horizon, {
    text(size: 44pt, weight: "bold")[Köszönjük a figyelmet!]
    v(0.4cm)
    text(size: 20pt, fill: white.darken(25%))[Kérdések?]
    v(1.6cm)
    text(size: 16pt, weight: "bold", meta.szerzok.join("  ·  "))
  })
  [#metadata(none) <vege>]
})

// --- Tartalék: irodalom (kérdésekhez) -----------------------------------------
#dia([Hivatkozások], szakasz: "Tartalék", kozep: false)[
  #set text(size: 11pt)
  #columns(2, bibliography("hivatkozasok.bib", title: none, style: "ieee"))
]
