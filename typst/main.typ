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
  [#v#if mertekegyseg != "" [#h(0.15em)#mertekegyseg]]
}

// --- Dokumentum-beállítások --------------------------------------------------
#set document(title: meta.cim, author: meta.szerzok)
#set text(lang: "hu", font: "Libertinus Serif", size: 10.5pt, fill: fekete)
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
    text(size: 11pt)[Infrastruktúra mint kód (Terraform) alapú megvalósítás és mérési terv]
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
//  KIVONAT + TARTALOM
// ============================================================================
#heading(numbering: none, outlined: false)[Kivonat]

A beszámoló azt vizsgálja, hogy a könnyűsúlyú k3s Kubernetes-disztribúcióval mennyire építhető működőképes klaszter három, egymástól független infrastruktúra-szolgáltató egy-egy virtuális gépéből. A három szolgáltató egy saját üzemeltetésű Proxmox VE hipervizor, a Google Compute Engine (`europe-west3`, Frankfurt) és az Amazon Web Services (AWS Academy Learner Lab, `us-east-1`). A teljes infrastruktúrát egyetlen Terraform-projekt hozza létre. A gépek konfigurálását cloud-init végzi: telepíti a Tailscale-t és a k3s-t. A csomópontok a WireGuard-alapú Tailscale overlay-en kommunikálnak, így a NAT mögötti on-prem gép is egyenrangú tagja a klaszternek. A megvalósított változatban mindhárom node k3s server: egyszerre control plane, beágyazott etcd-tag és worker. Ezt összevetjük az egy masteres, két workeres elrendezéssel. A mérési terv kiterjed a csomópontok közötti késleltetésre és jitterre, az áteresztőképességre, a Kubernetes API válaszidejére, az etcd-metrikákra, egy webalkalmazás és egy PostgreSQL-adatbázis teljesítményére, valamint a hibatűrésre.

#v(0.5em)
#par(first-line-indent: 0pt)[*Kulcsszavak:* multi-cloud, Kubernetes, k3s, Terraform, cloud-init, Tailscale, WireGuard, etcd, Raft, késleltetés]

#v(1em)
#{
  show outline.entry.where(level: 1): it => { v(0.3em); strong(it) }
  outline(title: [Tartalomjegyzék], depth: 2, indent: 1.5em)
}

// ============================================================================
= Bevezetés
// ============================================================================

A felhőalapú számítástechnika mára az informatikai infrastruktúra alapértelmezett üzemeltetési modelljévé vált. A NIST definíciója szerint a felhő igény szerint, hálózaton keresztül elérhető, rugalmasan skálázható és mért szolgáltatásként nyújtott erőforrás-készlet @mell2011nist. A szervezetek azonban egyre ritkábban kötődnek egyetlen szolgáltatóhoz. A _multi-cloud_ stratégia, vagyis több nyilvános és/vagy magánfelhő párhuzamos használata, a szolgáltatófüggőség (_vendor lock-in_) csökkentését, a rendelkezésre állás növelését és a költségek optimalizálását ígéri @petcu2013multicloud @tomarchio2020multicloud.

A konténer-orkesztrációban de facto szabvánnyá vált Kubernetes @burns2016borg @k8sdocs elvben szolgáltatófüggetlen absztrakciós réteget kínál. A gyakorlatban viszont a klasztereket szinte mindig egyetlen régión belül építik fel. Ennek oka a vezérlősík (control plane) érzékenysége a hálózati késleltetésre: a klaszter állapotát tároló etcd a Raft konszenzusalgoritmusra épül @ongaro2014raft, és minden írás a tagok többségének visszaigazolására vár.

A munka kérdése ezért kísérleti jellegű: mi történik, ha ezt az ökölszabályt szándékosan megsértjük, és három különböző szolgáltató egy-egy virtuális gépéből építünk egyetlen klasztert, ráadásul két kontinensre kiterjedően? Hallgatói környezetben ez gyakorlati kérdés is. Az oktatási és próbaidőszaki kvóták (AWS Academy, Google Cloud próbakredit) és egy otthoni Proxmox szerver kombinálásával jelentős kapacitás érhető el költségmentesen, feltéve, hogy a hálózati többletköltség elfogadható, és a heterogén környezet reprodukálhatóan felépíthető. Utóbbit az infrastruktúra mint kód (IaC) szemlélet biztosítja: a teljes környezetet egyetlen Terraform-projekt írja le @morris2020iac.

A beszámoló célkitűzései:
+ áttekinteni a multi-cloud Kubernetes, a könnyűsúlyú disztribúciók, az overlay hálózatok és az IaC szakirodalmát;
+ Terraformmal reprodukálhatóan felépíteni egy három szolgáltatóra kiterjedő k3s klasztert Tailscale overlay-jel;
+ mérésekkel összehasonlítani két vezérlősík-topológiát (A: 3 × server, B: 1 server + 2 agent);
+ egy webalkalmazás és egy adatbázis példáján megmutatni a pod-elhelyezés hatását.

A felépítés a következő: irodalmi háttér (@irodalom. fejezet), rendszerterv (@terv.), megvalósítás (@megvalositas.), mérési módszertan (@modszertan.), mérési eredmények (@eredmenyek.), végül értékelés (@ertekeles.) és összegzés (@osszegzes. fejezet).

// ============================================================================
= Irodalmi áttekintés <irodalom>
// ============================================================================

== Multi-cloud és hibrid felhő

A szakirodalom megkülönbözteti a _hibrid felhőt_ (magán- és nyilvános felhő együttes használata) és a _multi-cloud_ megoldást (több, egymástól független felhőszolgáltató egyidejű használata), bár a kettő a gyakorlatban gyakran átfed @mell2011nist. Petcu @petcu2013multicloud a multi-cloud fő motivációiként a szolgáltatófüggőség elkerülését, a jogszabályi megfelelést, a terheléskiegyenlítést és a katasztrófa-helyreállítást nevezi meg. Kiemeli ugyanakkor a heterogén API-k és hálózati modellek okozta integrációs nehézségeket is. Tomarchio és szerzőtársai szisztematikus áttekintése @tomarchio2020multicloud szerint a multi-cloud orkesztrációs keretrendszerek többsége a klaszterek fölött épít réteget, vagyis több független klasztert hangol össze. Kevés munka foglalkozik egyetlen, több felhőre kifeszített klaszterrel.

