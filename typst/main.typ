// ============================================================================
//  Multi-cloud Kubernetes klaszter – beszámoló (szakdolgozat jellegű formátum)
//  Fordítás:  typst compile main.typ
// ============================================================================
#import "adatok.typ": *
#import "diagramok.typ": *

// Az ábrák a beszámolóban visszafogott, fekete-fehér témát használnak.
#diagram-tema.update("mono")

#let fekete = rgb("#111111")
#let szurke = rgb("#666666")

// --- Kitöltendő érték megjelenítése -----------------------------------------
#let ertek(v, mertekegyseg: "") = if v == none {
  box(fill: luma(235), inset: (x: 5pt, y: 2pt), outset: (y: 1pt),
    text(fill: szurke, size: 0.85em)[#h(0.6em)…#h(0.6em)])
} else if type(v) == str { v } else {
  [#str(v).replace(".", ",")#if mertekegyseg != "" [#h(0.15em)#mertekegyseg]]
}

// --- Dokumentum-beállítások --------------------------------------------------
#set document(title: meta.cim, author: meta.szerzok)
#set text(lang: "hu", font: "Libertinus Serif", size: 11pt, fill: fekete)
#set par(justify: true, leading: 0.6em, spacing: 0.6em, first-line-indent: (amount: 1.5em, all: false))
#show raw: set text(font: "Fira Code", size: 0.82em)
#set list(indent: 0.8em, spacing: 0.6em)
#set enum(indent: 0.8em, spacing: 0.6em)
#show list: set block(above: 0.8em, below: 0.8em)
#show enum: set block(above: 0.8em, below: 0.8em)
#set math.equation(numbering: "(1)")

#let aktualis-fejezet() = {
  let p = here().page()
  let itt = query(heading.where(level: 1)).filter(h => h.location().page() == p)
  let elotte = query(heading.where(level: 1).before(here()))
  if itt.len() > 0 { itt.first() } else if elotte.len() > 0 { elotte.last() } else { none }
}

#set page(
  paper: "a4",
  margin: (top: 2.3cm, bottom: 2.3cm, inside: 2.4cm, outside: 2.0cm),
  header: context {
    let h = aktualis-fejezet()
    set text(size: 9pt)
    set par(first-line-indent: 0pt, justify: false)
    block(width: 100%, inset: (bottom: 5pt), stroke: (bottom: 0.4pt + fekete),
      grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
        emph(if h == none { [] } else if h.numbering != none [#counter(heading).at(h.location()).first(). #h.body] else { h.body }),
        meta.targy,
      ))
  },
  footer: context {
    set text(size: 9pt)
    set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
    block(width: 100%, inset: (top: 5pt), stroke: (top: 0.4pt + fekete),
      grid(columns: (1fr, auto), align: (left + top, right + top),
        [#meta.cim \ #text(fill: szurke, meta.szerzok.join(", "))],
        counter(page).display("1"),
      ))
  },
)

// --- Címsorok -----------------------------------------------------------------
#set heading(numbering: "1.1.")
#show heading: set text(font: "Libertinus Serif", weight: "bold")
#show heading.where(level: 1): it => {
  v(1.6em, weak: true)
  block(below: 1em, sticky: true, text(size: 16pt, {
    if it.numbering != none { counter(heading).display("1."); h(0.6em) }
    it.body
  }))
}
#show heading.where(level: 2): it => block(above: 1.4em, below: 0.8em, sticky: true, text(size: 12.5pt, {
  if it.numbering != none { counter(heading).display(); h(0.5em) }
  it.body
}))
#show heading.where(level: 3): set text(size: 11pt, style: "italic")

// --- Ábrák, táblázatok, kódok ------------------------------------------------
#let fajta-nev(k) = if k == table { "táblázat" } else if k == raw { "kódrészlet" } else { "ábra" }
#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: raw): set figure.caption(position: top)
#show figure.caption: it => context {
  set text(size: 9.5pt)
  set par(justify: true, first-line-indent: 0pt)
  block(width: 100%, inset: (x: 0.8cm), align(center)[#strong[#it.counter.display(it.numbering). #fajta-nev(it.kind).] #it.body])
}
#set figure(gap: 0.8em)
#show figure: set block(above: 1.3em, below: 1.3em)
#show ref: it => {
  let el = it.element
  if el != none and el.func() == figure {
    link(el.location(), [#numbering(el.numbering, ..el.counter.at(el.location())). #fajta-nev(el.kind)])
  } else if el != none and el.func() == heading {
    link(el.location(), numbering("1.1", ..counter(heading).at(el.location())))
  } else if el != none and el.func() == math.equation {
    link(el.location(), numbering("(1)", ..counter(math.equation).at(el.location())))
  } else { it }
}

// Táblázatok: „booktabs” stílus – csak vízszintes vonalak, színek nélkül
#set table(
  stroke: (_, y) => if y == 0 { (top: 0.8pt + fekete, bottom: 0.5pt + fekete) } else { none },
  inset: (x: 6pt, y: 4.5pt),
)
#show table.cell.where(y: 0): set text(weight: "bold")
#show table: set text(size: 9.5pt)
#show table: set par(justify: false, first-line-indent: 0pt)
#show table: it => block(stroke: (bottom: 0.8pt + fekete), it)

#show raw.where(block: true): it => block(
  width: 100%, fill: luma(247), inset: (x: 10pt, y: 8pt),
  stroke: 0.4pt + luma(190),
  { set par(justify: false); set text(size: 7.8pt); it },
)

