// ============================================================================
//  CeTZ diagramok és grafikonok – közös a beszámolóhoz és a prezentációhoz
//  Két téma: "szines" (prezentáció) és "mono" (szakdolgozat jellegű beszámoló).
//  Témaváltás a dokumentumban:  #diagram-tema.update("mono")
// ============================================================================
#import "@preview/cetz:0.5.2"

// --- Paletták ----------------------------------------------------------------
#let szin = (
  sotet: rgb("#1b2a41"),
  kek: rgb("#1f4e79"),
  halvany: rgb("#eef3f8"),
  racs: rgb("#d5dde6"),
  szurke: rgb("#8a96a3"),
  pmx: rgb("#2a9d8f"),   // Proxmox – türkiz
  gcp: rgb("#c8553d"),   // Google Cloud – téglavörös
  aws: rgb("#e9a23b"),   // AWS – borostyán
  ts: rgb("#5b5bd6"),    // Tailscale overlay – lila
  sorozat: (rgb("#1f4e79"), rgb("#2a9d8f"), rgb("#e9a23b"), rgb("#c8553d")),
)
#let mono = (
  sotet: rgb("#111111"),
  kek: rgb("#1f3550"),
  halvany: rgb("#f1f1f1"),
  racs: rgb("#c8c8c8"),
  szurke: rgb("#6e6e6e"),
  pmx: rgb("#2b2b2b"),
  gcp: rgb("#2b2b2b"),
  aws: rgb("#2b2b2b"),
  ts: rgb("#1f3550"),
  sorozat: (rgb("#1f3550"), rgb("#8c99a8"), rgb("#3d3d3d"), rgb("#c3cad3")),
)
#let diagram-tema = state("diagram-tema", "szines")
#let _paletta() = if diagram-tema.get() == "mono" { mono } else { szin }
#let sorozat-szinek = szin.sorozat
#let felho-szin(id) = szin.at(id)

// ----------------------------------------------------------------------------
//  1. Rendszerarchitektúra: 3 felhő, 3 VM, Tailscale mesh
// ----------------------------------------------------------------------------
#let architektura(hossz: 1cm, szerepek: ("server", "server", "server")) = context {
  let p = _paletta()
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let felhok = (
      (id: "pmx", cim: "Proxmox VE – on-prem", x: 0, y: 0, vm: "k3s-pmx", al: "otthoni NAT mögött"),
      (id: "gcp", cim: "Google Cloud – europe-west3", x: 10, y: 0, vm: "k3s-gcp", al: "VPC + firewall (tag: k3s)"),
      (id: "aws", cim: "AWS Learner Lab – us-east-1", x: 5, y: -6.4, vm: "k3s-aws", al: "VPC + security group"),
    )
    rect((3.3, 4.1), (8.7, 5.4), radius: 0.25, fill: p.ts.lighten(88%), stroke: (paint: p.ts, thickness: 0.8pt), name: "ctrl")
    content("ctrl", text(size: 8pt, fill: p.ts.darken(20%))[*Tailscale koordinációs szerver* \ kulcsok · ACL · DERP relé])
    for (i, f) in felhok.enumerate() {
      let c = p.at(f.id)
      let (x, y) = (f.x, f.y)
      rect((x - 2.4, y - 1.9), (x + 2.4, y + 2.3), radius: 0.35,
        fill: c.lighten(92%), stroke: (paint: c, thickness: 0.8pt, dash: "dashed"), name: "felho-" + f.id)
      content((x, y + 1.85), text(size: 7.5pt, weight: "bold", fill: c.darken(15%), f.cim))
      rect((x - 1.7, y - 1.4), (x + 1.7, y + 1.2), radius: 0.2, fill: white,
        stroke: (paint: c, thickness: 1pt), name: f.id)
      content((x, y + 0.75), text(size: 8.5pt, weight: "bold", font: "Fira Code", fill: p.sotet, f.vm))
      content((x, y + 0.15), text(size: 7.5pt, fill: p.sotet)[k3s #szerepek.at(i) + etcd])
      rect((x - 1.35, y - 1.15), (x + 1.35, y - 0.45), radius: 0.12, fill: p.ts.lighten(85%), stroke: none)
      content((x, y - 0.8), text(size: 6.5pt, font: "Fira Code", fill: p.ts.darken(20%))[tailscale0 100.x])
      content((x - 2.4, y - 2.3), text(size: 6.5pt, fill: p.szurke, f.al), anchor: "west")
    }
    let wg = (stroke: (paint: p.ts, thickness: 1.4pt), mark: (start: "stealth", end: "stealth", fill: p.ts, scale: 0.7))
    line("pmx.east", "gcp.west", ..wg, name: "e1")
    line("pmx.south", "aws.west", ..wg)
    line("gcp.south", "aws.east", ..wg)
    content("e1.mid", box(fill: white, inset: 2pt, text(size: 7pt, fill: p.ts.darken(20%))[WireGuard · UDP 41641]), anchor: "south", padding: 0.1)
    content((1.2, -4.3), text(size: 7pt, fill: p.ts.darken(20%))[WireGuard], anchor: "east")
    content((8.8, -4.3), text(size: 7pt, fill: p.ts.darken(20%))[WireGuard], anchor: "west")
    let cs = (stroke: (paint: p.ts.lighten(30%), thickness: 0.6pt, dash: "dotted"))
    line("ctrl.west", "felho-pmx.north", ..cs)
    line("ctrl.east", "felho-gcp.north", ..cs)
  })
}