== A Kubernetes architektúrája

A Kubernetes a Google belső Borg és Omega rendszereinek tapasztalataira épül @verma2015borg @burns2016borg. Architektúrája két részre bontható @k8sdocs. A _vezérlősík_ részei a `kube-apiserver`, az `etcd` kulcs-érték tár, a `kube-scheduler` és a `kube-controller-manager`. A _munkacsomópontokon_ a `kubelet`, a konténer-futtatókörnyezet (containerd), a `kube-proxy` és a CNI-bővítmény fut. Minden vezérlőhurok az API-szerveren keresztül olvas és ír, a klaszter teljes állapota pedig az etcd-ben van. Ezért az etcd késleltetése közvetlenül meghatározza az ütemezés, a skálázás és a hibakezelés sebességét.

== Az etcd és a Raft konszenzus

Az etcd a Raft algoritmust használja @ongaro2014raft. A tagok közül egy _leader_ fogadja az írásokat: a bejegyzést a saját naplójába írja, replikálja a _follower_-ekre, és akkor véglegesíti (_commit_), amikor a szavazó tagok többsége (3 tag esetén a leader és egy follower) visszaigazolta. Ebből a következők adódnak:

- *Írás.* Ha az írást fogadó etcd-tag nem a leader, a kérést továbbítja a leaderhez. Egy írás ideje így legalább az API-szervert kiszolgáló tag és a leader közötti RTT, plusz a leader és a hozzá legközelebbi follower közötti RTT, plusz a lemezre írás (`fsync`) ideje.
- *Olvasás.* A Kubernetes alapértelmezett, `resourceVersion` nélküli olvasásai konzisztens olvasások @k8sapiconcepts, amelyeket az etcd linearizálható olvasásként szolgál ki. Ehhez a leadernek egy heartbeat-körrel meg kell erősítenie a többségnél, hogy még ő a leader (_ReadIndex_), follower tag esetén pedig a kérés a leaderhez is eljut @ongaro2014raft. A konzisztens olvasás tehát szintén hálózati körutat igényel. Az újabb Kubernetes-verziók a konzisztens LIST kéréseket a watch cache-ből szolgálják ki, de a friss revíziót ekkor is az etcd-től kérdezik le @k8sapiconcepts.
- *Rendelkezésre állás.* Három szavazó tagból egy kiesése tolerálható, kettő kiesése után a klaszter nem tud írni. Négy tag esetén a többség 3, így továbbra is csak egy kiesés tolerálható. Hálózati partíció esetén a CAP-tétel értelmében @brewer2012cap az etcd a konzisztenciát választja: a kisebbségben maradt tag nem szolgál ki írást.
- *Időzítés.* Az etcd hangolási útmutatója szerint a heartbeat-intervallumot a tagok közötti legnagyobb RTT nagyságrendjére, a választási időkorlátot pedig ennek legalább tízszeresére kell állítani. Az etcd alapértékei (100 ms és 1000 ms) adatközponton belüli használatra valók @etcdtuning.

== Könnyűsúlyú Kubernetes: k3s

A k3s CNCF-tanúsított Kubernetes-disztribúció, amely egyetlen binárisba csomagolja a vezérlősík és a node összes komponensét. Egyetlen szerver esetén alapértelmezésben SQLite-ot használ (kine), több szerver esetén (`cluster-init`) beágyazott etcd-t indít @k3sdocs. A beágyazott etcd beállításai a jelen munka szempontjából lényegesek, ezért a k3s forráskódjából ellenőriztük őket @k3ssource:
- a k3s a beágyazott etcd-t *500 ms* heartbeat-intervallummal és *5000 ms* választási időkorláttal indítja, vagyis az etcd alapértékeinél ötször lazább időzítéssel; ez egy nagyságrendileg 100 ms-os interkontinentális RTT-t is bőven elvisel;
- a csatlakozó szervert először _learner_ tagként veszi fel (`MemberAddAsLearner`), amely replikálja a naplót, de nem szavaz és nem számít bele a többségbe; a leader akkor lépteti elő szavazó taggá, amikor utolérte a naplót @etcdlearner; egyszerre csak egy learner lehet, ezért a szerverek csatlakozása sorba rendeződik;
- a szerveren futó API-szerver alapértelmezésben a helyi etcd-taghoz kapcsolódik a loopback címen.

A k3s beépítve tartalmazza a Flannel CNI-t (VXLAN), a CoreDNS-t, a Traefik ingress-t és a local-path tároló-provisionert. Konfigurációja az `/etc/rancher/k3s/config.yaml` fájlban deklaratívan is megadható. Koziolek és Eskandani @koziolek2023lightweight, valamint Böhm és Wirtz @bohm2021profiling méréseiben a k3s a vezérlősík-műveletek és az erőforrásigény tekintetében a legjobbak között volt, ezek a mérések azonban egyetlen helyi hálózaton készültek.

== Overlay hálózat: WireGuard és Tailscale

A különböző felhőkben futó gépek nem érik el egymás privát címeit, az on-prem gép pedig NAT mögött van. A WireGuard @donenfeld2017wireguard minimalista, kernelszintű VPN-protokoll Curve25519 kulcscserével és ChaCha20-Poly1305 titkosítással. A Tailscale erre épülő menedzselt mesh-VPN. A koordinációs szerver csak a nyilvános kulcsokat és a végpontcímeket osztja szét, az adatforgalom pont-pont alapon halad. NAT-átjárásra STUN-alapú lyukfúrást használ. Ha közvetlen kapcsolat nem jön létre, a forgalom DERP relészervereken keresztül halad, ami jelentős többletkésleltetéssel jár @tailscale2020nat. Minden gép stabil, `100.64.0.0/10` tartománybeli címet kap a `tailscale0` interfészen.

== Infrastruktúra mint kód

Az _infrastruktúra mint kód_ (Infrastructure as Code, IaC) azt jelenti, hogy az infrastruktúrát gépileg feldolgozható definíciós fájlok írják le, nem kézi beavatkozások @morris2020iac. Rahman és szerzőtársai szisztematikus áttekintése @rahman2019iac szerint az IaC fő előnyei a reprodukálhatóság, a verziókezelhetőség és a környezetek közötti eltérések (_configuration drift_) csökkentése. A kutatások jelentős része ugyanakkor a hibákkal és a biztonsági kockázatokkal foglalkozik, például a definíciókba kerülő titkokkal. A Terraform @terraformdocs deklaratív nyelven (HCL) írja le az erőforrásokat. A szolgáltatóspecifikus _providerek_ révén egyetlen projektben kezelhető több felhő is, és egy függőségi gráf alapján párhuzamosan hozza létre az erőforrásokat. A virtuális gépek első indításkori konfigurációjának szabványos eszköze a cloud-init @cloudinitdocs, amelyet mindhárom vizsgált platform támogat.