#let megjegyzes(cim, body) = block(width: 100%, inset: 9pt, stroke: 0.5pt + luma(160), breakable: false, {
  set par(first-line-indent: 0pt)
  set text(size: 9.5pt)
  [#strong(cim) #h(0.4em) #body]
})

// ============================================================================
//  CÍMLAP (oldalszám nélkül)
// ============================================================================
#page(header: none, footer: none, margin: (x: 2.5cm, y: 3cm), {
  set par(first-line-indent: 0pt, justify: false)
  align(center, {
    text(size: 13pt, smallcaps(meta.intezmeny))
    v(0.2cm)
    text(size: 12pt, meta.targy)
    v(0.3cm)
    line(length: 60%, stroke: 0.5pt)
    v(4.2cm)
    text(size: 11pt, tracking: 3pt)[BESZÁMOLÓ]
    v(0.8cm)
    text(size: 22pt, weight: "bold", meta.cim)
    v(0.5cm)
    text(size: 13.5pt, style: "italic", meta.alcim)
    v(0.5cm)
    text(size: 11pt)[Infrastruktúra mint kód (Terraform) alapú megvalósítás és mérések]
  })
  v(1fr)
  grid(columns: (1fr, 1fr), align: (left + bottom, right + bottom),
    [#text(size: 10pt, fill: szurke)[Készítették:] \ #v(0.1cm) #for n in meta.szerzok [#text(size: 12.5pt, n) \ ]],
    text(size: 11pt, meta.datum),
  )
})
// A címlap nem kap oldalszámot – a számozás a következő oldalon 1-gyel indul.
// (Ha a címlapot is számolni szeretnétek, töröljétek a következő sort.)
#counter(page).update(1)

// ============================================================================
//  TARTALOMJEGYZÉK
// ============================================================================
#{
  show outline.entry.where(level: 1): it => { v(0.15em); strong(it) }
  outline(title: [Tartalomjegyzék], depth: 2, indent: 1.5em)
}
#pagebreak()

// ============================================================================
= Bevezetés
// ============================================================================

A _multi-cloud_ stratégia, vagyis több független felhőszolgáltató párhuzamos használata, a szolgáltatófüggőség csökkentését, a rendelkezésre állás növelését és a költségek optimalizálását ígéri @petcu2013multicloud @tomarchio2020multicloud. A Kubernetes @burns2016borg elvben szolgáltatófüggetlen réteget ad, a klasztereket mégis szinte mindig egy régión belül építik fel. Ennek oka a vezérlősík késleltetésérzékenysége: a klaszter állapotát tároló etcd a Raft konszenzusra épül @ongaro2014raft, és minden írás a tagok többségének visszaigazolására vár.

A munka ezt az ökölszabályt szándékosan megsérti: három szolgáltató egy-egy virtuális gépéből, két kontinensre kiterjedő, egyetlen klasztert épít. A kérdés hallgatói környezetben gyakorlati is, mert az oktatási kvóták (AWS Academy, Google Cloud próbakredit) és egy otthoni szerver együtt költségmentes kapacitást adnak. A célok:
+ a teljes környezet reprodukálható felépítése Terraformmal (k3s, Tailscale, cloud-init);
+ a három tagú, felhőközi etcd-vezérlősík viselkedésének mérése;
+ a pod-elhelyezés hatásának kimutatása egy webalkalmazás és egy adatbázis példáján.

// ============================================================================
= Háttér <irodalom>
// ============================================================================

== Multi-cloud és kifeszített klaszterek

Petcu @petcu2013multicloud a multi-cloud fő motivációiként a szolgáltatófüggőség elkerülését, a jogszabályi megfelelést és a katasztrófa-helyreállítást nevezi meg, fő nehézségként pedig a heterogén API-kat és hálózati modelleket. Tomarchio és szerzőtársai áttekintése @tomarchio2020multicloud szerint az orkesztrációs megoldások többsége _föderációt_ valósít meg: minden felhőben külön klaszter fut, és egy felső réteg (például Karmada @karmada vagy Liqo @iorio2022liqo) osztja szét a terhelést. A jelen munka a ritkábban vizsgált _kifeszített klasztert_ (stretched cluster) valósítja meg: egyetlen vezérlősík, különböző helyszíneken futó node-okkal.

== Kubernetes, etcd és Raft

A Kubernetes vezérlősíkja a `kube-apiserver`, az etcd, a scheduler és a controller-manager; a node-okon a `kubelet`, a containerd és a CNI-bővítmény fut @k8sdocs. Minden vezérlőhurok az API-szerveren át ír és olvas, a teljes állapot az etcd-ben van, ezért az etcd késleltetése közvetlenül meghatározza az ütemezés és a hibakezelés sebességét.

Az etcd Raft-algoritmusában @ongaro2014raft egy _leader_ fogadja az írásokat, replikálja a _follower_-ekre, és akkor véglegesíti, amikor a többség (3 tagból 2) visszaigazolta. Három tagból egy kiesése tolerálható; partíció esetén a kisebbségben maradt tag nem ír (konzisztencia a rendelkezésre állás előtt @brewer2012cap). A Kubernetes alapértelmezett olvasásai is konzisztensek @k8sapiconcepts: a leadernek egy heartbeat-körrel meg kell erősítenie a vezető szerepét (_ReadIndex_). Jelölje $R_(A L)$ a kérést fogadó API-szerver és a leader közötti RTT-t (a leaderen 0), $R_"min"$ a leader és a legközelebbi follower közötti RTT-t, $t_"fsync"$ a napló lemezre írásának idejét. Ekkor az írás, illetve a konzisztens olvasás késleltetésének alsó becslése:

