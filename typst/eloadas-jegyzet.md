# Előadói jegyzet – Multi-cloud Kubernetes klaszter (≈ 9:30 perc)

Időkeret: 10 perc. Minden diánál a **félkövér mondat** a kötelező üzenet, a többi elhagyható, ha csúszik az idő.
Javasolt felosztás két előadóra: **A** = 1–6. dia (felépítés), **B** = 7–11. dia (eredmények).

| # | Dia | Idő | Össz. |
|---|-----|-----|-------|
| 0 | Címdia | 0:15 | 0:15 |
| 1 | Kérdés | 0:45 | 1:00 |
| 2 | Háttér: etcd / Raft | 1:00 | 2:00 |
| 3 | Architektúra | 0:45 | 2:45 |
| 4 | Terraform | 0:45 | 3:30 |
| 5 | Módszertan | 0:40 | 4:10 |
| 6 | Hálózat | 0:50 | 5:00 |
| 7 | Vezérlősík | 1:10 | 6:10 |
| 8 | Alkalmazás | 1:10 | 7:20 |
| 9 | Hibatűrés | 1:00 | 8:20 |
| 10 | Összegzés | 0:50 | 9:10 |
| – | Köszönjük / kérdések | 0:10 | 9:20 |

---

**0 – Címdia (0:15)**
„Bemutatjuk, hogyan építettünk egyetlen Kubernetes-klasztert három felhőből, és mit mértünk rajta.”

**1 – Működhet egy klaszter három felhőn és két kontinensen át? (0:45)**
- A multi-cloud a szolgáltatófüggés ellen véd, de a Kubernetes-klasztert mindenki egy régión belül építi.
- **Az ok az etcd: minden írás a többség visszaigazolására vár, ezért a távolság közvetlenül lassít.**
- Mi szándékosan megszegtük ezt: otthoni Proxmox, Google Frankfurt, AWS Virginia.
- Három kérdés: felépíthető-e reprodukálhatóan, mennyibe kerül a távolság, és mi van, ha kiesik egy node.

**2 – Az etcd minden írása a többség visszaigazolására vár (1:00)**
- Három etcd-tag, ezek közül az egyik a leader. Írásnál a leader megvárja, hogy 3 tagból 2 visszaigazoljon.
- **A Kubernetes olvasásai is a leaderen mennek át, ezért a késleltetés = távolság az API-szervertől a leaderig + a leader és a legközelebbi társ közti kör.**
- Ezt a képletet a mérésekkel ellenőriztük.
- A k3s ötször türelmesebb időzítéssel indítja az etcd-t (500 / 5000 ms): ez lesz a kulcs a stabilitáshoz.
- A gépeket a Tailscale köti össze: WireGuard mesh, a NAT mögötti otthoni gépet is eléri.

**3 – Három szolgáltató, három VM – egy Tailscale-hálózaton (0:45)**
- Három eltérő gép: hipervizor, hálózat és hitelesítés is különbözik.
- **Mindhárom node egyszerre control plane, etcd-tag és worker.**
- Kubernetes-port kívülről nem érhető el, minden forgalom a titkosított overlay-en megy.
- Az AWS Learner Lab csak amerikai régiót enged, ezért lett transzatlanti a klaszter.

**4 – Egyetlen `terraform apply` kb. 3 perc alatt kész klasztert ad (0:45)**
- Egy Terraform-projekt, három provider, közös cloud-init sablon.
- A gépek párhuzamosan indulnak: Tailscale, majd k3s. A csatlakozó node-ok megvárják az elsőt.
- **23 erőforrás, és 3,1 perc múlva mindhárom node Ready, kézi lépés nélkül.**

**5 – Négy szinten mértünk (0:40)**
- Hálózat, vezérlősík, alkalmazás, hibatűrés.
- Tesztalkalmazás: webapp + PostgreSQL két elrendezésben.
- **P1: minden az AWS-en. P2: az adatbázis Európában, tehát minden SQL-kérés átkel az óceánon.**