// ----------------------------------------------------------------------------
//  2. Topológiák: A (3× server, etcd) vs B (1 server + 2 agent)
// ----------------------------------------------------------------------------
#let _node(p, pos, id, szerep, etcd: false, cp: true, name: none) = {
  import cetz.draw: *
  let c = p.at(id)
  let (x, y) = pos
  rect((x - 1.25, y - 0.9), (x + 1.25, y + 0.9), radius: 0.18, fill: c.lighten(90%), stroke: (paint: c, thickness: 1pt), name: name)
  content((x, y + 0.55), text(size: 7.5pt, weight: "bold", fill: c.darken(15%), "k3s-" + id))
  if cp {
    rect((x - 1.05, y - 0.05), (x + 1.05, y + 0.3), radius: 0.08, fill: p.kek, stroke: none)
    content((x, y + 0.125), text(size: 6pt, fill: white)[control plane])
  }
  rect((x - 1.05, y - 0.45), (x + (if etcd { 0.1 } else { 1.05 }), y - 0.1), radius: 0.08, fill: p.szurke.lighten(30%), stroke: none)
  content((x + (if etcd { -0.475 } else { 0 }), y - 0.275), text(size: 6pt, fill: white)[kubelet])
  if etcd {
    rect((x + 0.15, y - 0.45), (x + 1.05, y - 0.1), radius: 0.08, fill: p.sotet.lighten(20%), stroke: none)
    content((x + 0.6, y - 0.275), text(size: 6pt, fill: white)[etcd])
  }
  content((x, y - 0.68), text(size: 6pt, fill: p.sotet, szerep))
}

#let topologiak(hossz: 1cm) = context {
  let p = _paletta()
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let panel(x0, cim, alcim) = {
      rect((x0, -0.2), (x0 + 7, 5.6), radius: 0.3, fill: p.halvany, stroke: (paint: p.racs, thickness: 0.6pt))
      content((x0 + 3.5, 5.15), text(size: 9pt, weight: "bold", fill: p.sotet, cim))
      content((x0 + 3.5, 4.7), text(size: 7pt, fill: p.szurke, alcim))
    }
    panel(0, [„A” topológia – Terraform alapállapot], [3 × k3s server (control plane + etcd + worker)])
    _node(p, (1.7, 3.2), "pmx", [server · cluster-init], etcd: true, name: "a1")
    _node(p, (5.3, 3.2), "gcp", [server · join], etcd: true, name: "a2")
    _node(p, (3.5, 1.0), "aws", [server · join], etcd: true, name: "a3")
    let raft = (stroke: (paint: p.sotet.lighten(30%), thickness: 0.9pt, dash: "dashed"))
    line("a1.east", "a2.west", ..raft)
    line("a1.south", "a3.west", ..raft)
    line("a2.south", "a3.east", ..raft)
    content((3.5, 3.45), text(size: 6pt, fill: p.szurke)[Raft])
    panel(8, [„B” topológia – 1 master, 2 worker], [1 × k3s server (SQLite) + 2 × k3s agent])
    _node(p, (11.5, 3.2), "pmx", [server], etcd: false, name: "b1")
    _node(p, (9.7, 1.0), "gcp", [agent], cp: false, name: "b2")
    _node(p, (13.3, 1.0), "aws", [agent], cp: false, name: "b3")
    let ag = (stroke: (paint: p.kek, thickness: 1pt), mark: (end: "stealth", fill: p.kek, scale: 0.6))
    line("b2.north", "b1.west", ..ag)
    line("b3.north", "b1.east", ..ag)
    content((9.15, 2.55), text(size: 6pt, fill: p.kek)[:6443])
    content((13.85, 2.55), text(size: 6pt, fill: p.kek)[:6443])
  })
}