$ t_"írás" gt.eq R_(A L) + R_"min" + t_"fsync", quad quad t_"olvasás" gt.eq R_(A L) + R_"min" $ <eq-olvasas>

Az etcd alapértelmezett időzítése (100 ms heartbeat, 1000 ms választási időkorlát) adatközponton belüli használatra való; az ajánlás szerint a heartbeat a legnagyobb RTT nagyságrendjébe, a választási időkorlát ennek legalább tízszeresére essen @etcdtuning.

== k3s

A k3s CNCF-tanúsított, egyetlen binárisba csomagolt Kubernetes-disztribúció @k3sdocs. Több szerver esetén (`cluster-init`) beágyazott etcd-t futtat, beépítve tartalmazza a Flannel CNI-t (VXLAN), a CoreDNS-t és a local-path tárolót. Könnyűsúlyú disztribúciók összehasonlításában a vezérlősík-műveletekben a legjobbak között volt @koziolek2023lightweight @bohm2021profiling, de ezek a mérések egyetlen LAN-on készültek. A forráskód @k3ssource alapján a jelen munka szempontjából lényeges, hogy a k3s az etcd-t *500 ms* heartbeat-tel és *5000 ms* választási időkorláttal indítja (ötször lazábban az etcd alapértékeinél), az új szervert előbb nem szavazó _learner_ tagként veszi fel @etcdlearner, és a szerveren futó API-szerver a helyi etcd-taghoz kapcsolódik.

== Overlay hálózat és infrastruktúra mint kód

A felhőkben futó gépek nem érik el egymás privát címét, az on-prem gép pedig NAT mögött van. A Tailscale a WireGuard @donenfeld2017wireguard protokollra épülő mesh-VPN: a koordinációs szerver csak kulcsokat és végpontcímeket oszt, a forgalom pont-pont halad, NAT-átjárásra STUN-alapú lyukfúrást használ, és csak ennek kudarcakor tér át DERP relére @tailscale2020nat. Minden gép stabil `100.64.0.0/10`-beli címet kap. Az infrastruktúra mint kód (IaC) szemléletben gépi definíciós fájlok írják le a környezetet, ami reprodukálhatóságot és verziókezelést ad @morris2020iac @rahman2019iac. A Terraform @terraformdocs szolgáltatónkénti providerekkel egy projektben kezel több felhőt; a gépek első indításkori konfigurálását mindhárom platformon a cloud-init @cloudinitdocs végzi.

// ============================================================================
= Rendszerterv és megvalósítás <megvalositas>
// ============================================================================

== Infrastruktúra

A klaszter három, szándékosan heterogén virtuális gépből áll (@tab-vm, @fig-arch). Eltér a hipervizor, a hálózati modell és a hitelesítés módja is. A Proxmox és a GCP node Európában, egymáshoz közel van, az AWS node viszont az Egyesült Államokban fut, mert a Learner Lab csak a `us-east-1` és a `us-west-2` régiót engedi. Mindhárom node `k3s server`: control plane, etcd-tag és worker egyben. A `k3s-pmx` indítja a klasztert, a másik kettő learnerként csatlakozik, majd szavazó taggá válik. A vezérlősík topológiáját a @fig-topo mutatja.

#figure(
  table(
    columns: (auto, 1.25fr, 1.5fr, 1fr),
    align: (left, left, left, left),
    table.header[Node][Platform / régió][Méret][Hálózat],
    [`k3s-pmx`], [Proxmox VE, on-prem], [#csomopontok.at(0).vm], [LAN, otthoni NAT],
    [`k3s-gcp`], [GCE, #csomopontok.at(1).hely], [#csomopontok.at(1).vm], [VPC, publikus IP],
    [`k3s-aws`], [AWS Learner Lab, #csomopontok.at(2).hely], [#csomopontok.at(2).vm], [VPC, publikus IP],
  ),
  caption: [A klaszter csomópontjai (Ubuntu Server 24.04 LTS, amd64). A futó gépeket az M1–M3. melléklet mutatja.],
) <tab-vm>

#figure(
  scale(72%, reflow: true, architektura()),
  caption: [A klaszter architektúrája: felhőnként egy VM, köztük Tailscale (WireGuard) mesh.],
) <fig-arch>

#figure(
  topologiak(hossz: 0.9cm),
  caption: [A vezérlősík: három k3s server, a három etcd-tag Raft protokollal replikál. Egy tag kiesését a klaszter túléli.],
) <fig-topo>

== A Terraform-projekt

A teljes környezetet egyetlen Terraform-projekt írja le (@fig-tf) a `bpg/proxmox`, `hashicorp/aws` és `hashicorp/google` providerekkel. A node-ok egy leíró térképben szerepelnek, amelyből egy `for` kifejezés képzi az aktív node-ok halmazát, így egy platform egyetlen kapcsolóval (`enable_gcp`, `enable_oci`) bevonható vagy kihagyható. A k3s tokent a `random_password` erőforrás generálja, a többi titok (Tailscale auth kulcs, Proxmox hozzáférés) `sensitive` változóként egy gitből kizárt fájlba kerül.