== Kapcsolódó munkák

A több felhőre kiterjedő Kubernetes két fő megközelítése a klaszterföderáció és a kifeszített klaszter. _Klaszterföderáció_ esetén minden felhőben külön klaszter fut, és egy felső réteg (Karmada @karmada, Liqo @iorio2022liqo) osztja szét a munkaterhelést. A _kifeszített klaszter_ (stretched cluster) egyetlen vezérlősíkból áll, a node-ok pedig különböző helyszíneken vannak. A jelen munka a második, ritkábban vizsgált megközelítést valósítja meg kis léptékben, valós szolgáltatók között.

// ============================================================================
= Rendszerterv <terv>
// ============================================================================

== Infrastruktúra

A klaszter három virtuális gépből áll, szolgáltatónként egyből (@tab-vm). A választás szándékosan heterogén: eltér a hipervizor és a hálózati modell (otthoni NAT, Google VPC, AWS VPC), valamint a hitelesítés módja is (helyi API-felhasználó, felhasználói alkalmazás-hitelesítés, ideiglenes laborkulcsok). Földrajzilag aszimmetrikus a felállás. A Proxmox node egy európai otthoni laborban, a GCP node a frankfurti `europe-west3` régióban, egymáshoz viszonylag közel van. Az AWS node viszont az Egyesült Államok keleti partján, a `us-east-1` régióban fut, mert az AWS Academy Learner Lab csak a `us-east-1` és a `us-west-2` régiót engedi. A klaszter így interkontinentális: az AWS-hez vezető utak transzatlanti szakaszt tartalmaznak, ami nagyságrendileg 90–120 ms körüli RTT-t jelent.

#figure(
  table(
    columns: (auto, 1.25fr, 1.5fr, auto, 1fr),
    align: (left, left, left, center, left),
    table.header[Node][Platform / régió][Méret][Arch.][Hálózat],
    [`k3s-pmx`], [Proxmox VE, on-prem], [#csomopontok.at(0).vm], [amd64], [LAN, otthoni NAT],
    [`k3s-gcp`], [Google Compute Engine, #csomopontok.at(1).hely], [#csomopontok.at(1).vm], [amd64], [VPC, publikus IP],
    [`k3s-aws`], [AWS Learner Lab, #csomopontok.at(2).hely], [#csomopontok.at(2).vm], [amd64], [VPC, publikus IP],
  ),
  caption: [A klaszter csomópontjai a Terraform-változók alapértékei szerint. Operációs rendszer: Ubuntu Server 24.04 LTS.],
) <tab-vm>

A GCP-gép típusa `e2-medium` (2 vCPU, 4 GB). Az ingyenes `e2-micro` típus 1 GB memóriája kevés egy etcd-t futtató k3s szervernek @gcpe2, ezért a gép a Google Cloud próbaidőszaki kreditjéből fut. Mivel mindhárom node `amd64` architektúrájú, a konténerképeknek nem kell több architektúrát támogatniuk. A rendszer logikai felépítését a @fig-arch mutatja.

#figure(
  scale(66%, reflow: true, architektura()),
  caption: [A multi-cloud k3s klaszter architektúrája: felhőnként egy VM, a node-ok között Tailscale (WireGuard) mesh overlay.],
) <fig-arch>

== Vizsgált topológiák

A vizsgálat két vezérlősík-elrendezést hasonlít össze (@fig-topo):

- *„A” topológia (3 × server).* A Terraform-projekt ezt hozza létre. Mindhárom node `k3s server`, beágyazott etcd-vel. A `k3s-pmx` indítja a klasztert (`cluster-init`), a másik kettő learnerként csatlakozik, majd szavazó taggá válik. A vezérlősík bármely egy node kiesését túléli, de minden etcd-írás és konzisztens olvasás felhőközi Raft-kommunikációt igényel.
- *„B” topológia (1 server + 2 agent).* Egyetlen `k3s server` fut SQLite adattárral a Proxmox node-on, a másik két gép `k3s agent`. Nincs konszenzus, az adattár-műveletek lokálisak, de a master egyetlen hibapont (SPOF). Ezt az elrendezést a projekt jelenleg nem állítja elő közvetlenül. A szükséges bővítést a @b-topologia. alfejezet írja le.

#figure(
  topologiak(hossz: 0.92cm),
  caption: [A két vizsgált topológia. Az „A” változatban a három etcd-tag Raft protokollal replikál, a „B” változatban az agentek a master 6443-as portjához csatlakoznak.],
) <fig-topo>

== Tesztalkalmazás

A felhasználói szintű hatás mérésére egy szándékosan egyszerű, kétrétegű alkalmazás szolgál. A webapp egy állapotmentes REST API (Python FastAPI, 2 replika), amely kérésenként egy olvasó és minden tizedik kérésnél egy író SQL-lekérdezést futtat. Az adatbázis egy PostgreSQL 16 `StatefulSet` a k3s `local-path` kötetével. Mivel a Terraform-konfiguráció a Traefik ingress-t kikapcsolja (`k3s_disable = ["traefik"]`), a webapp `NodePort` szolgáltatáson érhető el a tailneten keresztül. Az elhelyezést a bootstrap által beállított `topology.kubernetes.io/region` címkékre (`proxmox`, `gcp`, `aws`) épülő `nodeAffinity` szabályok rögzítik. Két elrendezést vizsgálunk. *P1*-ben a webapp és az adatbázis ugyanazon a node-on (AWS) fut. *P2*-ben a webapp az AWS-en, az adatbázis a Proxmox node-on fut, így minden SQL-lekérdezés transzatlanti utat tesz meg. A topológiák és elhelyezések kombinációja négy mérési esetet ad: A-P1, A-P2, B-P1, B-P2.

// ============================================================================
= Megvalósítás <megvalositas>
// ============================================================================

== A Terraform-projekt felépítése