// ----------------------------------------------------------------------------
//  3. Terraform-projekt felépítése
// ----------------------------------------------------------------------------
#let terraform-felepites(hossz: 1cm) = context {
  let p = _paletta()
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let doboz(pos, w, h, cim, sorok, c, name) = {
      let (x, y) = pos
      rect((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), radius: 0.15, fill: white, stroke: (paint: c, thickness: 0.9pt), name: name)
      rect((x - w / 2, y + h / 2 - 0.55), (x + w / 2, y + h / 2), radius: (north: 0.15), fill: c.lighten(85%), stroke: none)
      content((x, y + h / 2 - 0.275), text(size: 7.5pt, weight: "bold", fill: p.sotet, cim))
      content((x, y - 0.25), align(center, text(size: 6.5pt, font: "Fira Code", fill: p.sotet, sorok)))
    }
    // gyökér
    doboz((7.5, 6.2), 6.2, 1.5, [terraform apply], [versions.tf · variables.tf · outputs.tf], p.kek, "root")
    // közös cloud-init
    doboz((7.5, 3.6), 6.2, 1.8, [cloud-init.tf (közös)], [random_password.k3s_token\ templatefile(bootstrap.sh.tftpl)\ local.user_data\[pmx|aws|gcp\]], p.ts, "ci")
    // providerek
    doboz((1.6, 0.4), 3.6, 2.6, [proxmox.tf], [bpg/proxmox 0.78.1\ snippet (SSH feltöltés)\ VM klón: template 9999\ 4 vCPU · 8 GB · 64 GB], p.pmx, "px")
    doboz((7.5, 0.4), 3.6, 2.6, [aws.tf], [hashicorp/aws ~> 5\ VPC · subnet · IGW\ security group\ EC2 t3.medium (IMDSv2)], p.aws, "aw")
    doboz((13.4, 0.4), 3.6, 2.6, [gcp.tf], [hashicorp/google ~> 7\ VPC network · subnetwork\ firewall (tag: k3s)\ e2-medium · pd-balanced], p.gcp, "oc")
    let nyil = (stroke: (paint: p.szurke, thickness: 0.8pt), mark: (end: "stealth", fill: p.szurke, scale: 0.55))
    line("root.south", "ci.north", ..nyil)
    line("ci.south", "px.north", ..nyil)
    line("ci.south", "aw.north", ..nyil)
    line("ci.south", "oc.north", ..nyil)
    content((4.1, 2.35), text(size: 6pt, fill: p.szurke, style: "italic")[user_data_file_id])
    content((8.85, 2.15), text(size: 6pt, fill: p.szurke, style: "italic")[user_data])
    content((11.9, 2.35), text(size: 6pt, fill: p.szurke, style: "italic")[metadata\["user-data"\]])
  })
}