#figure(
  scale(85%, reflow: true, terraform-felepites()),
  caption: [A Terraform-projekt szerkezete. A közös cloud-init.tf node-onkénti user data-t állít elő, amelyet a három platform eltérő módon ad át a gépnek.],
) <fig-tf>

A platformok közötti különbségeket a projekt elrejti. *Proxmox:* a VM egy Ubuntu-sablon teljes klónja; a cloud-init snippetet a provider SSH-n tölti fel, mert a Proxmox API erre nem képes. *GCE:* saját VPC és alhálózat, `e2-medium` példány, a user data a `user-data` metaadat-kulcsba kerül. (Az ingyenes `e2-micro` 1 GB memóriája kevés egy etcd-t futtató szervernek @gcpe2.) *AWS:* saját VPC, internet-átjáró és biztonsági csoport; az alhálózat olyan zónába kerül, amely kínálja a `t3.medium` típust, a példányon kötelező az IMDSv2. Mindkét nyilvános felhőben csak két bejövő szabály van: SSH az adminisztrátori címtartományból és UDP 41641 a közvetlen Tailscale-kapcsolatokhoz. A Kubernetes portjai kívülről nem érhetők el.

== Bootstrap: cloud-init, Tailscale, k3s

A cloud-init által futtatott bootstrap-szkript kiterjeszti a gyökér fájlrendszert, kikapcsolja a swapet, telepíti a Tailscale-t, megírja a k3s konfigurációját (@code-k3s), és telepíti a k3s szervert. A gépek párhuzamosan indulnak (@fig-boot); a csatlakozó node-ok a Tailscale-névfeloldással megkeresik az init node-ot, és addig várnak, amíg annak API-ja válaszol. A k3s ezután learnerként veszi fel őket, és egyenként lépteti elő őket szavazó taggá.

#figure(
  scale(88%, reflow: true, bootstrap-folyamat()),
  caption: [A node-ok párhuzamos bootstrap-folyamata. A csatlakozó node-ok megvárják az init node API-ját.],
) <fig-boot>

Mivel a k3s a node Tailscale-címére köt, az etcd-, az API- és a pod-forgalom is a `tailscale0` interfészen halad. A Tailscale 1280 bájtos MTU-ja miatt a pod-hálózat MTU-ja 1230 bájt. Az etcd időzítéseit nem módosítottuk: a mérések egyik kérdése, hogy a k3s alapértékei elégségesek-e.

#figure(
  ```yaml
  token: "${k3s_token}"
  cluster-init: true                  # csak az init node-on (k3s-pmx)
  server: "https://$INIT_IP:6443"     # a többi node-on
  node-ip: "$NODE_IP"                 # = tailscale ip -4
  advertise-address: "$NODE_IP"
  flannel-iface: tailscale0
  node-label: ["cloud=${provider}", "topology.kubernetes.io/region=${provider}"]
  disable: ["traefik"]
  ```,
  caption: [A bootstrap által írt /etc/rancher/k3s/config.yaml (rövidítve).],
) <code-k3s>

Az AWS Learner Lab ideiglenes hitelesítő adatokat ad, és a munkamenet végén leállítja a példányt. Ezt a klaszter túléli, mert a maradék két etcd-tag többséget alkot, a lemezen tárolt Tailscale- és k3s-állapot miatt pedig a node újraindításkor automatikusan visszacsatlakozik. A legfontosabb biztonsági kompromisszum, hogy a Tailscale-kulcs és a k3s token a cloud-init user data és a Terraform state része; ez lejáró kulccsal és védett state-tárolással kezelhető @rahman2019iac. Mivel a cloud-init csak az első indításkor fut, egy node újrakonfigurálása gépcserét jelent; előtte a régi node-ot a klaszterből és a tailnetből is el kell távolítani, különben az új gép `k3s-pmx-1` jellegű nevet kap.

== Tesztalkalmazás

A felhasználói szintű hatást egy kétrétegű alkalmazás méri (`k8s/demo`). A webapp egy keretrendszer nélküli Python-szolgáltatás három replikával, amely kérésenként *új adatbázis-kapcsolatot nyit*, és egyetlen `INSERT`-tel rögzíti a látogatást; a `/metrics` végponton kérésszámlálót és lekérdezési idő hisztogramot ad. A replikákat egy `topologySpreadConstraints` szabály osztja el a node-ok között, a szolgáltatás a 30080-as NodePorton érhető el a tailneten át. Az adatbázis egyreplikás PostgreSQL 17 `StatefulSet` node-hoz kötött `local-path` kötettel. Két elrendezést vizsgálunk: *P1*-ben a webapp és az adatbázis is az AWS node-on fut, *P2*-ben a webapp az AWS-en, az adatbázis a Proxmox node-on, így minden SQL-utasítás transzatlanti utat tesz meg. Ha $n_"SQL"$ a kérésenként egymás után végrehajtott hálózati körök száma, a P2 többletkésleltetése:

$ Delta t approx n_"SQL" dot R_"AWS–PMX" $ <eq-delta>

// ============================================================================
= Mérési módszertan <modszertan>
// ============================================================================

A környezetet `terraform apply` hozza létre, a méréseket szkriptek futtatják (`meresek/`), a nyers eredmények a tárolóban vannak. A felhőközi hálózat változékonysága miatt átlag helyett percentiliseket (p50, p95, p99) használunk, és minden mérésnél rögzítjük az etcd aktuális leaderét. A metrikákat a @tab-metrikak foglalja össze. Az itt közölt értékek egyetlen mérési sorozatból származnak (2026. december 3.).