A teljes környezetet egyetlen Terraform-projekt írja le (@fig-tf). A projekt felépítése a következő:
- a `versions.tf` rögzíti a providereket: `bpg/proxmox` 0.78.1, `hashicorp/aws` \~> 5, `hashicorp/google` \~> 7, `oracle/oci` \~> 7, valamint a `random` és a `tls`;
- a `cloud-init.tf` minden node számára elkészíti a cloud-init user data-t;
- a `proxmox.tf`, az `aws.tf` és a `gcp.tf` platformonként a hálózatot és a virtuális gépet hozza létre;
- az `outputs.tf` adja vissza a publikus IP-ket és a kubeconfig letöltésére szolgáló parancsot.

A projekt egy Oracle Cloud node-ot (`oci.tf`) is tud kezelni, ezt a jelen mérésekhez kikapcsoljuk (`enable_oci = false`). A titkok (Tailscale auth kulcs, Proxmox hitelesítő adatok) egy külön, git által figyelmen kívül hagyott `secrets.auto.tfvars` fájlba kerülnek, és `sensitive` változóként vannak deklarálva.

#figure(
  scale(92%, reflow: true, terraform-felepites()),
  caption: [A Terraform-projekt szerkezete. A közös cloud-init.tf állítja elő a node-onkénti user data-t, amelyet a három platform eltérő módon ad át a gépnek.],
) <fig-tf>

A node-ok egyetlen leíró térképben (`local.all_nodes`) szerepelnek. Ebből egy `for` kifejezés képzi az aktív node-ok halmazát, így egy platform egyetlen kapcsolóval (`enable_gcp`, `enable_oci`) kihagyható vagy bevonható. A k3s csatlakozási tokent a `random_password` erőforrás generálja, így az sem kerül kézzel a kódba:

#figure(
  ```hcl
  resource "random_password" "k3s_token" { length = 48, special = false }

  locals {
    all_nodes = {
      pmx = { hostname = "k3s-pmx", provider = "proxmox", enabled = true }
      aws = { hostname = "k3s-aws", provider = "aws",     enabled = true }
      oci = { hostname = "k3s-oci", provider = "oci",     enabled = var.enable_oci }
      gcp = { hostname = "k3s-gcp", provider = "gcp",     enabled = var.enable_gcp }
    }
    nodes = { for k, n in local.all_nodes : k => n if n.enabled }
  }
  ```,
  caption: [A node-ok leírása a cloud-init.tf fájlban (rövidítve).],
) <code-nodes>

== Platformonkénti erőforrások

*Proxmox.* A `proxmox_virtual_environment_vm` erőforrás egy Ubuntu-sablonból (VM 9999) teljes klónt készít (VM 320; 4 vCPU, 8 GB RAM, 64 GB lemez), statikus LAN-címmel. A Proxmox API nem tud cloud-init _snippetet_ feltölteni, ezért a provider ezt SSH-n keresztül írja a `snippets` tartalomtípusú tárolóra. A VM erre a fájlra hivatkozik (`user_data_file_id`).

*Google Compute Engine.* A `gcp.tf` saját VPC-hálózatot hoz létre automatikus alhálózatok nélkül, egy `10.50.0.0/24` alhálózattal a `europe-west3` régióban, valamint két tűzfalszabályt, amelyek a `k3s` hálózati címkével ellátott példányokra vonatkoznak. A példány `e2-medium` típusú, 30 GB-os `pd-balanced` rendszerlemezzel. Az Ubuntu 24.04 LTS képet a `ubuntu-2404-lts-amd64` képcsalád legfrissebb eleméből választja ki. A cloud-init user data a példány `user-data` metaadat-kulcsába kerül, amelyet az Ubuntu kép cloud-initje az első indításkor feldolgoz. A provider hitelesítése a `gcloud auth application-default login` paranccsal létrehozott alkalmazás-hitelesítő adatokkal történik.

*AWS.* Az `aws.tf` saját VPC-t, publikus alhálózatot, internet-átjárót, útvonaltáblát és biztonsági csoportot hoz létre. Az Ubuntu 24.04 AMI-t egy `aws_ami` adatforrás keresi ki (Canonical tulajdonos, legfrissebb kép). Az `aws_ec2_instance_type_offerings` adatforrás biztosítja, hogy az alhálózat olyan rendelkezésre állási zónába kerüljön, amely kínálja a `t3.medium` típust. A példányon kötelező az IMDSv2 (`http_tokens = "required"`), a gp3 rendszerlemez pedig titkosított.

*Tűzfal.* Mindkét nyilvános felhőben csak két bejövő szabály van: SSH az adminisztrátori címtartományból (`admin_cidr`) és UDP 41641 bárhonnan. Utóbbi a Tailscale közvetlen kapcsolataihoz kell, így elkerülhetők a DERP relék. A Kubernetes portjai (6443, 2379–2380, 10250, VXLAN 8472) kívülről nem érhetők el, a forgalom kizárólag a tailneten halad.

== Bootstrap: cloud-init és k3s

A Terraform csak az infrastruktúrát hozza létre, minden további lépést a `templates/bootstrap.sh.tftpl` sablonból generált szkript végez az első indításkor (@fig-boot). A szkript a következő lépéseket hajtja végre:
+ kiterjeszti a gyökér fájlrendszert (a Proxmox-sablon LVM-et használ, amelyet a cloud-init `growpart` modulja nem bővít);
+ kikapcsolja a swapet;
+ telepíti a Tailscale-t, és `k3s-<platform>` néven csatlakozik a tailnethez;
+ megírja a k3s konfigurációs fájlját, és telepíti a k3s szervert.

#figure(
  scale(90%, reflow: true, bootstrap-folyamat()),
  caption: [A node-ok párhuzamos bootstrap-folyamata. A csatlakozó node-ok a Tailscale-névfeloldással megkeresik az init node-ot, és megvárják, amíg az API-ja válaszol.],
) <fig-boot>

A három gép párhuzamosan indul. A csatlakozó node-ok a `tailscale ip -4 k3s-pmx` paranccsal kérdezik le az init node tailnet-címét, majd legfeljebb egy órán át 10 másodpercenként próbálják elérni a `https://<ip>:6443/cacerts` végpontot. Csak ezután írják meg a saját konfigurációjukat. A k3s ezután learnerként veszi fel őket az etcd-be, és egyenként lépteti elő őket szavazó taggá. A k3s konfigurációja a node Tailscale-címére köt (@code-k3s), így az etcd-, az API- és a pod-forgalom (VXLAN) is a `tailscale0` interfészen halad.