// ----------------------------------------------------------------------------
//  4. Bootstrap folyamat (cloud-init) – sávos idődiagram
// ----------------------------------------------------------------------------
#let bootstrap-folyamat(hossz: 1cm) = context {
  let p = _paletta()
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let savok = (("pmx", "k3s-pmx (init)"), ("gcp", "k3s-gcp"), ("aws", "k3s-aws"))
    let lepes(x, y, w, t, c, name, kiemelt: false) = {
      rect((x, y - 0.32), (x + w, y + 0.32), radius: 0.1,
        fill: if kiemelt { c } else { c.lighten(88%) }, stroke: (paint: c, thickness: 0.7pt), name: name)
      content(name, text(size: 6.2pt, fill: if kiemelt { white } else { p.sotet }, t))
    }
    for (i, (id, nev)) in savok.enumerate() {
      let y = -i * 1.25
      rect((-0.2, y - 0.55), (17.4, y + 0.55), fill: if calc.even(i) { p.halvany } else { white }, stroke: none)
      content((-0.35, y), text(size: 7pt, weight: "bold", font: "Fira Code", fill: p.sotet, nev), anchor: "east")
      lepes(0, y, 2.0, [VM + cloud-init], p.szurke, id + "-1")
      lepes(2.2, y, 2.4, [growpart · swapoff], p.szurke, id + "-2")
      lepes(4.8, y, 2.2, [tailscale up], p.ts, id + "-3")
      if id == "pmx" {
        lepes(7.2, y, 3.4, [k3s server · cluster-init], p.kek, id + "-4", kiemelt: true)
        lepes(10.8, y, 2.2, [API :6443 kész], p.kek, id + "-5")
      } else {
        lepes(7.2, y, 5.8, [várakozás: tailscale ip k3s-pmx + /cacerts (≤ 1 óra)], p.szurke, id + "-4")
        lepes(13.2, y, 3.0, [k3s server · join], p.kek, id + "-5", kiemelt: true)
      }
    }
    // „API kész” jelzés: a dobozok mellett, külön sávban vezetett, folytonos nyilak
    let jc = p.gcp
    let vonal = (paint: jc, thickness: 1.3pt)
    let hegy = (end: "stealth", fill: jc, scale: 0.7)
    line("pmx-5.east", (14.7, 0), (14.7, -0.93), stroke: vonal, mark: hegy)
    line((14.7, 0), (17.0, 0), (17.0, -2.5), "aws-5.east", stroke: vonal, mark: hegy)
    circle((14.7, 0), radius: 0.07, fill: jc, stroke: none)
    content((15.85, 0.12), text(size: 5.8pt, weight: "bold", fill: jc)[API elérhető], anchor: "south")
    line((0, 0.85), (17.2, 0.85), stroke: (paint: p.szurke, thickness: 0.5pt), mark: (end: "stealth", fill: p.szurke, scale: 0.5))
    content((17.2, 1.1), text(size: 6.5pt, fill: p.szurke)[idő (≈ 5–10 perc)], anchor: "east")
  })
}

// ----------------------------------------------------------------------------
//  5. Mérési elrendezés (folyamat)
// ----------------------------------------------------------------------------
#let meresi-folyamat(hossz: 1cm) = context {
  let p = _paletta()
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let lepesek = (
      ("terraform apply", "3 VM, cloud-init\nk3s + Tailscale"),
      ("Alapmérés", "ping · mtr\niperf3"),
      ("Control plane", "API benchmark\netcd metrikák"),
      ("Alkalmazás", "k6 · pgbench\nP1 / P2"),
      ("Hibatűrés", "node leállítás\nfailover idő"),
    )
    for (i, (c, l)) in lepesek.enumerate() {
      let x = i * 3.3
      let col = p.sorozat.at(calc.rem(i, 4))
      circle((x, 0), radius: 0.45, fill: col, stroke: none, name: "k" + str(i))
      content("k" + str(i), text(fill: white, weight: "bold", size: 10pt, str(i + 1)))
      content((x, -0.85), text(size: 8pt, weight: "bold", fill: p.sotet, c))
      content((x, -1.55), align(center, text(size: 6.5pt, fill: p.szurke, l)))
      if i > 0 {
        line("k" + str(i - 1) + ".east", "k" + str(i) + ".west", stroke: (paint: p.racs, thickness: 1.5pt), mark: (end: "stealth", fill: p.racs))
      }
    }
  })
}

// ----------------------------------------------------------------------------
//  Segédfüggvények a grafikonokhoz
// ----------------------------------------------------------------------------
#let _szep-max(m) = {
  if m <= 0 { return 1 }
  let e = calc.pow(10, calc.floor(calc.log(m)))
  for k in (1, 2, 2.5, 5, 10) { if k * e >= m { return k * e } }
  10 * e
}
#let _fmt(v) = if v == none { "" } else if calc.fract(v) == 0 { str(int(v)) } else { str(calc.round(v, digits: 1)) }