#figure(
  table(
    columns: (auto, 1.2fr, 2fr),
    align: (left, left, left),
    table.header[Jel][Metrika][Eszköz / módszer],
    [M0], [Telepítési idő], [`terraform apply` kezdete → node `Ready`],
    [M1–M2], [RTT, jitter, kapcsolattípus], [`ping -c 600 -i 0.2`, `tailscale ping`; overlay és publikus IP],
    [M3], [TCP-áteresztés], [`iperf3 -t 30 -P 4`, mindkét irányban],
    [M4], [API-késleltetés], [200 GET / LIST / CREATE node-onként, a helyi API-szerverre],
    [M5], [etcd-metrikák], [WAL fsync, commit, peer RTT, leader-váltások],
    [M6], [Pod-indítás], [100 pod node-onként: létrehozás → `Ready`],
    [M7], [HTTP-teljesítmény], [k6 @k6docs, 1–100 VU, P1 / P2],
    [M8], [Adatbázis], [`pgbench -c 10 -T 120`, P1 / P2],
    [M9], [Hibatűrés], [az etcd leader node hirtelen leállítása],
  ),
  caption: [A mért metrikák és a mérési eszközök.],
) <tab-metrikak>

// ============================================================================
= Mérési eredmények <eredmenyek>
// ============================================================================

== Telepítés és hálózat (M0–M3)

A Terraform #ertek(telepites.erőforrás) erőforrást hoz létre, az apply #ertek(telepites.apply) perc alatt fut le. Az init node #ertek(telepites.pmx-ready), a csatlakozó node-ok #ertek(telepites.aws-ready)–#ertek(telepites.gcp-ready) perc után voltak `Ready` állapotban, vagyis a klaszter kb. 3 perc alatt áll fel.