#figure(
  ```yaml
  token: "${k3s_token}"
  cluster-init: true                  # csak az init node-on (k3s-pmx)
  server: "https://$INIT_IP:6443"     # a többi node-on
  node-name: "${hostname}"
  node-ip: "$NODE_IP"                 # = tailscale ip -4
  advertise-address: "$NODE_IP"
  flannel-iface: tailscale0
  tls-san: ["$NODE_IP", "${hostname}"]
  node-label: ["cloud=${provider}", "topology.kubernetes.io/region=${provider}"]
  disable: ["traefik"]
  ```,
  caption: [A bootstrap-szkript által írt /etc/rancher/k3s/config.yaml (sablon, rövidítve).],
) <code-k3s>

A Tailscale MTU-ja 1280 bájt, így a Flannel VXLAN-fejléce (50 bájt) után a pod-hálózat MTU-ja 1230 bájt. Egy systemd drop-in (`PartOf=tailscaled.service`) gondoskodik arról, hogy a k3s a `tailscaled` újraindulásakor is újrainduljon, mert ilyenkor a VXLAN-eszköz elveszne. Az etcd időzítéseit a konfiguráció nem módosítja, így a k3s 500/5000 ms-os alapértékei érvényesek @k3ssource. A mérés egyik kérdése, hogy ezek a transzatlanti RTT és jitter mellett elegendőek-e a fölösleges leader-választások elkerüléséhez.

== A „B” topológia előállítása <b-topologia>

A projekt minden node-ot szerverként telepít. A „B” topológiához a node-leírást egy `role` mezővel kell bővíteni, és ezt a bootstrap-sablonnak is figyelembe kell vennie. Agent szerepben a `cluster-init` helyett csak a `server` kulcs kerül a konfigurációba, a telepítő pedig `sh -s - agent` paranccsal fut. Az init node-on ekkor a `cluster-init` is elhagyható, így a k3s SQLite adattárral indul. A két topológia így ugyanabból a kódbázisból, egyetlen változó átállításával és a node-ok cseréjével (`terraform apply -replace=...`) állítható elő, ami a mérések összehasonlíthatósága szempontjából lényeges.

== Üzemeltetési és biztonsági megfontolások

Az AWS Academy Learner Lab ideiglenes hitelesítő adatokat ad, és a labor-munkamenet végén leállítja a példányt. Három etcd-tag mellett a klaszter ezt túléli, mert a maradék két tag (PMX és GCP) többséget alkot. A lemezen tárolt Tailscale- és k3s-állapot miatt a node a labor újraindításakor automatikusan visszacsatlakozik. Ez egyben természetes hibatűrési kísérlet is (@hibaturés. alfejezet). A legfontosabb biztonsági kompromisszum, hogy a Tailscale auth kulcs és a k3s token minden platformon a cloud-init user data része (Proxmox snippet, EC2 user data, GCE metaadat), és a Terraform state-ben is megjelenik. A kockázat lejáró auth kulccsal és a state védett tárolásával csökkenthető, összhangban az IaC-irodalom ajánlásaival @rahman2019iac. A cloud-init csak az első indításkor fut, ezért egy node újrakonfigurálásához a gépet le kell cserélni. Előtte a régi node-ot el kell távolítani a klaszterből és a tailnetből is, különben az új gép `k3s-pmx-1` jellegű nevet kapna, és a csatlakozó node-ok rossz eszközt találnának.

// ============================================================================
= Mérési módszertan <modszertan>
// ============================================================================

A mérések öt fázisban zajlanak (@fig-folyamat). A környezetet minden mérési sorozat előtt `terraform apply` hozza létre, így a kiinduló állapot minden futásnál azonos. Minden mérést legalább háromszor ismétlünk, különböző napszakokban. A felhőközi hálózatok változékonysága miatt elsődleges mérőszámként a percentiliseket (p50, p95, p99) használjuk, nem az átlagot. A mérések során rögzítjük az etcd aktuális leaderét is (`etcdctl endpoint status`), mert az a vezérlősík késleltetését alapvetően befolyásolja (@ertekeles. fejezet). A mért metrikákat a @tab-metrikak foglalja össze.

#figure(
  scale(90%, reflow: true, meresi-folyamat()),
  caption: [A mérési folyamat lépései.],
) <fig-folyamat>

#figure(
  table(
    columns: (auto, 1.2fr, 1.6fr, auto),
    align: (left, left, left, left),
    table.header[Jel][Metrika][Eszköz / módszer][Egység],
    [M0], [Telepítési idő], [`terraform apply` kezdete → minden node `Ready`], [perc],
    [M1], [RTT, jitter], [`ping -c 600 -i 0.2`, `mtr`; overlay és publikus IP], [ms],
    [M2], [Kapcsolat típusa], [`tailscale ping`, `tailscale status`], [direct/DERP],
    [M3], [TCP áteresztés], [`iperf3 -t 30 -P 4`, mindkét irányban], [Mbit/s],
    [M4], [API késleltetés], [`apiserver_request_duration_seconds` (Prometheus), node-onként], [ms],
    [M5], [etcd metrikák], [WAL fsync, commit, peer RTT, leader-váltások#footnote[Az etcd-metrikák eléréséhez a `config.yaml` fájlt ki kell egészíteni az `etcd-expose-metrics: true` kulccsal.]], [ms, db],
    [M6], [Pod indítási idő], [100 pod: `creationTimestamp` → `Ready`], [s],
    [M7], [HTTP késleltetés], [k6 @k6docs, 5 perc, 1–100 VU, NodePort], [ms, req/s],
    [M8], [Adatbázis], [`pgbench -c 10 -T 120`, P1/P2], [TPS, ms],
    [M9], [Hibatűrés], [node leállítása, Learner Lab munkamenet vége], [s],
  ),
  caption: [A mért metrikák és a mérési eszközök.],
) <tab-metrikak>

// ============================================================================
= Mérési eredmények <eredmenyek>
// ============================================================================

#megjegyzes[Megjegyzés.][A szürke mezők (#ertek(none)) és a szaggatott vonalas diagramelemek a még el nem végzett mérések eredményeinek helyét jelölik. Az értékeket az `adatok.typ` fájlban kell megadni, a táblázatok és az ábrák fordításkor automatikusan frissülnek.]

