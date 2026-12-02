# Mjerenja

Sva mjerenja prema MDD Prilogu A. Svaki unos ima naziv, commit prije/poslije,
uvjete, tablicu vrijednosti, putanju sirovih podataka i rečenicu zaključka.

Sirovi podaci su u `Dokumentacija/Mjerenja/`; skripta koja ih proizvodi je
`Dokumentacija/Mjerenja/run-benchmarks.ps1`.

---

## M0 — Baseline (prvo mjerenje)

Commit prije / poslije: — / `b7fc65f` (`baseline`)

**Uvjeti**
Intel Core i5-13600K · AMD Radeon RX 6900 XT · 32 GB · Windows 11 Pro 26200 ·
Release build `Output/Build/Kolosej.exe` (601 MB, Mono2x) ·
`-screen-width 1920 -screen-height 1080 -screen-fullscreen 1` ·
VSync isključen (`BenchmarkRunner` postavlja `vSyncCount = 0`, `targetFrameRate = -1`) ·
tri pokušaja po mjerenju, uzima se medijan.

> **Odstupanje od Priloga A:** Unity Editor s otvorenim projektom radio je u
> pozadini. Prilog A traži zatvorene ostale aplikacije. Brojke su zato
> orijentacijske i služe kao slika početnog stanja, **ne** kao „prije” za R1.11;
> to se mjerenje ponavlja u zatvorenim uvjetima neposredno prije koraka R9
> (vidi `MINI_TDD.md`, pogl. 6).

### `-benchmark` — scenarij finala, 60 s, 30 neprijatelja

| Vrijednost | Pokušaj 1 | Pokušaj 2 | Pokušaj 3 | Medijan |
|---|---|---|---|---|
| medijan framea (ms) | 3,33 | 3,31 | 3,28 | **3,31** |
| p95 (ms) | 4,66 | 4,66 | 4,56 | **4,66** |
| p99 (ms) | 5,29 | 5,36 | 5,16 | **5,29** |
| max (ms) | 30,72 | 21,06 | 18,52 | **21,06** |
| prosjek (FPS) | 287,3 | 286,9 | 292,1 | **287,3** |
| najviše neprijatelja istovremeno | 30 | 30 | 30 | **30** |
| najviše projektila istovremeno | 1 | 1 | 1 | **1** |

Sirovo: `Dokumentacija/Mjerenja/frames_{1,2,3}_benchmark_frames_*.csv`,
`Player_frames_{1,2,3}.log`.

**Zaključak:** brzina na referentnom računalu danas nije problem (medijan 3,31 ms),
ali scenarij drži najviše jedan projektil u zraku pa uopće ne mjeri `Projectile`
i `ProjectileSystem`.

### `-benchmark-runde` — deset rundi Meni → Arena → Meni

| Vrijednost | Pokušaj 1 | Pokušaj 2 | Pokušaj 3 | Medijan |
|---|---|---|---|---|
| managed memorija, runda 1 (MB) | 3,31 | 3,30 | 3,29 | **3,30** |
| managed memorija, runda 10 (MB) | 6,55 | 6,71 | 6,84 | **6,71** |
| rast 1 → 10 (MB) | 3,23 | 3,41 | 3,55 | **3,41** |
| živih objekata, runda 1 | 4486 | 4490 | 4486 | **4486** |
| živih objekata, runda 10 | 4490 | 4490 | 4490 | **4490** |
| rast broja objekata 1 → 10 | 4 | 0 | 4 | **4** |
| najdulji frame prijelaza u Arenu (ms) | 287,4 | 282,3 | 285,3 | **285,3** |
| najdulji frame prijelaza u meni (ms) | 20,1 | 20,2 | 18,5 | **20,1** |
| iznimaka u `Player.log` | 188 | 196 | 196 | **196** |

Sirovo: `Dokumentacija/Mjerenja/rounds_{1,2,3}_benchmark_rounds_*.csv`,
`Player_rounds_{1,2,3}.log`.

**Zaključak:** managed memorija raste monotono za ~0,36 MB po rundi uz
nepromijenjen broj Unity objekata, što znači da cure pretplate, a ne instancirani
objekti — isti uzrok koji proizvodi ~190 `NullReferenceException` po deset rundi
i zbog kojeg R1.4 i R2.6 danas padaju.

### Snimka Profilera

Nije napravljena na M0. Profiler se po Prilogu A koristi u Development Buildu za
alokacije, draw callove i memoriju tekstura; prvi takav snimak planiran je uz
korak R9 (`MINI_TDD.md`, pogl. 6), gdje služi kao „prije” za R1.11.

---

## Sljedeća mjerenja

| Kada | Što | Kriterij |
|---|---|---|
| nakon koraka R4 | `-benchmark-runde` + pet rundi s pauzom, `Player.log` bez iznimaka | R1.4, R2.6 |
| nakon koraka R6 | `-benchmark-runde`, najdulji frame prijelaza | R2.7 |
| prije i poslije koraka R9 | `-benchmark` + Profiler (alokacije, draw callovi, SetPass) | **R1.11**, R2.4, R2.5 |