**6 – A késleltetés nagy, de kiszámítható (0:50)**
- Európán belül 22 ms, az óceánon át 87–120 ms.
- **De a jitter 1 ms alatti, nincs csomagvesztés, és mindhárom pár közvetlen kapcsolatot épített. A késleltetés nagy, de stabil.**
- Az overlay ára az áteresztésben 2–17%. A görbén látszik, hogy nagy RTT-nél a TCP lassan indul.

**7 – A leader helye dönt, nem a leglassabb tag (1:10)**
- A leader a Proxmox volt. Ott a GET 24 ms, a GCP-n 50, az AWS-en 146 ms.
- **A jobb oldali táblázat a képletünk becslését mutatja: 10%-on belül egyezik. Pingből előre megmondható a vezérlősík sebessége.**
- A többséget a két európai tag adja, így az amerikai tag nem lassítja a commitot.
- Leader-váltás egyszer sem volt, vagyis a k3s időzítése elég.
- Javaslat: a leader legyen Európában, a kliensek közeli API-szervert használjanak.

**8 – Felhőközi adatbázis: 130-szor kevesebb tranzakció (1:10)**
- pgbench: helyben 1460 TPS, az óceánon át 11 TPS.
- **Egy tranzakció 7 egymás utáni SQL-kör. 7 × 120 ms ≈ 840 ms, mértünk 889-et. Ugyanaz a képlet.**
- k6: P1 a 2 vCPU-n telítődik, P2 csak a hálózatra vár, ezért lineárisan skálázódik.
- Meglepetés: P1-ben is 137 ms volt a válaszidő. Az ok: az egyetlen CoreDNS a Proxmoxon fut, így minden névfeloldás átmegy az óceánon.

**9 – A vezérlősík 6 s, az alkalmazás 2 perc alatt áll helyre (1:00)**
- A leadert (Proxmox) egyszerűen kikapcsoltuk.
- 6,2 s múlva újra lehetett írni: ez a k3s 5 s-os választási időkorlátja. Az új leader a GCP lett.
- **A Kubernetes viszont csak 83 s után vette észre a node-hibát, a pod pedig 118 s-ra indult el máshol. A kiesést nem az etcd, hanem a hibaészlelés határozza meg.**
- Az adatbázis nem tudott átköltözni, mert node-hoz kötött a kötete. Ehhez replikáció kell.

**10 – Működik – ha tudjuk, mi hol fut (0:50)**
- Reprodukálható: egy parancs, 3 perc.
- A hálózat kiszámítható, és az egyszerű RTT-modell jól jósolja a késleltetést.
- **Két dolog dönt: hol van az etcd leader, és egy felhőben vannak-e az összetartozó komponensek.**
- Kis léptékben a kifeszített klaszter működik. Sok régiónál a föderáció (Karmada, Liqo) a jobb út.

**Köszönjük – kérdések (0:10)**

---

### Várható kérdések – rövid válaszok
- **Miért nem 4 etcd-tag (OCI)?** 4 tagnál a többség 3, így továbbra is csak 1 kiesés tolerálható. Csak a késleltetés nőne.
- **Mi van, ha az AWS esik ki?** Gyakorlatilag észrevétlen: a többség és a leader Európában marad.
- **Mi van, ha egy európai tag esik ki?** A többséghez kell az AWS, így minden írás kb. 120 ms-mal lassabb lesz.
- **Miért nem DERP?** Az UDP 41641 nyitva van a felhőkben, így mindenhol közvetlen WireGuard-kapcsolat épült.
- **Mennyire megbízhatók a számok?** Egyetlen mérési sorozatból származnak (2026. 12. 03.), nagyságrendileg megbízhatók. A modellel való egyezés ezt alátámasztja.
- **Biztonság?** A Tailscale-kulcs és a k3s token benne van a user data-ban és a state-ben. Ez lejáró kulccsal és védett state-tel kezelhető.
- **A hivatkozások** az utolsó (tartalék) dián vannak.