== Telepítés (M0)

A Terraform a teljes környezetet #ertek(telepites.erőforrás) erőforrásból hozza létre. A @tab-telepites a `terraform apply` indításától az egyes node-ok `Ready` állapotáig eltelt időt mutatja. Az init node-on a k3s közvetlenül indul, a csatlakozó node-ok az init node API-jára várnak.

#figure(
  table(
    columns: (1.6fr, 1fr),
    align: (left, center),
    table.header[Esemény][Idő (perc)],
    [`terraform apply` befejeződése], ertek(telepites.apply),
    [`k3s-pmx` Ready (init node)], ertek(telepites.pmx-ready),
    [`k3s-gcp` Ready], ertek(telepites.gcp-ready),
    [`k3s-aws` Ready], ertek(telepites.aws-ready),
  ),
  caption: [A telepítés időigénye az apply indításától mérve.],
) <tab-telepites>

== Hálózati alapmérések (M1–M3)

A @tab-rtt a node-párok közötti körülfordulási időt (RTT) és jittert mutatja a Tailscale overlay-en, összevetve a publikus IP-n mért értékkel. A különbség az overlay többletköltsége, amely a WireGuard-titkosításból és az esetleges DERP-reléből adódik.

#let par-nevek = (("pmx-gcp", "PMX – GCP"), ("pmx-aws", "PMX – AWS"), ("gcp-aws", "GCP – AWS"))
#figure(
  table(
    columns: (1.3fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: (left, center, center, center, center, center, center),
    table.header[Node-pár][min][átlag][max][jitter][publikus][kapcsolat],
    ..par-nevek.map(((k, n)) => {
      let r = rtt.at(k)
      ([#n], ertek(r.min), ertek(r.avg), ertek(r.max), ertek(r.jitter), ertek(rtt-publikus.at(k)), ertek(kapcsolat.at(k)))
    }).flatten(),
  ),
  caption: [Körülfordulási idő és jitter a Tailscale overlay-en (ms), páronként 600 minta.],
) <tab-rtt>

#figure(
  grid(columns: (1fr, 1.5fr), gutter: 1em, align: horizon,
    rtt-hoterkep(rtt, hossz: 0.6cm),
    vonaldiagram(rtt-idosor, x-cimke: [idő (perc)], y-cimke: [RTT (ms)], w: 9, h: 4, hossz: 0.6cm),
  ),
  caption: [Bal oldalon az átlagos RTT hőtérképe, jobb oldalon az RTT időbeli alakulása 60 perc alatt.],
) <fig-rtt>

#figure(
  table(
    columns: (1.3fr, 1fr, 1fr, 1fr, 1fr),
    align: (left, center, center, center, center),
    table.header[Node-pár][overlay (Mbit/s)][publikus (Mbit/s)][overhead (%)][újraküldés],
    ..par-nevek.map(((k, n)) => {
      let r = iperf.at(k)
      let oh = if r.overlay != none and r.publikus != none { str(calc.round((1 - r.overlay / r.publikus) * 100, digits: 1)) } else { none }
      ([#n], ertek(r.overlay), ertek(r.publikus), ertek(oh), ertek(r.retr))
    }).flatten(),
  ),
  caption: [TCP áteresztőképesség (iperf3, 4 párhuzamos folyam, 30 s).],
) <tab-iperf>

*Megfigyelések.* #ertek(none) _(Melyik pár a leglassabb? Szükség volt-e DERP-re? Mekkora a WireGuard többletköltsége?)_

== Kubernetes API és vezérlősík (M4–M6)

Az „A” topológiában az írások (CREATE) és az alapértelmezett, konzisztens olvasások (GET, LIST) is az etcd leaderén keresztül futnak, ezért mindkettő függ attól, melyik node-on van a leader, és melyik node API-szerverét kérdezzük. A „B” topológiában az adattár lokális SQLite (@fig-api, @tab-api).

#let api-ertekek = ("get", "list", "create").map(m => (api.A.at(m).p50, api.A.at(m).p99, api.B.at(m).p50, api.B.at(m).p99))
#figure(
  oszlopdiagram(("GET pod", "LIST pods", "CREATE pod"), ("A – p50", "A – p99", "B – p50", "B – p99"), api-ertekek,
    y-cimke: [késleltetés (ms)], w: 13, h: 3.8, hossz: 0.78cm),
  caption: [A Kubernetes API kérések késleltetése a két topológiában.],
) <fig-api>

#figure(
  table(
    columns: (1.5fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: (left, center, center, center, center, center, center),
    stroke: (_, y) => if y == 0 { (top: 0.8pt + fekete) } else if y == 1 { (bottom: 0.5pt + fekete) } else { none },
    table.header(table.cell(rowspan: 2, align: left + horizon)[Művelet],
      table.cell(colspan: 3)[„A” (3 × server)], table.cell(colspan: 3)[„B” (1 server)],
      ..([p50], [p95], [p99], [p50], [p95], [p99]).map(strong)),
    ..(("get", "GET pod"), ("list", "LIST pods"), ("create", "CREATE pod")).map(((m, n)) => (
      [#n], ertek(api.A.at(m).p50), ertek(api.A.at(m).p95), ertek(api.A.at(m).p99),
      ertek(api.B.at(m).p50), ertek(api.B.at(m).p95), ertek(api.B.at(m).p99),
    )).flatten(),
  ),
  caption: [API késleltetés percentilisei (ms).],
) <tab-api>

#figure(
  table(
    columns: (1.6fr, 1fr, 1fr, 1.5fr),
    align: (left, center, center, left),
    table.header[Metrika][„A”][„B”][Megjegyzés],
    [WAL fsync p99 (ms)], ertek(etcd.A.wal-fsync-p99), [n/a], [ajánlott < 10 ms @etcdtuning],
    [Backend commit p99 (ms)], ertek(etcd.A.commit-p99), [n/a], [ajánlott < 25 ms],
    [Peer RTT p99 (ms)], ertek(etcd.A.peer-rtt-p99), [n/a], [tagpáronként],
    [Leader-váltások (24 h)], ertek(etcd.A.leader-valtas), [n/a], [instabilitás jele],
    [Pod indítás – PMX (s)], ertek(pod-start.A.pmx), ertek(pod-start.B.pmx), [],
    [Pod indítás – GCP (s)], ertek(pod-start.A.gcp), ertek(pod-start.B.gcp), [],
    [Pod indítás – AWS (s)], ertek(pod-start.A.aws), ertek(pod-start.B.aws), [],
  ),
  caption: [Adattár- és ütemezési metrikák. A „B” topológiában (SQLite) az etcd-metrikák nem értelmezettek.],
) <tab-etcd>

*Megfigyelések.* #ertek(none) _(Melyik node volt a leader? Mennyivel lassabb a CREATE és a GET az „A” topológiában? Előfordult-e leader-váltás?)_

== Alkalmazásszintű mérések (M7–M8)

A k6 terheléses teszt @k6docs eredményeit a @tab-http és a @fig-http foglalja össze. P1-ben az SQL-lekérdezések helyben futnak, P2-ben minden lekérdezés legalább egy transzatlanti RTT-t ad a válaszidőhöz.

#let esetek = ("A-P1", "A-P2", "B-P1", "B-P2")
#figure(
  table(
    columns: (1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: (left, center, center, center, center, center),
    table.header[Eset][p50 (ms)][p95 (ms)][p99 (ms)][req/s][hiba (%)],
    ..esetek.map(e => {
      let r = http.at(e)
      ([#e], ertek(r.p50), ertek(r.p95), ertek(r.p99), ertek(r.rps), ertek(r.hiba))
    }).flatten(),
  ),
  caption: [HTTP válaszidő és áteresztés (k6, 50 VU, 5 perc).],
) <tab-http>

#figure(
  grid(columns: (1fr, 1fr), gutter: 1em,
    oszlopdiagram(esetek, ("p50", "p95", "p99"), esetek.map(e => (http.at(e).p50, http.at(e).p95, http.at(e).p99)),
      y-cimke: [válaszidő (ms)], w: 8.6, h: 4, hossz: 0.62cm),
    vonaldiagram(skala, x: vu-szintek, x-cimke: [VU (log skála)], y-cimke: [req/s], log-x: true, w: 8.6, h: 4, hossz: 0.62cm),
  ),
  caption: [Bal oldalon a HTTP válaszidő percentilisei, jobb oldalon az áteresztőképesség a párhuzamos felhasználók számának függvényében.],
) <fig-http>

#figure(
  table(
    columns: (1.4fr, 1fr, 1fr, 1.8fr),
    align: (left, center, center, left),
    table.header[Elrendezés][TPS][átl. késl. (ms)][Megjegyzés],
    [P1 – DB helyben], ertek(pgbench.P1.tps), ertek(pgbench.P1.lat), [kliens és szerver az AWS node-on],
    [P2 – DB felhőközi], ertek(pgbench.P2.tps), ertek(pgbench.P2.lat), [kliens AWS, szerver PMX],
  ),
  caption: [pgbench eredmények (10 kliens, 120 s, TPC-B jellegű terhelés).],
) <tab-pgbench>

*Megfigyelések.* #ertek(none) _(Mekkora P2 többletkésleltetése P1-hez képest, és ez hány RTT-nek felel meg?)_

== Hibatűrés (M9) <hibaturés>

Két hibát vizsgálunk. Az első a Proxmox node hirtelen leállítása, amely a „B” topológiában a master kiesését jelenti. A második az AWS node leállása a Learner Lab munkamenet végén. Mérjük a vezérlősík elérhetetlenségének idejét, a node `NotReady` állapotba kerülésének idejét és az érintett pod-ok újraindulásának idejét. A Kubernetes alapértelmezésben 300 másodperces `tolerationSeconds` értéket ad a `node.kubernetes.io/unreachable` taintre. Ezt a mérés idejére 30 másodpercre csökkentjük.

#figure(
  table(
    columns: (2fr, 1fr, 1fr),
    align: (left, center, center),
    table.header[Esemény (PMX leállítása)][„A”][„B”],
    [API kiesés (s)], ertek(failover.A.api-kiesés), ertek(failover.B.api-kiesés),
    [Node NotReady (s)], ertek(failover.A.node-notready), ertek(failover.B.node-notready),
    [Pod újraindulás (s)], ertek(failover.A.pod-ujraindulas), ertek(failover.B.pod-ujraindulas),
  ),
  caption: [A Proxmox node leállításának hatása. „B”-ben a master kiesésével az API a node visszatéréséig elérhetetlen.],
) <tab-failover>