#let par-nevek = (("pmx-gcp", "PMX – GCP"), ("pmx-aws", "PMX – AWS"), ("gcp-aws", "GCP – AWS"))
#let ket-szintu-fejlec = (_, y) => if y == 0 { (top: 0.8pt + fekete) } else if y == 1 { (bottom: 0.5pt + fekete) } else { none }
#figure(
  table(
    columns: (1.3fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: (left, center, center, center, center, center, center),
    stroke: ket-szintu-fejlec,
    table.header(
      table.cell(rowspan: 2, align: left + horizon)[Node-pár],
      table.cell(colspan: 3)[*Tailscale overlay*],
      table.cell(colspan: 2)[*Publikus IP*],
      table.cell(rowspan: 2, align: horizon)[Overlay-veszteség],
      ..([RTT (ms)], [jitter (ms)], [Mbit/s], [RTT (ms)], [Mbit/s]),
    ),
    ..par-nevek.map(((k, n)) => {
      let o = rtt.at(k)
      let r = iperf.at(k)
      let oh = calc.round((1 - r.overlay / r.publikus) * 100, digits: 0)
      ([#n], ertek(o.avg), ertek(o.jitter), ertek(r.overlay), ertek(rtt-publikus.at(k).avg), ertek(r.publikus), [#ertek(oh) %])
    }).flatten(),
  ),
  caption: [Átlagos RTT és jitter (600 ping) és TCP-áteresztés (iperf3, 4 folyam, 30 s, a két irány átlaga). Az utolsó oszlop az overlay áteresztés-vesztesége a publikus úthoz képest.],
) <tab-halozat>

#figure(
  grid(columns: (1fr, 1.6fr), gutter: 1em, align: horizon,
    rtt-hoterkep(rtt, hossz: 0.78cm),
    vonaldiagram(
      (("PMX – GCP"): iperf-idosor.at("pmx-gcp"), ("PMX – AWS"): iperf-idosor.at("pmx-aws"), ("GCP – AWS"): iperf-idosor.at("gcp-aws")),
      x: range(1, 31), x-lepes: 5, jelmagyarazat-koz: 3,
      x-cimke: [idő (s)], y-cimke: [Mbit/s], w: 9.5, h: 4.4, hossz: 0.62cm),
  ),
  caption: [Balra az overlay-RTT hőtérképe (ms), jobbra az overlay TCP-áteresztése másodpercenként.],
) <fig-rtt>

Mindhárom pár közvetlen WireGuard-kapcsolatot épített ki, DERP relére nem volt szükség (@tab-halozat). Az RTT a földrajzi távolságot követi: Európán belül 22,5 ms, a transzatlanti párokon 87–120 ms. A jitter mindenhol 1 ms alatti, csomagvesztés az overlay-en nem volt, a késleltetés tehát nagy, de kiszámítható. Az overlay RTT-többlete a mérési pontosságon belül van, kivéve a PMX–AWS párt (+5,5 ms), ahol a Tailscale UDP-forgalma valószínűleg más útvonalon halad, mint az ICMP. Az áteresztésben az overlay ára 2–17%, és a transzatlanti utakon nagyobb; a Proxmox node-ról induló párokon az újraküldések száma is kétszeres. Valószínű ok a kisebb MTU és a felhasználói térben futó WireGuard. A @fig-rtt idősorán jól látszik a TCP lassú indulása a nagy RTT-jű utakon (az első másodpercben 133, illetve 316 Mbit/s). A leglassabb pár (PMX–AWS, 516 Mbit/s, 120 ms) egyben a P2 elrendezés adatbázis-forgalmának útja. Módszertani megjegyzés: a Proxmox node-ról indított _publikus_ pingek 44–46%-a elveszett, miközben ugyanazon az internetkapcsolaton az overlay-forgalom veszteségmentes volt. Ez az otthoni router vagy a szolgáltató ICMP-korlátozására utal, ezért a publikus RTT-t a beérkezett válaszokból számoltuk, a veszteséget nem tekintjük valósnak.

== Kubernetes API és vezérlősík (M4–M6)

Az etcd leadere a mérés teljes ideje alatt a Proxmox node volt, és az első választás után egyetlen leader-váltás sem történt, a k3s lazább időzítése tehát transzatlanti RTT mellett is stabil. A leaderen a backend commit p99 értéke 6,6 ms volt, a leader és a követők közötti peer RTT p99 pedig a GCP felé kb. 101 ms, az AWS felé kb. 405 ms (az etcd hisztogramjának kétszeres vödrei miatt ezek felső becslések; a transzatlanti értékben a terhelés alatti torlódás is benne van). A @tab-api a kéréseket fogadó node szerint bontja a késleltetést.

#figure(
  table(
    columns: (1.5fr, 1.1fr, 1fr, 1fr, 1fr, 1.1fr, 1.1fr),
    align: (left, center, center, center, center, center, center),
    table.header[API-szerver][$R_(A L)$ (ms)][GET][LIST][CREATE][WAL fsync p99][Pod-indítás (s)],
    ..(("pmx", "PMX (leader)"), ("gcp", "GCP"), ("aws", "AWS")).map(((k, n)) => {
      let a = api-node.at(k)
      ([#n], ertek(a.r-leader), ertek(a.get), ertek(a.list), ertek(a.create), ertek(a.fsync), ertek(pod-start.at(k)))
    }).flatten(),
  ),
  caption: [Kubernetes API-késleltetés mediánja (ms, node-onként 200 kérés a helyi API-szerverre), az etcd WAL fsync p99 értéke és 100 pod indításának mediánja.],
) <tab-api>

#figure(
  oszlopdiagram(("PMX (leader)", "GCP", "AWS"), ("GET", "LIST", "CREATE"),
    ("pmx", "gcp", "aws").map(k => (api-node.at(k).get, api-node.at(k).list, api-node.at(k).create)),
    y-cimke: [medián (ms)], w: 13, h: 4.6, hossz: 0.8cm),
  caption: [Az API-kérések mediánja a kérést fogadó node szerint. A késleltetés a leadertől mért távolsággal nő.],
) <fig-api>

Az eredmény (@fig-api) jól egyezik az @eq-olvasas becsléssel. A leaderen $R_(A L) = 0$, és a 24 ms-os GET nagyjából a ReadIndex-hez szükséges PMX–GCP körnek (22,5 ms) felel meg. A GCP node-on ehhez egy további PMX–GCP RTT, az AWS node-on egy transzatlanti RTT adódik. A CREATE alig lassabb a GET-nél, mert a leader WAL fsync ideje p99-ben is csak 12 ms. A többséget a két európai tag adja, ezért a transzatlanti AWS-tag nem lassítja a commitot, csak lemaradva követi a naplót. A pod-indítás a leader node-on 1 s-os, a másik kettőn 19 s-os medián, mert ott minden állapotfrissítés a WAN-on át jut a leaderhez, és ezek a gépek kisebbek, megosztott CPU-júak.

== Alkalmazás (M7–M8)

#let esetek = ("P1", "P2")
#figure(
  table(
    columns: (1.6fr, 1fr, 1fr, 1fr, 1fr, 1.2fr, 1.2fr),
    align: (left, center, center, center, center, center, center),
    stroke: ket-szintu-fejlec,
    table.header(
      table.cell(rowspan: 2, align: left + horizon)[Elrendezés],
      table.cell(colspan: 4)[*k6, 50 VU, 5 perc*],
      table.cell(colspan: 2)[*pgbench, 10 kliens*],
      ..([p50 (ms)], [p95 (ms)], [p99 (ms)], [req/s], [TPS], [késl. (ms)]),
    ),
    [P1 – DB helyben (AWS)], ertek(http.P1.p50), ertek(http.P1.p95), ertek(http.P1.p99), ertek(http.P1.rps), ertek(pgbench.P1.tps), ertek(pgbench.P1.lat),
    [P2 – DB a Proxmoxon], ertek(http.P2.p50), ertek(http.P2.p95), ertek(http.P2.p99), ertek(http.P2.rps), ertek(pgbench.P2.tps), ertek(pgbench.P2.lat),
  ),
  caption: [HTTP- és adatbázis-teljesítmény a két elrendezésben. A k6-futásokban hiba nem volt.],
) <tab-http>

#figure(
  grid(columns: (1fr, 1fr), gutter: 1em,
    oszlopdiagram(esetek, ("p50", "p95", "p99"), esetek.map(e => (http.at(e).p50, http.at(e).p95, http.at(e).p99)),
      y-cimke: [válaszidő (ms)], w: 8.6, h: 4.6, hossz: 0.64cm),
    vonaldiagram(skala, x: vu-szintek, x-cimke: [VU (log skála)], y-cimke: [req/s], log-x: true, w: 8.6, h: 4.6, hossz: 0.64cm),
  ),
  caption: [Balra a HTTP-válaszidő percentilisei 50 VU mellett, jobbra az áteresztés a párhuzamos felhasználók számának függvényében.],
) <fig-http>