#let _helykitolto(p, w, h, szoveg) = {
  import cetz.draw: *
  content((w / 2, h / 2), box(fill: white.transparentize(15%), inset: (x: 6pt, y: 4pt), radius: 3pt,
    stroke: (paint: p.szurke, thickness: 0.5pt, dash: "dashed"),
    text(size: 7.5pt, fill: p.szurke, style: "italic", szoveg)))
}

// ----------------------------------------------------------------------------
//  6. Csoportosított oszlopdiagram – none értékek „szellem oszlopként”
// ----------------------------------------------------------------------------
#let oszlopdiagram(
  csoportok, sorozatok, ertekek,
  y-cimke: "ms", w: 12, h: 5.5, hossz: 0.75cm, szinek: auto, y-max: none,
  szellem-max: 100,
) = context {
  let p = _paletta()
  let szinek = if szinek == auto { p.sorozat } else { szinek }
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let osszes = ertekek.flatten().filter(v => v != none)
    let ures = osszes.len() == 0
    let ymax = if y-max != none { y-max } else if ures { szellem-max } else { _szep-max(calc.max(..osszes) * 1.08) }
    let n-cs = csoportok.len()
    let n-s = sorozatok.len()
    let cs-w = w / n-cs
    let bw = cs-w * 0.72 / n-s
    for i in range(6) {
      let y = h * i / 5
      line((0, y), (w, y), stroke: (paint: p.racs, thickness: if i == 0 { 0.9pt } else { 0.4pt }))
      content((-0.15, y), text(size: 6.5pt, fill: p.szurke, _fmt(ymax * i / 5)), anchor: "east")
    }
    content((-1.0, h / 2), text(size: 7pt, fill: p.sotet, y-cimke), angle: 90deg)
    for (gi, g) in csoportok.enumerate() {
      let x0 = gi * cs-w + cs-w * 0.14
      for si in range(n-s) {
        let v = ertekek.at(gi).at(si)
        let x = x0 + si * bw
        let c = szinek.at(calc.rem(si, szinek.len()))
        if v == none {
          let gh = h * (0.25 + 0.17 * si + 0.08 * calc.rem(gi, 3))
          rect((x + bw * 0.08, 0), (x + bw * 0.92, gh), fill: c.lighten(85%), stroke: (paint: c.lighten(30%), thickness: 0.6pt, dash: "dashed"))
        } else {
          let bh = calc.min(v / ymax, 1) * h
          rect((x + bw * 0.08, 0), (x + bw * 0.92, bh), fill: c, stroke: none)
          content((x + bw / 2, bh + 0.08), text(size: 5.5pt, fill: p.sotet, _fmt(v)), anchor: "south")
        }
      }
      content((gi * cs-w + cs-w / 2, -0.3), text(size: 7.5pt, fill: p.sotet, g), anchor: "north")
    }
    for (si, s) in sorozatok.enumerate() {
      let x = si * 2.2
      rect((x, h + 0.35), (x + 0.35, h + 0.7), fill: szinek.at(calc.rem(si, szinek.len())), stroke: none)
      content((x + 0.5, h + 0.525), text(size: 7pt, fill: p.sotet, s), anchor: "west")
    }
    if ures { _helykitolto(p, w, h, [mérési adatok helye – kitöltés: adatok.typ]) }
  })
}