// ============================================================================
= Értékelés <ertekeles>
// ============================================================================

== Elméleti várakozások

A mérések értelmezéséhez érdemes előre rögzíteni, mit vár az elmélet. Jelölje $R_(A L)$ a kérést fogadó API-szerver node-ja és az etcd leader közötti RTT-t (ez nulla, ha a kérést a leader node-ja kapja). Jelölje $R_"min"$ a leader és a legközelebbi szavazó follower közötti RTT-t, $t_"fsync"$ pedig a WAL lemezre írásának idejét. Ekkor egy etcd-írás, illetve egy konzisztens olvasás késleltetésének alsó becslése:

$ t_"írás" gt.eq R_(A L) + R_"min" + t_"fsync" $ <eq-iras>
$ t_"olvasás" gt.eq R_(A L) + R_"min" $ <eq-olvasas>

Az @eq-olvasas becslésben az $R_"min"$ tag a ReadIndex-hez szükséges heartbeat-kör, amellyel a leader megerősíti a vezető szerepét @ongaro2014raft. A klaszter földrajzi aszimmetriája ezért kedvező. A Raft-többséghez (3-ból 2) elegendő a két európai tag. Ha a leader a Proxmox vagy a GCP node, akkor $R_"min"$ a PMX–GCP pár RTT-je (#ertek(rtt.at("pmx-gcp").avg) ms), és a transzatlanti AWS-tag nem lassítja a commitot, csak lemaradva követi a naplót. Az AWS node-on futó API-szerverhez érkező kéréseknél azonban $R_(A L)$ már tartalmaz egy transzatlanti RTT-t (#ertek(rtt.at("pmx-aws").avg) ms). Ha pedig maga a leader kerül az AWS node-ra, minden írás és konzisztens olvasás legalább egy transzatlanti RTT-t vár. Gyakorlati javaslat ezért, hogy az etcd leadere az egyik európai tagon legyen (`etcdctl move-leader`), a klienseket pedig európai node API-szerveréhez irányítsuk.

A kiesések szempontjából fontos különbség, hogy *melyik* tag esik ki. Az AWS-tag kiesése (például a Learner Lab munkamenet végén) után a két európai tag továbbra is többséget alkot, és ha a leader nem az AWS-en volt, a vezérlősík késleltetése érdemben nem változik. Ha viszont az egyik európai tag esik ki, a többség csak az AWS-taggal együtt áll fenn, így $R_"min"$ transzatlanti RTT-vé válik, és az írási késleltetés ugrásszerűen megnő. Ha a kieső tag éppen a leader volt, a többi tag csak a választási időkorlát (k3s-ben 5 s) lejárta után kezd új választást @k3ssource, ezért ennyi ideig az írások biztosan szünetelnek.

A „B” topológiában a vezérlősík adattár-műveletei a lokális SQLite-tól függnek, konszenzus nélkül. A vezérlősík így gyorsabb lehet, ennek ára azonban a magas rendelkezésre állás teljes feladása. Az alkalmazás adatsíkja (pod–pod forgalom) a két topológiában azonos úton halad, ezért az M7–M8 mérésekben a topológia hatása várhatóan kicsi, az elhelyezésé (P1 vs. P2) viszont meghatározó. Ha $n_"SQL"$ a kérésenkénti szekvenciális lekérdezések száma, P2 többletkésleltetése nagyjából:

$ Delta t approx n_"SQL" dot R_"AWS–PMX" $ <eq-delta>

Az @eq-delta összefüggésből látszik, hogy a sok egymás utáni lekérdezést futtató (_chatty_) alkalmazások különösen rosszul viselik a felhőközi elhelyezést.

== A két topológia összevetése

#figure(
  table(
    columns: (1.3fr, 1.5fr, 1.5fr),
    align: (left, left, left),
    table.header[Szempont][„A” – 3 × server][„B” – 1 server + 2 agent],
    [Vezérlősík rendelkezésre állása], [1 node kiesését tolerálja], [a master kiesése = API leáll],
    [Írás és konzisztens olvasás], [Raft-kör a leaderen át; a leader helyétől függ], [lokális SQLite],
    [Leader kiesése], [új választás ≥ 5 s után], [nincs választás, a master visszatéréséig nincs API],
    [Erőforrásigény], [etcd minden node-on], [kisebb, az agentek könnyűek],
    [Hálózati érzékenység], [magas; partícióban a kisebbség nem ír], [közepes; az agentek ideiglenesen leválnak],
    [Terraform-támogatás], [alapértelmezett], [`role` bővítés szükséges],
  ),
  caption: [A két topológia kvalitatív összevetése.],
) <tab-osszevetes>