A legtisztább képet a pgbench adja, mert tartós kapcsolatokat használ (@tab-http). P1-ben 1460 TPS, P2-ben 11,2 TPS: *130-szoros* különbség. Egy TPC-B jellegű tranzakció hét egymás utáni SQL-utasítás, és 7 × 119,8 ms ≈ 839 ms, ami jól egyezik a mért 889 ms-mal (@eq-delta). A webappnál P2-ben 1 VU mellett a medián 854 ms, mert a kapcsolatfelépítés, a hitelesítés és az `INSERT` is egymás után vár a hálózatra. A P2 áteresztése 100 VU-ig közel lineárisan nő (@fig-http), mert a szűk keresztmetszet a várakozás, nem a CPU. P1-ben 25 VU felett 74 req/s-nál telítődik, mert a `t3.medium` két vCPU-ján fut a k6, a webapp és a PostgreSQL is; ezért 50 VU mellett P1 mediánja (648 ms) már csak kevéssel jobb, mint P2-é.

Váratlan eredmény, hogy P1-ben is 137 ms a medián 1 VU mellett. Ennek oka a DNS: a klaszter egyetlen CoreDNS-replikája a Proxmox node-on fut, így az AWS-en futó podok minden névfeloldása transzatlanti utat tesz meg. A k3s alapértelmezett DNS-telepítése nem veszi figyelembe az elhelyezést.

== Hibatűrés (M9) <hibaturés>

A Proxmox node-ot, amely az etcd leadere volt, a hipervizoron `qm stop` paranccsal állítottuk le (áramtalanítás). Az írásokat 0,5 s-onként próbáltuk a GCP node API-szerverén át, a tesztpod `tolerationSeconds` értékét 300 s helyett 30 s-ra állítottuk.

#figure(
  table(
    columns: (2.2fr, 1fr),
    align: (left, center),
    table.header[Esemény (a leállítástól mérve)][Idő (s)],
    [Írások újra sikeresek (új leader: GCP)], ertek(failover.api-kiesés),
    [Node `NotReady`], ertek(failover.node-notready),
    [Pod `Ready` másik node-on], ertek(failover.pod-ujraindulas),
  ),
  caption: [Az etcd leader node leállításának hatása.],
) <tab-failover>

Az írások 6,2 s után ismét sikeresek voltak, ami a k3s 5 s-os választási időkorlátjával egyezik; az új leader a GCP node lett (@tab-failover). A node-ot viszont a Kubernetes csak 83,5 s után jelölte elérhetetlennek, a pod pedig 118 s után indult el másik node-on. Az alkalmazás kiesését tehát nem az etcd, hanem a node-hiba észlelése és a pod-kiszorítás határozza meg. A `local-path` kötetű adatbázis nem költözhetett, így a node visszatéréséig elérhetetlen volt. Az újraindított VM 26,5 s után `Ready` lett, és automatikusan visszacsatlakozott az etcd-be.

// ============================================================================
= Értékelés <ertekeles>
// ============================================================================

A mérések három gyakorlati ajánlásra vezetnek. (1) Az etcd leadere egy európai tagon legyen (`etcdctl move-leader`), a kliensek pedig európai API-szervert használjanak: így a többség a két közeli tagból áll, és a transzatlanti tag nem lassítja a vezérlősíkot. Ha az egyik európai tag kiesik, a többséghez már az AWS-tag kell, és minden írás transzatlanti RTT-t vár. (2) Az egymással beszélgető komponenseket (alkalmazás és adatbázis, alkalmazás és DNS) egy felhőbe kell tenni; „chatty” alkalmazásoknál a felhőközi elhelyezés a körök számával arányosan büntet (@eq-delta). (3) Az állapotot tartó szolgáltatásokhoz replikált tároló vagy adatbázis-szintű replikáció kell, különben a node kiesése az adat kiesése is.

A földrajzi aszimmetria miatt az is számít, *melyik* tag esik ki. Az AWS-tag kiesése (például a Learner Lab munkamenet végén) gyakorlatilag észrevétlen, mert a többség és a leader is Európában marad. Egy európai tag kiesése után viszont a többséghez az AWS-tag is kell, így "min" RTT-vé válik, és a vezérlősík minden írása kb. 120 ms-mal lassabb lesz. Ha a kieső tag éppen a leader, az írások a választási időkorlát (5 s) lejártáig szünetelnek, ahogy az M9 mérés is mutatta.

A @tab-becsles az egyszerű RTT-alapú modellt veti össze a mérésekkel. A becslés mindenhol alulról, legfeljebb 10%-os eltéréssel közelíti a mért értéket; a különbség a feldolgozási idő és a lemezírás. A modell tehát elég pontos ahhoz, hogy egy kifeszített klaszter késleltetését a node-ok közötti ping alapján előre meg lehessen becsülni.

#figure(
  table(
    columns: (2.2fr, 2fr, 1fr, 1fr),
    align: (left, left, center, center),
    table.header[Mennyiség][Modell][Becslés][Mért],
    [GET medián, PMX (leader)], [$R_"PMX–GCP"$], [22,5 ms], [24,2 ms],
    [GET medián, GCP], [$2 dot R_"PMX–GCP"$], [45,0 ms], [49,9 ms],
    [GET medián, AWS], [$R_"PMX–AWS" + R_"PMX–GCP"$], [142,3 ms], [146,3 ms],
    [pgbench tranzakció, P2], [$7 dot R_"PMX–AWS"$], [839 ms], [889 ms],
    [Írási kiesés a leader elvesztésekor], [választási időkorlát (k3s)], [≥ 5 s], [6,2 s],
  ),
  caption: [Az @eq-olvasas és a @eq-delta egyenletre épülő becslés és a mért értékek.],
) <tab-becsles>