// ----------------------------------------------------------------------------
//  7. RTT hőtérkép (3 × 3 mátrix)
// ----------------------------------------------------------------------------
#let rtt-hoterkep(rtt, hossz: 1cm, cella: 1.6) = context {
  let p = _paletta()
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let ids = ("pmx", "gcp", "aws")
    let kulcs(a, b) = if (a + "-" + b) in rtt { a + "-" + b } else { b + "-" + a }
    let vals = rtt.values().map(r => r.avg).filter(v => v != none)
    let vmax = if vals.len() > 0 { calc.max(..vals) } else { 1 }
    let n = ids.len()
    for (i, a) in ids.enumerate() {
      content((-0.25, (n - i - 0.5) * cella), text(size: 7.5pt, weight: "bold", fill: p.at(a).darken(15%), upper(a)), anchor: "east")
      content(((i + 0.5) * cella, n * cella + 0.25), text(size: 7.5pt, weight: "bold", fill: p.at(a).darken(15%), upper(a)), anchor: "south")
      for (j, b) in ids.enumerate() {
        let p0 = (j * cella, (n - i - 1) * cella)
        let p1 = ((j + 1) * cella, (n - i) * cella)
        let mid = ((j + 0.5) * cella, (n - i - 0.5) * cella)
        if a == b {
          rect(p0, p1, fill: p.halvany, stroke: white + 1.5pt)
          content(mid, text(size: 7pt, fill: p.szurke)[—])
        } else {
          let v = rtt.at(kulcs(a, b)).avg
          if v == none {
            rect(p0, p1, fill: white, stroke: (paint: p.racs, thickness: 0.6pt, dash: "dashed"))
            content(mid, text(size: 7pt, fill: p.szurke, style: "italic")[? ms])
          } else {
            let t = v / vmax
            let c = color.mix((p.halvany, 100% - t * 100%), (p.kek, t * 100%))
            rect(p0, p1, fill: c, stroke: white + 1.5pt)
            content(mid, text(size: 8pt, weight: "bold", fill: if t > 0.5 { white } else { p.sotet }, _fmt(v) + " ms"))
          }
        }
      }
    }
  })
}

// ----------------------------------------------------------------------------
//  8. Vonaldiagram (idősor / skálázódás)
// ----------------------------------------------------------------------------
#let vonaldiagram(
  sorok, x: none, x-cimke: "", y-cimke: "", w: 12, h: 5, hossz: 0.75cm,
  szinek: auto, n-pont: 12, log-x: false,
) = context {
  let p = _paletta()
  let szinek = if szinek == auto { p.sorozat } else { szinek }
  cetz.canvas(length: hossz, {
    import cetz.draw: *
    let nevek = sorok.keys()
    let meglevo = sorok.values().filter(s => s != none)
    let ures = meglevo.len() == 0
    let xs = if x != none { x } else if not ures { range(meglevo.first().len()) } else { range(n-pont) }
    let tx(v) = if log-x { calc.log(v) } else { v }
    let xmin = tx(xs.first())
    let xmax = tx(xs.last())
    let ymax = if ures { 100 } else { _szep-max(calc.max(..meglevo.flatten()) * 1.08) }
    let px(v) = (tx(v) - xmin) / (xmax - xmin) * w
    let py(v) = v / ymax * h
    for i in range(6) {
      let y = h * i / 5
      line((0, y), (w, y), stroke: (paint: p.racs, thickness: if i == 0 { 0.9pt } else { 0.4pt }))
      content((-0.15, y), text(size: 6.5pt, fill: p.szurke, _fmt(ymax * i / 5)), anchor: "east")
    }
    for xv in xs {
      content((px(xv), -0.15), text(size: 6.5pt, fill: p.szurke, str(xv)), anchor: "north")
    }
    content((w / 2, -0.8), text(size: 7pt, fill: p.sotet, x-cimke))
    content((-1.0, h / 2), text(size: 7pt, fill: p.sotet, y-cimke), angle: 90deg)
    for (si, nev) in nevek.enumerate() {
      let c = szinek.at(calc.rem(si, szinek.len()))
      let s = sorok.at(nev)
      if s == none {
        let pts = xs.enumerate().map(((k, xv)) => (px(xv), h * (0.25 + 0.15 * si + 0.06 * calc.sin(k * 1.3 + si))))
        line(..pts, stroke: (paint: c.lighten(40%), thickness: 0.8pt, dash: "dashed"))
      } else {
        let pts = xs.zip(s).map(((xv, yv)) => (px(xv), py(yv)))
        line(..pts, stroke: (paint: c, thickness: 1.4pt))
        for q in pts { circle(q, radius: 0.07, fill: c, stroke: none) }
      }
      rect((si * 2.6, h + 0.35), (si * 2.6 + 0.5, h + 0.5), fill: c, stroke: none)
      content((si * 2.6 + 0.65, h + 0.425), text(size: 7pt, fill: p.sotet, nev), anchor: "west")
    }
    if ures { _helykitolto(p, w, h, [mérési adatok helye – kitöltés: adatok.typ]) }
  })
}