== Korlátok

A vizsgálatnak több korlátja van:
- kicsi a minta: egy klaszter, három node és rövid mérési időablak;
- a felhőközi útvonalak minősége napszakonként változik, így az eredmények nem általánosíthatók más régiókra;
- a felhős gépek erőforrásai megosztottak (az `e2-medium` és a `t3.medium` is megosztott magos, burst jellegű típus), ami zajt visz a mérésekbe;
- a `local-path` tároló node-hoz kötött, ezért az adatbázis valódi failovere nem vizsgálható; ehhez replikált tároló (például Longhorn) vagy adatbázis-szintű replikáció szükséges;
- a Learner Lab munkamenet-korlátja miatt hosszabb, például 24 órás mérések csak megszakításokkal végezhetők.

// ============================================================================
= Összegzés <osszegzes>
// ============================================================================

A beszámolóban három különböző infrastruktúra-szolgáltató (Proxmox VE, Google Compute Engine és AWS) egy-egy virtuális gépéből építettünk egyetlen k3s-alapú Kubernetes-klasztert. A teljes környezetet egyetlen Terraform-projekt hozza létre, a node-ok konfigurálását cloud-init végzi, a csomópontokat pedig Tailscale (WireGuard) overlay köti össze. A megoldás azt mutatja, hogy a technikai akadályok kódként leírva, reprodukálhatóan áthidalhatók. Ilyen akadály a NAT, az eltérő hálózati és tűzfalmodellek, az eltérő képkezelés és metaadat-átadás, valamint az ideiglenes laborhitelesítés. A klaszter egyetlen `terraform apply` paranccsal, a projekt dokumentációja szerint körülbelül 5–10 perc alatt áll fel (mért érték: #ertek(none) perc).

A legfontosabb tanulságok:
- *A hálózat a meghatározó tényező.* A felhőközi RTT (#ertek(none) ms) és jitter (#ertek(none) ms) közvetlenül megjelenik a vezérlősík írásaiban és konzisztens olvasásaiban, valamint az elosztott alkalmazás válaszidejében.
- *A leader helye számít.* Az etcd-többséget a két európai tag adja, ezért a leader helye és a kliens által használt API-szerver fontosabb, mint a leglassabb tag RTT-je.
- *A k3s alapértékei türelmesek.* Az 500/5000 ms-os etcd-időzítés transzatlanti RTT mellett is stabil működést tesz lehetővé, cserébe a leader kiesése után legalább 5 s-ig nincs írás.
- *A topológia kompromisszum.* Az „A” topológia túléli egy node kiesését (API kiesés: #ertek(failover.A.api-kiesés) s), a „B” gyorsabb vezérlősíkot ad, de a master egyetlen hibapont.
- *Az elhelyezés fontosabb, mint a topológia.* Ha az alkalmazás és az adatbázis egy felhőben fut, a p95 válaszidő #ertek(none) ms-ról #ertek(none) ms-ra csökken.

Továbbfejlesztési lehetőségként kínálkozik a projektben már meglévő Oracle Cloud node bevonása negyedik tagként (`enable_oci = true`). Négy etcd-tag mellett azonban a többség 3, így továbbra is csak egy kiesés tolerálható. További lehetőség a „B” topológia `role` változóval történő beépítése, a replikált tárolás bevezetése, valamint a k3s beépített Tailscale-integrációjának összehasonlítása a jelen megoldással. Nagyobb léptékben és szigorú késleltetési követelmények mellett a klaszterföderáció (Karmada, Liqo) a javasolt irány @karmada @iorio2022liqo.

// ============================================================================
#{
  set text(size: 9.5pt)
  set par(first-line-indent: 0pt, justify: false)
  bibliography("hivatkozasok.bib", title: [Irodalomjegyzék], style: "ieee")
}