*Kifeszített klaszter vagy föderáció?* A mérések alapján a két megközelítés közötti választás jól indokolható (@tab-osszevetes). A kifeszített klaszter egyszerű: egyetlen API, egyetlen ütemező, a podok bármely felhőbe kerülhetnek, és a felhők közötti átállás automatikus. Ennek ára, hogy a vezérlősík késleltetése a leadertől mért RTT-vel nő, és egy hálózati partíció a kisebbségben maradt felhőt írásképtelenné teszi. A föderációban minden felhő önálló, gyors vezérlősíkot kap, cserébe a felhők közötti elhelyezést és átállást egy külön réteg (és az üzemeltető) kezeli.

#figure(
  table(
    columns: (1.4fr, 1.6fr, 1.6fr),
    align: (left, left, left),
    table.header[Szempont][Kifeszített klaszter (jelen munka)][Föderáció (pl. Karmada, Liqo)],
    [Vezérlősík-késleltetés], [a leadertől mért RTT-vel nő (24–146 ms)], [helyi, felhőn belüli],
    [Partíció hatása], [a kisebbségi felhő nem ír], [minden klaszter tovább működik],
    [Átállás felhők között], [automatikus (új leader 6 s, pod 118 s)], [a föderációs réteg vagy kézi beavatkozás],
    [Üzemeltetés], [egy klaszter, egy `terraform apply`], [klaszterenként külön életciklus],
    [Méretezhetőség], [kevés node, kis RTT-különbség], [sok régió, nagy távolság],
  ),
  caption: [A kifeszített klaszter és a klaszterföderáció összevetése a mérési eredmények alapján.],
) <tab-osszevetes>

*Korlátok.* Egy klaszter, három node és egyetlen mérési sorozat: az eredmények nagyságrendileg megbízhatók, de nem általánosíthatók más régiókra és napszakokra. A felhős gépek megosztott CPU-júak, ami zajt visz a mérésekbe, a Learner Lab munkamenet-korlátja pedig kizárja a hosszabb, például 24 órás méréseket.

#pagebreak(weak: true)
// ============================================================================
= Összegzés <osszegzes>
// ============================================================================

Három szolgáltató (Proxmox VE, Google Compute Engine, AWS) egy-egy gépéből egyetlen k3s-klasztert építettünk, amelyet egy Terraform-projekt kb. 3 perc alatt hoz létre. A NAT, az eltérő hálózati modellek és a laborkorlátok kódként leírva, reprodukálhatóan áthidalhatók. A fő tanulságok:
- *A hálózat nagy, de kiszámítható.* 22–120 ms RTT, 1 ms alatti jitter, közvetlen WireGuard-kapcsolat mindenhol.
- *A leader helye számít, nem a leglassabb tag.* Az API-késleltetés a leaderen 24 ms, a transzatlanti node-on 146 ms; a k3s időzítése mellett leader-váltás nem volt.
- *A vezérlősík gyorsan, az alkalmazás lassan áll helyre.* Új leader 6 s alatt, a pod áthelyezése 118 s.
- *Az elhelyezés dönt.* A felhőközi adatbázis 130-szor kevesebb tranzakciót bír; a CoreDNS elhelyezése rejtett késleltetést okoz.

Továbblépésként kínálkozik a projektben már meglévő Oracle Cloud node bevonása (négy etcd-tag mellett a többség 3, így ez önmagában nem növeli a hibatűrést), replikált tárolás (például Longhorn) bevezetése és a CoreDNS node-onkénti futtatása. Nagyobb léptékben a klaszterföderáció (Karmada, Liqo) a járható út @karmada @iorio2022liqo.

// ============================================================================
#pagebreak()
#{
  set text(size: 9pt)
  set par(first-line-indent: 0pt, justify: false)
  bibliography("hivatkozasok.bib", title: [Irodalomjegyzék], style: "ieee")
}

// ============================================================================
//  MELLÉKLETEK – képernyőképek a futó virtuális gépekről
// ============================================================================
#pagebreak()
#heading(numbering: none)[Mellékletek]

A képernyőképek a mérések idején futó három, Terraform által létrehozott virtuális gépet mutatják a szolgáltatók kezelőfelületén.

#{
  counter(figure.where(kind: image)).update(0)
  set figure(numbering: n => "M" + str(n))
  let kep(utvonal, felirat) = figure(
    block(stroke: 0.5pt + luma(160), inset: 2pt, image(utvonal, width: 100%)),
    caption: felirat,
  )

  [#kep("pics/proxmox.png", [A `k3s-pmx` VM (VM 320) a Proxmox VE felületén: 4 vCPU, 8 GiB memória, 64 GiB lemez.]) <mell-pmx>]
  [#kep("pics/google_cloud.png", [A `k3s-gcp` példány a Google Cloud konzolon, az `europe-west3-a` zónában.]) <mell-gcp>]
  [#kep("pics/aws.png", [A `k3s-aws` példány az AWS EC2 konzolon (Learner Lab, `us-east-1`, `t3.medium`).]) <mell-aws>]
}
