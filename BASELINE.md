# Baseline

Početno stanje prototipa Kolosej prije ijedne izmjene. Dokument pokriva zadatke
**Z0.1–Z0.4** iz *KOLOSEJ — Zadaci i bodovanje v0.2* i mjeri se kriterijima
**R1.12** (repozitorij i LFS) i **R1.14** (build), a sam po sebi je predaja za **M0**.

| | |
|---|---|
| Milestone | M0 Baseline |
| Tag | `baseline` → commit `b7fc65f`, `m0` → commit s ovim dokumentom |
| Datum | 1. 12. 2026. |
| Autor | Sven Maračić |

---

## 1. Projekt

### Verzija i alati

| Stavka | Vrijednost | Napomena |
|---|---|---|
| Unity | **6000.3.25f1** | MDD propisuje 6000.3.**24**f1 — vidi problem **C2** |
| Render pipeline | Universal RP 17.3.0 | profili `PC_RPAsset` i `Mobile_RPAsset` u `Assets/Settings` |
| Scripting backend | Mono2x, .NET Standard 2.0 | |
| Ulaz | Input System 1.20.0, `Assets/InputSystem_Actions.inputactions`, mapa `Gameplay` |
| Navigacija | AI Navigation 2.0.14, `NavMeshSurface` na objektu `Arena` |
| Platforma | StandaloneWindows64 |
| Verzija igre | 0.1.0, `DefaultCompany / ProjektniZadatakKolosej` |
| Zadana rezolucija | 1024×768, FullScreenWindow | Prilog A traži 1920×1080 — vidi **C5** |
| Slojevi | 0 Default, 5 UI, 8 Player, 9 Enemy |

### Kako se pokreće

**Iz Editora**

```
1. Otvori projekt u Unityju 6000.3.25f1.
2. Otvori Assets/Scenes/MainMenu.unity i pritisni Play.
   (Pokretanje izravno iz Arena.unity radi, ali preskače meni i ekran učitavanja.)
3. Provjerni način bez argumenta: ArenaContext → Provjerni način → forceProvjeraInEditor.
```

**Build**

```
File → Build Profiles → Windows, scene MainMenu + Arena (+ SampleScene, vidi C4).
```

Build za ovaj baseline složen je skriptom `BuildPipeline.BuildPlayer` s
istim postavkama i spremljen izvan repozitorija u `Output/Build/Kolosej.exe`
(izvještaj: `Output/build-report.txt`). Build **nije** u repozitoriju: `.gitignore`
isključuje `/Build/`, a isporučuje se zasebno (MDD pogl. 13: „Build/ ili poveznica”).

**Argumenti builda**

| Argument | Što radi |
|---|---|
| `-provjera` | provjerni način iz Priloga C (F1–F6) |
| `-benchmark` | 60 s scenarija finala, vremena frameova |
| `-benchmark-runde` | deset rundi Meni → Arena → Meni |
| `-screen-width 1920 -screen-height 1080 -screen-fullscreen 1` | uvjeti iz Priloga A (nije zadano, vidi **C5**) |

**Klon na drugom računalu (R1.12)**

```
git lfs install
git clone <url> Kolosej
cd Kolosej
git lfs pull          # ako je klon rađen s GIT_LFS_SKIP_SMUDGE=1
git checkout baseline # čisti prototip
```

Bez `git lfs install` klon dobiva tekstualne LFS pokazivače umjesto modela i
tekstura i Unity otvara projekt s nedostajućim assetima.

### Repozitorij i Git LFS (Z0.1 / R1.12)

Prototip je isporučen kao arhiva bez Git povijesti. Repozitorij je postavljen
ovako, redoslijedom:

| # | Commit | Sadržaj |
|---|---|---|
| 1 | `6ec128f` | `.gitattributes` (LFS) i `.gitignore` — **prije ijednog asseta** |
| 2 | `19ec482` | `ProjectSettings`, `Packages`, `.vsconfig` |
| 3 | `70e33e9` | `Assets/_Tools` (alat za mjerenje; ne mijenja se) |
| 4 | `4a2c3a9` | `Assets/Synty` — asset paket (LFS) |
| 5 | `12f9c8d` | URP postavke, TextMesh Pro, Input Actions |
| 6 | `5a513a9` | `Assets/_Kolosej` — kod, podaci, prefabovi, UI, zvuk |
| 7 | `4b8eae9` | `Assets/Scenes` — Meni i Arena |
| 8 | `b7fc65f` | README isporučene arhive → **tag `baseline`** |

Prvi commit namjerno ne sadrži nijedan asset: tek on uvodi LFS filtar, pa su svi
binarni asseti iz commitova 4–7 od prve sekunde u LFS-u. Prototip je razdvojen na
sedam commitova umjesto jednog jer „jedan commit s cijelim projektom nije
prihvatljiv” (pravilo 7 iz dokumenta zadataka); tag `baseline` stoji na
posljednjem i označava stanje bez ijedne moje izmjene.

**Što LFS prati i zašto**

| Obrazac | Zašto |
|---|---|
| `*.fbx`, `*.obj`, `*.blend` | 2109 datoteka, 619 MB — binarno, nespojivo |
| `*.png`, `*.tga`, `*.psd`, `*.exr`, … | 223 datoteke, 175 MB |
| `*.wav`, `*.mp3`, `*.ogg` | 90 datoteka, 30 MB |
| `*.ttf`, `*.otf`, `*SDF.asset` | fontovi i TMP atlasi s ugrađenom teksturom |
| `*_Mesh.asset`, `**/Meshes/*.asset` | **generirani meshovi**: Sidekick sprema mesh po liku kao binarni `.asset` od 5–23 MB (22 datoteke, ~233 MB) |
| `*.dll`, `*.so`, `*.dylib`, `*.db`, `*.bytes` | binarne biblioteke SQLite-a iz Sidekicka |

**Što LFS namjerno NE prati:** `.unity`, `.prefab`, `.mat`, `.anim`, `.controller`,
`.meta` i `.asset` ScriptableObjecte s podacima. To je Unity YAML — mora ostati
čitljiv u `git diff` i spojiv `UnityYAMLMerge` alatom; u LFS-u bi svaka izmjena
scene bila neprovjerljiva binarna zamjena. Zato `.gitattributes` tim tipovima
postavlja `merge=unityyamlmerge`.

Rezultat: 2475 datoteka u LFS-u (~1,1 GB), a sam Git pack ostaje **ispod 15 MiB**
(`git count-objects -vH`). Točna brojka ovisi o tome kada je zadnji put
pokrenut `git gc`, pa je ovdje navedena kao gornja granica.

> **Upozorenje za udaljeni repozitorij.** 1,1 GB LFS sadržaja premašuje besplatnu
> GitHub kvotu (1 GB). Za predaju treba LFS data pack ili fakultetski/self-hosted
> remote. Veličina je posljedica paketa („paket je namjerno velik i namjerno nije
> pripremljen za isporuku”, MDD 12), ne postavke repozitorija.

---

## 2. Struktura

### Scene

| Scena | Sadržaj |
|---|---|
| `Assets/Scenes/MainMenu.unity` | Nova igra, Postavke (glasnoća), Izlaz, najbolji rezultat, ekran učitavanja |
| `Assets/Scenes/Arena.unity` | arena, tribine, publika, igrač, sustavi, HUD |
| `Assets/Scenes/SampleScene.unity` | ostatak Unity predloška; **još uvijek u Build Settings** (C4) |

**Korijenski objekti Arene**

```
Main Camera          CameraRig
Arena                NavMeshSurface
  Gates, ArenaWall, ArenaFloor, Ground, Stands, RoyalBox,
  Decor_*, Env_*, Lighting
EventSystem          InputSystemUIInputModule
HUDCanvas            HudPresenter, UpgradePanelPresenter
  HUD, UpgradePanel, UI_LoadingScreen (LoadingScreen)
Game
  Systems            ArenaContext, TimeController, GameFlow, PlayerInputReader,
                     EnemyRegistry, EnemyFactory, ProjectileSystem, CrowdDirector,
                     CrowdThrower, WaveDirector, UpgradeController, ProvjeraMode,
                     BenchmarkArenaAdapter
  Pool               PrefabPool
  Gladijator         Gladiator, GladiatorMotor, GladiatorCombat, GladiatorAnimation
  Publika            CrowdView  (442 sjedala)
```

Brojke scene: 1366 `MeshRenderer`, 1 `SkinnedMeshRenderer`, 6 svjetala,
**0 `AudioSource`** (vidi **A9**), 4 vrata (`ArenaGate`), 442 sjedala publike.

### Skripte po sustavima

`Assets/_Kolosej/Scripts`, 60 datoteka, ~4440 redaka, namespace `Kolosej.*`.

| Mapa | Skripte | Odgovornost |
|---|---|---|
| `Core` | `ArenaContext`, `GameFlow`, `GameEvents`, `RunState`, `TimeController`, `PrefabPool`, `CommandLine`, `Layers`, `Format`, `Lazy` | korijen kompozicije, tok runde, globalni eventi, bazen instanci |
| `Data` | `PlayerConfig`, `WeaponDefinition`, `EnemyDefinition`, `UpgradeDefinition`, `CrowdConfig`, `CrowdViewProfile`, `PickupDefinition`, `ThrowableDefinition`, `ProvjeraConfig`, `GameEnums` | ScriptableObject sloj podataka |
| `Player` | `Gladiator`, `GladiatorMotor`, `GladiatorCombat`, `GladiatorAnimation`, `PlayerStats`, `PlayerVitals`, `PlayerInputReader`, `PlayerCommands`, `GladiatorAutoPilot` | igrač, kretanje, borba, izvedeni statovi |
| `Combat` | `DamageInfo`/`IDamageable`, `Projectile`, `ProjectileSystem`, `WeaponLoadout` | šteta, projektili, aktivna oružja |
| `Enemies` | `Enemy`, `EnemyFactory`, `EnemyRegistry` | Mačevalac, stvaranje, popis živih |
| `Waves` | `WaveDirector`, `ArenaGate` | valovi i vrata |
| `Crowd` | `CrowdDirector`, `CrowdThrower`, `CrowdView`, `ThrownItem`, `DropMarker`, `GroundPickup`, `PickupEffects` | oduševljenje, bacanje, gledatelji |
| `Upgrades` | `UpgradeController`, `UpgradeDatabase`, `UpgradeSet` | ponuda i primjena nadogradnji |
| `UI` | `HudPresenter`, `UpgradePanelPresenter`, `MainMenuController`, `SettingsPanel`, `LoadingScreen`, `GameSettings`, `ButtonFeedback`, `SceneNames` | HUD i paneli |
| `Feedback` | `CameraRig` | kamera i tresnja |
| `DevTools` | `ProvjeraMode`, `BenchmarkArenaAdapter`, `BenchmarkMenuAdapter` | Prilog C i adapteri za Prilog A |
| `Assets/_Tools/Benchmark` | `BenchmarkRunner`, `BenchmarkHooks` | **alat nastavnika, ne dira se** |

### Podaci (`Assets/_Kolosej/Data`)

| Asset | Stanje prema Prilogu D |
|---|---|
| `Igrac.asset` | potpuno (100 HP, 5 m/s, dodge 0,3/1,2 s, 15/20 strijela, pickupRadius 1,6) |
| `Oruzja/Mac`, `Luk`, `Koplje` | postoje; **Sjekira i Trozubac ne postoje** |
| `Neprijatelji/Macevalac` | postoji; **Strijelac ne postoji** |
| `Predmeti/Korisno_Napitak`, `Korisno_Koplje` | postoje; **snop strijela i opasni predmeti ne postoje** |
| `Publika/Publika.asset` | svih pet razina, pragovi 0/20/40/60/80, množitelji 0,5–3 — **podaci su točni, kod ih ne čita** (I8, A8) |
| `Publika/IzgledPublike.asset` | poze gledatelja po razini |
| `Provjera.asset` | F1 i F4 pokazuju na zamjenske predmete (koplje i napitak) |
| nadogradnje | **nema nijednog asseta** — sve su u kodu (A3) |
| valovi | **nema nijednog asseta** — tri vala su u kodu (A4) |

### Tok podataka

```
Input System ─ PlayerInputReader ─┐
                                  ├─> PlayerCommands ─> Gladiator ─> Motor / Combat
GladiatorAutoPilot (benchmark) ───┘                        │
                                                           ├─> WeaponLoadout (aktivno oružje)
PlayerConfig (SO) ─┐                                       └─> ProjectileSystem ─> Projectile
                   ├─> PlayerStats ─> PlayerVitals (HP, strijele)
UpgradeSet ────────┘        ▲
                            └── UpgradeController <─ UpgradeDatabase (kod!)

Enemy.ApplyDamage ─> GameEvents.EnemyDamaged / EnemyKilled
                        │
                        ├─> CrowdDirector  (oduševljenje, slava)  ─> CrowdView, HUD
                        └─> WaveDirector   (brojač vala)          ─> GameFlow ─> HUD

CrowdDirector ─> CrowdThrower ─> ThrownItem ─> GroundPickup ─> PickupEffects ─> PlayerVitals
GameFlow ─ faze ─> HudPresenter, UpgradePanelPresenter, LoadingScreen ─> SceneManager
```

Dva mjesta probijaju ovaj tok i oba su problem, ne značajka:
`HudPresenter.Update` sam odbrojava i poziva `GameFlow.StartWave()` (**A2**), a
`UpgradePanelPresenter.ApplyUpgrade` mijenja ScriptableObject assete igre
(**A1**). U oba smjera UI upravlja stanjem umjesto da ga prikazuje.

---

## 3. Prvo mjerenje

### Uvjeti

| Stavka | Vrijednost |
|---|---|
| Računalo | Intel Core i5-13600K · AMD Radeon RX 6900 XT · 32 GB RAM |
| OS | Windows 11 Pro 26200 |
| Build | `Output/Build/Kolosej.exe`, Release (ne Development), commit `b7fc65f` (`baseline`) |
| Rezolucija | 1920×1080, `-screen-fullscreen 1`, VSync isključen (`BenchmarkRunner` postavlja `vSyncCount = 0`) |
| Ponavljanja | 3 po mjerenju, uzima se medijan (Prilog A) |
| Odstupanje | Unity Editor s otvorenim projektom radio je u pozadini. Prilog A traži zatvorene ostale aplikacije; brojke su zato **orijentacijske**. Mjerenje „prije/poslije” za R1.11 ponovit će se u istim, kontroliranim uvjetima. |

Sirovi podaci: `Dokumentacija/Mjerenja/` (`frames_*.csv`, `rounds_*.csv`,
`Player_*.log`), skripta `Dokumentacija/Mjerenja/run-benchmarks.ps1`.

### `-benchmark` (scenarij finala, 60 s, 30 neprijatelja)

Tri pokušaja, 60 s svaki (`frames_1…3_benchmark_frames_*.csv`):

| Vrijednost | Pokušaj 1 | Pokušaj 2 | Pokušaj 3 | **Medijan** |
|---|---|---|---|---|
| medijan framea (ms) | 3,33 | 3,31 | 3,28 | **3,31** |
| p95 (ms) | 4,66 | 4,66 | 4,56 | **4,66** |
| p99 (ms) | 5,29 | 5,36 | 5,16 | **5,29** |
| max (ms) | 30,72 | 21,06 | 18,52 | **21,06** |
| prosjek (FPS) | 287,3 | 286,9 | 292,1 | **287,3** |
| najviše neprijatelja | 30 | 30 | 30 | **30** |
| najviše projektila | 1 | 1 | 1 | **1** |

Raspodjela (pokušaj 1, 17 238 frameova): 0,11 % frameova iznad 8 ms,
0,09 % iznad 16,7 ms. Prosjek 3,48 ms uz medijan 3,33 ms — rep je kratak, ali
postoji i ide do 30 ms.

Alat je u sva tri pokušaja ispisao `Strijelac ne postoji; umjesto njega stvara se
Mačevalac` — očekivano, Strijelac je Razina 2.

### `-benchmark-runde` (deset rundi Meni → Arena → Meni)

Tri pokušaja po deset rundi (`rounds_1…3_benchmark_rounds_*.csv`):

| Vrijednost | Pokušaj 1 | Pokušaj 2 | Pokušaj 3 | **Medijan** |
|---|---|---|---|---|
| managed memorija, runda 1 (MB) | 3,31 | 3,30 | 3,29 | **3,30** |
| managed memorija, runda 10 (MB) | 6,55 | 6,71 | 6,84 | **6,71** |
| **rast 1 → 10 (MB)** | 3,23 | 3,41 | 3,55 | **3,41** |
| živih objekata, runda 1 | 4486 | 4490 | 4486 | **4486** |
| živih objekata, runda 10 | 4490 | 4490 | 4490 | **4490** |
| rast broja objekata 1 → 10 | 4 | 0 | 4 | **4** |
| najdulji frame prijelaza u Arenu (ms) | 287,4 | 282,3 | 285,3 | **285,3** |
| isto, bez prve runde (ms) | 127,2 | 130,9 | 125,0 | **~123** |
| najdulji frame prijelaza u meni (ms) | 20,1 | 20,2 | 18,5 | **20,1** |

Rast managed memorije je **monoton i linearan**, oko **0,36 MB po rundi** u sva
tri pokušaja (3,30 → 3,68 → 4,11 → 4,45 → … → 6,71 MB). Broj živih Unity
objekata pritom stoji — ne cure GameObjecti, nego **managed reference**.

### Iznimke u `Player.log`

Dvije vrste iznimaka, obje reproducibilne u sva tri pokušaja:

| Iznimka | Broj | Uzrok |
|---|---|---|
| `NullReferenceException` u `HudPresenter.OnGlory` ← `GameEvents.RaiseGloryChanged` ← `GameFlow.Update` | **188 / 196 / 196** po pokušaju rundi (≈40 po rundi, od druge runde nadalje) | **I12 + A7** |
| `NullReferenceException` u `MainMenuController.Start` (`AsyncMethodBuilderCore.ThrowAsync`) | 1 po pokretanju | **I15** |

Prva se iznimka pojavljuje **tek od druge runde** i broj joj po rundi ne raste.
To točno odgovara mehanizmu: `HudPresenter.OnDestroy` odjavljuje krivi rukovatelj
(I12), pa `OnGlory` prethodne runde ostaje pretplaćen na statički `GameEvents`
koji se u buildu ne čisti (A7). Kako je stara pretplata prva u listi, njezina
iznimka **prekida poziv ostatka liste** — živi HUD više ne dobiva `GloryChanged`,
pa od druge runde slava na HUD-u prestaje raditi.



### Što mjerenje već pokazuje

1. **R1.4 danas pada, i to mjerljivo.** `Player.log` sadrži ~190 iznimaka po
   deset rundi. Kriterij traži pet uzastopnih rundi **bez ijedne** iznimke.
   Uzrok nije slučajan: dvije su iznimke identificirane do linije koda (I12, A7,
   I15) i obje se popravljaju u koraku R4 plana iz `MINI_TDD.md`.
2. **Memorija curi predvidljivo.** +0,36 MB po rundi uz stalan broj Unity
   objekata znači da cure **pretplate i delegati**, ne instancirani objekti — to
   je ista pojava koja proizvodi iznimku iz točke 1. R2.6 bez toga ne prolazi.
3. **Prijelaz u Arenu zamrzava igru.** Najdulji frame prijelaza je 285 ms prvi
   put i ~123 ms svaki sljedeći put. `LoadingScreen` koristi sinkroni
   `SceneManager.LoadScene` (C9), pa se ekran učitavanja ne može ni animirati
   dok prijelaz traje. R2.7 traži animirani prijelaz i kratak najdulji frame.
4. **Brzina danas nije problem, ali trošak je na krivom mjestu.** 3,31 ms
   medijana na i5-13600K / RX 6900 XT je udobno, no scena troši to vrijeme na
   442 pojedinačna `Graphics.DrawMesh` poziva i 442 alokacije
   `MaterialPropertyBlock`a po frameu (P3). Čim publika naraste na puni broj
   (R2.5) i val na 40 + 12 neprijatelja (Prilog D), taj trošak raste linearno.
5. **Scenarij ne dira projektile.** Autopilot je u sva tri pokušaja držao
   najviše **jedan** projektil u zraku, pa `-benchmark` ne mjeri P1/P2. Mjerenje
   za ta dva problema mora se napraviti Profilerom na ručno odigranoj rundi ili
   sa Rascjepom — plan je u `MINI_TDD.md`, pogl. 6.
6. **Mjerenje je ponovljivo.** Tri pokušaja daju medijane 3,33 / 3,31 / 3,28 ms
   i rast memorije 3,23 / 3,41 / 3,55 MB — raspršenje ispod 10 %, pa će
   usporedba „prije/poslije” za R1.11 biti smislena.

---

## 4. Uočeni problemi

Popis je nastao iz čitanja koda, pokretanja builda, `Player.log` i upozorenja
prevoditelja. **Ništa od ovoga nije popravljeno** — M0 je mjerenje i popis, plan
je u `MINI_TDD.md`.

Provjerna sekvenca iz **Priloga C nije pokrenuta na M0**; stavke koje se na nju odnose
(npr. P7) izvedene su iz koda. Sekvenca ulazi u rad od M2 kao regresijska
provjera nakon svakog koraka refaktoriranja (`MINI_TDD.md`, pogl. 7, rizik
regresije).

Oznake: **A** arhitektura, **P** performanse, **I** ispravnost, **C** cjevovod.

### A — Arhitektura

| # | Gdje je | Kako se vidi | Ugroženi kriterij |
|---|---|---|---|
| A1 | `UI/UpgradePanelPresenter.cs:1325` `ApplyUpgrade` | UI sam primjenjuje nadogradnju i pritom trajno mijenja ScriptableObject assete: `config.maxHealth += 20`, `config.baseMelee.damage *= 1.25f`, `config.arrowCapacity += 10`. U Editoru vrijednosti ostaju promijenjene i nakon izlaska iz Play Modea, u buildu do gašenja igre. | R1.8, R1.3, R1.9 |
| A2 | `UI/HudPresenter.cs:836` `Update` | HUD odbrojava do vala i sam poziva `context.Flow.StartWave()`. Bez HUD-a val nikad ne počne — UI je dio petlje igre. | R1.8, R1.1 |
| A3 | `Upgrades/UpgradeDatabase.cs` | Osam nadogradnji složeno je `switch`om u kodu preko `ScriptableObject.CreateInstance`. `UpgradeDefinition` nema `[CreateAssetMenu]`, pa se novi asset ne može ni stvoriti iz izbornika. | **R1.5** |
| A4 | `Waves/WaveDirector.cs:399` | Valovi su `int[] enemyCount/maxAlive/spawnInterval/groupSize` u kodu, `WaveCount => 3`, `IsLastWave(i) => i >= 2`, tip neprijatelja literal `"Macevalac"`. Vrata vala su `if (index == 2 && g.Mask == GateMask.SW)`. | **R1.6** |
| A5 | `Enemies/Enemy.cs` | Nema stanja: pet usporednih `bool`ova (`isEntering/isChasing/isAttacking/isHit/isDead`) i tvrdo upisana vremena (`attackTimer >= 0.4f`, `>= 1f`, `hitTimer = 0.25f`), dok `attackWindup`, `attackRecovery` i `hitStun` iz `Macevalac.asset` nitko ne čita. Polje `telegraph` **jest** spojeno u prefabu (`Enemy_Macevalac_V01…V06`), ali ga kod dira samo na jednom mjestu — `Init` ga gasi (`SetActive(false)`) i nikad više ne pali → napad nema vidljivu pripremu. | **R1.2** |
| A6 | `Core/ArenaContext.cs:66` | `public static ArenaContext Instance` postavlja se u `Awake` i nikad ne briše. `PlayerInputReader.Awake` ga čita bez provjere (`ArenaContext.Instance.CameraRig…`) — ovisnost o redoslijedu izvršavanja, `NullReferenceException` ako se redoslijed promijeni. | R1.4 |
| A7 | `Core/GameEvents.cs:186` | Statički eventi brišu se samo unutar `#if UNITY_EDITOR`. **U buildu** pretplatnici iz prethodne Arene ostaju na `EnemyKilled`, `WaveStarted`, `GloryChanged`… kroz sve runde. | **R1.4**, R2.6 |
| A8 | `Crowd/CrowdDirector.cs` | Razine se ne čitaju iz `CrowdConfig.levels` nego se duplaju u kodu (`MoodLabel` dijeli s 25, prag bacanja je literal `value >= 60f`, bonus Ljubimca publike je literal `*= 1.5f`). Podaci u `Publika.asset` su točni i neiskorišteni. | R1.7, R1.8 |
| A9 | cijeli `Assets/_Kolosej/Scripts` | **Nema nijedne skripte koja svira zvuk**: 0 pojavljivanja `AudioSource`, 0 `AudioSource` komponenti u sceni. Polja `WeaponDefinition.attackSounds`, `PickupDefinition.pickupSounds`, `ThrowableDefinition.landSounds` nitko ne čita, a `Assets/_Kolosej/Audio` ima cijeli paket. `CameraRig.Shake()` postoji, ali se ne poziva nigdje. | **R1.13** |
| A10 | `Combat/Projectile.cs:1005` | `team` se prima i sprema, ali se ne koristi: petlja gađa `FindObjectsByType<Enemy>()`, dakle svaki projektil pogađa samo neprijatelje, bez obzira tko ga je ispalio. Strijelčev projektil nikad ne bi pogodio igrača. | R2.1 |

### P — Performanse

| # | Gdje je | Kako se vidi | Ugroženi kriterij |
|---|---|---|---|
| P1 | `Combat/Projectile.cs:1005` `Update` | **`FindObjectsByType<Enemy>(…)` po projektilu po frameu.** Alocira polje svih neprijatelja svakih 16 ms za svaki projektil u letu. U Profileru `Projectile.Update` i `GC.Alloc` rastu linearno s brojem projektila × neprijatelja. | R1.11, R2.4 |
| P2 | `Combat/ProjectileSystem.cs:1054` | `Instantiate` pri ispaljivanju i `Destroy` pri pogotku, iako `PrefabPool` postoji u sceni i koristi se za neprijatelje, markere i predmete. Svaka strijela je alokacija i uništavanje. | R1.11, R2.4, R2.6 |
| P3 | `Crowd/CrowdView.cs:380` | Komentar tvrdi `Graphics.DrawMeshInstanced`, kod radi **`Graphics.DrawMesh` po gledatelju po podmeshu** i uz to alocira **`new MaterialPropertyBlock()` za svakog od 442 gledatelja svaki frame**. To je ~442 × podmesh poziva crtanja i 442 alokacije po frameu. Najskuplja pojedinačna stvar u sceni i prvi kandidat za R1.11. | **R1.11**, R2.4, R2.5 |
| P4 | `UI/HudPresenter.cs:848` `Update` | Četiri spajanja stringova po frameu (`"VAL " + … + " / " + …`, strijele, naziv razine) i pripadni `TMP_Text.text` setteri → stalni `GC.Alloc` i ponovni layout TextMesh Proa, i kad se ništa nije promijenilo. | R1.11, R2.4 |
| P5 | `UI/HudPresenter.cs:833` | `Lazy.Find(ref settingsPanel)` zove `FindFirstObjectByType<SettingsPanel>(FindObjectsInactive.Include)` **svaki frame**, jer u Areni nema `SettingsPanel` pa se predmemorija nikad ne popuni. | R1.11, R2.4 |
| P6 | `Enemies/EnemyRegistry.cs:292` | `AliveCount` je `O(n)` petlja, a zove se iz `WaveDirector.Update` i `BenchmarkArenaAdapter` svaki frame. | R1.11 |
| P7 | `DevTools/ProvjeraMode.cs:922` | `OnGUI` s dugim literalom izvodi se svaki frame (IMGUI) kad god je `-provjera` aktivan — točno tijekom provjerne sekvence. | R1.9 |
| P8 | `Core/GameFlow.cs:258` | `Update` uspoređuje `Run.Glory` s `lastGlory` svaki frame, iako `RunState.GloryChanged` postoji i nitko ga ne sluša. | — |
| P9 | build | Build je **601 MB** i sadrži `SampleScene`, `TutorialInfo`, `Readme.asset`, Synty demo scene i mapu `…_BurstDebugInformation_DoNotShip`. | R2.5, R1.14 |

### I — Ispravnost

| # | Gdje je | Kako se vidi | Ugroženi kriterij |
|---|---|---|---|
| I1 | `Player/PlayerStats.cs:780` | `MaxHealth => config.maxHealth` i `ArrowCapacity => config.arrowCapacity` **ne gledaju `UpgradeSet`**, a `DamageFor(weapon) => weapon.damage` ignorira `DamageMultiplier`, koji je napisan i nikad pozvan. Čelična koža, Oštrica, Napeta tetiva i Puni tobolac preko statova ne rade ništa — zato ih A1 „popravlja” mijenjanjem asseta. Invarijanta 5.10 pada već na prvom koraku Priloga C. | **R1.9**, R1.5 |
| I2 | `Player/PlayerStats.cs:782` | `DodgeCooldown => Apply(config.dodgeCooldown, StatType.MoveSpeed)` — krivi `StatType`. Brze noge (+15 % brzine) skraćuju i cooldown izmicanja. | R1.9 |
| I3 | `Player/PlayerStats.cs:781` | `MoveSpeed => Apply(5.5f, …)` s komentarom `TODO hack`. `Igrac.asset` kaže 5 m/s (Prilog D); podatak se ne koristi. | R1.9 |
| I4 | `Waves/WaveDirector.cs:466` | `openGates[UnityEngine.Random.Range(0, gates.Count)]` — indeksira `openGates`, a raspon uzima iz `gates`. U trećem valu jugozapadna vrata ispadaju (`openGates.Count == 3`, `gates.Count == 4`), pa `Random.Range(0, 4)` u četvrtini slučajeva vrati indeks 3 → `ArgumentOutOfRangeException` u `WaveDirector.Update`. Izvedeno iz koda; potvrđuje se igranjem do trećeg vala (benchmark zaustavlja valove pa ga ne pokriva). Uz to `while (picked.Count < group)` može vrtjeti u prazno ako je skupina veća od broja otvorenih vrata. | **R1.4**, R1.1 |
| I5 | `Enemies/EnemyFactory.cs:265` | `enemy.Died += (e, info) => GameEvents.RaiseEnemyKilled(e);` pretplaćuje se **pri svakom stvaranju** i nikad se ne odjavljuje. Instanca se vraća u bazen i ponovno koristi, pa ista instanca nakuplja rukovatelje: jedno ubojstvo diže `EnemyKilled` više puta → `WaveDirector.killed` juri naprijed i val završi prerano, a slava i oduševljenje broje se višestruko. | **R1.1**, R1.7 |
| I6 | `Upgrades/UpgradeController.cs:534` | `UnityEngine.Random.Range(0, available.Count - 1)` — gornja granica je isključiva, pa se **zadnja dostupna nadogradnja nikad ne ponudi**. | R1.5 |
| I7 | `Upgrades/UpgradeDatabase.cs:614` | Čelična koža, Oštrica, Napeta tetiva, Puni tobolac i Ljubimac publike nemaju nijedan `StatModifier` niti `icon`. Kartica nadogradnje prikazuje prazan okvir. | R1.5 |
| I8 | `Crowd/CrowdDirector.cs:33` | `switch (value / 25f)` s cjelobrojnim konstantama: podudara se samo točna nula, a razine u `Publika.asset` su 0/20/40/60/80. **Naziv razine na HUD-u je zato prazan** — vidljivo na snimci, uz mjerač pun do kraja. | R1.7, R1.8 |
| I9 | `Crowd/CrowdDirector.cs:87` | `OnEnemyDamaged` diže oduševljenje za **svaku** štetu, uključujući `DamageSource.Hazard` i `Debug` (tipka F6). MDD 5.5: šteta koju igrač nije nanio ne smije povećavati oduševljenje. | R1.7 |
| I10 | `Core/GameFlow.cs:299` | `ClearLeftoverEnemies` mijenja `context.Enemies.enemies` dok po njoj iterira i hvata `InvalidOperationException` praznim `catch { }`. Dio neprijatelja preživi kraj vala, a iznimka se ne vidi. | **R1.4** |
| I11 | `UI/GameSettings.cs:697` | `Save` piše rekord kroz `Format.Thousands` (`"3.965"`), a `Load` ga čita `int.Parse(…, InvariantCulture)`; glasnoća se piše trenutnom kulturom (`"0,8"`), čita se invarijantno. Od 1000 bodova naviše rekord i glasnoća se **tiho gube** pri sljedećem pokretanju — iznimku pojede `catch { }`. | R2.8 |
| I12 | `UI/HudPresenter.cs:827` | `GameEvents.GloryChanged -= OnWaveStarted;` — odjavljuje krivi rukovatelj. `OnGlory` ostaje pretplaćen na uništeni objekt. **Izmjereno:** `Player.log` ima 188–196 `NullReferenceException` po deset rundi, sve iz `HudPresenter.OnGlory` ← `GameEvents.RaiseGloryChanged` ← `GameFlow.Update`, počevši od druge runde. Kako stara pretplata puca prva, živi HUD od druge runde prestaje dobivati `GloryChanged`. | **R1.4** |
| I13 | `Crowd/CrowdThrower.cs:181` | `ThrowPotion` zove `Random.InitState((int)(Time.realtimeSinceStartup * 100))` pri svakom bacanju i time ponovno sije **globalni** Unity RNG; `WaveDirector` također koristi `UnityEngine.Random` umjesto `ArenaContext.Rng`. Fiksni seed benchmarka (Prilog A) time prestaje vrijediti. | Prilog A |
| I14 | `Player/Gladiator.cs:92` | Podizanje koristi tvrdo upisanih `bestDistance = 2f` umjesto `config.pickupRadius` (1,6 m) i piše `Debug.Log` pri svakom podizanju. | R1.10 |
| I15 | `UI/MainMenuController.cs:1095` | `async void Start()` s `await Task.Delay(400)`; ako se scena napusti unutar tih 400 ms, nastavak dira uništene objekte. **Izmjereno:** svako pokretanje `-benchmark` ostavi točno jednu `NullReferenceException` iz `MainMenuController.Start` preko `AsyncMethodBuilderCore.ThrowAsync`. Najbolji rezultat se usto ispisuje `ToString("N0")` po kulturi sustava, iako `Format.Thousands` postoji. | R1.4 |
| I16 | `Core/GameFlow.cs:327`, `Player/PlayerInputReader.cs:44` | **Nema pauze, ekrana rezultata ni Ponovo.** `EndRun` samo pričeka 4 s i učita meni. `PausePressed` i `TimeController.SetPaused` postoje, ali ih nitko ne zove — Esc u Areni ne radi ništa. | **R1.1**, R1.3, R1.10 |
| I17 | `UI/HudPresenter.cs:43` | Tri HUD elementa su spojena u Inspectoru, a kod im nikad ne upisuje vrijednost: `multiplierText` se postavi na `"×1"` u `Start` i tu ostaje (na snimci piše `×1` dok je publika na razini Pomahnitala, gdje je množitelj ×3), `moodIcon` se ne mijenja po razini iako `CrowdLevel.moodIcon` postoji u podacima, a `dodgeCooldown` i `dodgeLabel` se ne osvježavaju iako `GladiatorMotor.DodgeCooldownLeft/Total` postoje. MDD pogl. 6 traži sve troje na HUD-u. | R1.8, R1.10 |

### C — Cjevovod

| # | Gdje je | Kako se vidi | Ugroženi kriterij |
|---|---|---|---|
| C1 | isporučena arhiva | Bez Git povijesti i bez LFS-a; 1,2 GB binarnih asseta. Bez LFS-a repozitorij je neupotrebljiv. **Riješeno u ovom milestoneu** (Z0.1). | R1.12 |
| C2 | `ProjectSettings/ProjectVersion.txt` | `6000.3.25f1`, a MDD propisuje `6000.3.24f1`. Otvaranje na drugom računalu nudi nadogradnju verzije ili javlja neslaganje. | R1.14 |
| C3 | `Data/Publika/Publika.asset`, `Data/Neprijatelji/Macevalac.asset` | Asseti nose polja koja **u kodu više ne postoje**: svaka razina ima `dropTable`, a Mačevalac `behaviour`, `retreatRange`, `projectileSpeed`, `projectilePrefab`. Sva četiri GUID-a tablica bacanja ne vode ni na jedan asset u projektu. Podaci su pisani prema bogatijoj shemi od koda; prvim sljedećim spremanjem Unity ih tiho briše. | R1.6, R1.7 |
| C4 | Build Settings, `Assets/TutorialInfo`, `Assets/Readme.asset` | `SampleScene` je uključena u build; ostaci Unity predloška i Synty demo scene isporučuju se igraču. | R1.14, R2.5 |
| C5 | `ProjectSettings` | Zadana rezolucija je 1024×768, a Prilog A traži 1920×1080: svako mjerenje mora ručno dodati `-screen-width/-screen-height`. Tvrtka je `DefaultCompany`, pa `benchmark_*.csv`, `Player.log` i `postavke.txt` završavaju u `…/LocalLow/DefaultCompany/ProjektniZadatakKolosej`. | Prilog A, R1.14 |
| C6 | `Assets/_Kolosej/Scripts` | Nema `.asmdef` za kod igre — sve se prevodi u `Assembly-CSharp` zajedno sa Synty skriptama, pa svaka izmjena jedne skripte znači potpuni recompile. Test sklop za R2.11 nema gdje. | R2.11 |
| C7 | `Output/Build` | Build sadrži `ProjektniZadatakKolosej_BurstDebugInformation_DoNotShip`. | R2.5 |
| C8 | prevoditelj | Build prolazi s 7 upozorenja: `CS0067` za četiri nikad podignuta `GameEvents` (`CrowdLevelChanged`, `ItemLanded`, `ArrowsEmpty`, `WeaponBroken`) i `CS0414` za `Enemy.chestHeight` i `LoadingScreen.minimumDuration`. Svako upozorenje pokazuje na nedovršeni sustav. | — |
| C9 | `UI/LoadingScreen.cs:1036` | `SceneManager.LoadScene` je sinkron: ekran učitavanja se ne može animirati dok scena stiže, `minimumDuration` se ne koristi, `SetProgress` je zalijepljen na 0,5. | R2.7 |

### Kriteriji koje je nemoguće zadovoljiti bez izmjene postojećeg koda

Dokument zadataka kaže da je dio posla otkriti koji su to. Prema ovoj analizi:

| Kriterij | Zašto traži izmjenu postojećeg koda |
|---|---|
| **R1.5** (nadogradnja bez koda) | `UpgradeDatabase` gradi nadogradnje `switch`om, a `UpgradePanelPresenter.ApplyUpgrade` ih primjenjuje drugim `switch`om po `id`-u. Dok oba postoje, nova nadogradnja traži dvije izmjene koda. (A3, A1, I7) |
| **R1.6** (val bez koda) | Tri polja s brojevima i `WaveCount => 3` u `WaveDirector`. (A4) |
| **R1.8** (UI ne upravlja stanjem) | `HudPresenter` pokreće val, `UpgradePanelPresenter` mijenja assete. (A2, A1) |
| **R1.9** (invarijanta statova) | `PlayerStats` ne zbraja nadogradnje; nijedna količina podataka to ne popravlja. (I1, I2, I3) |
| **R1.4** (pet rundi bez iznimke) | `GameEvents` se u buildu ne čisti, `HudPresenter` odjavljuje krivi rukovatelj, `WaveDirector` ima indeks izvan raspona. (A7, I12, I4, I10) |
| **R1.2** (stanja Mačevalca) | `Enemy` nema stanja ni vidljivu pripremu. (A5) |
| **R1.13** (povratna informacija) | Nema zvuka ni tresnje kamere. (A9) |

---

## 5. Snimke

Snimke su iz builda `Output/Build/Kolosej.exe` (commit `b7fc65f`), renderano
1920×1080, skriptom `Dokumentacija/Snimke/capture.ps1`. Izvorne datoteke stoje u
`Dokumentacija/Snimke/`.

Arena je snimana tijekom `-benchmark` scenarija, a njega **ne vodi
`WaveDirector`**: `BenchmarkArenaAdapter.BeginScenario` zaključava oduševljenje
na razinu 4 (Pomahnitala), uključuje autopilota i stvara neprijatelje izravno
preko `EnemyFactory`. Zato na HUD-u cijelo vrijeme piše „VAL 1 / 3”, a brojač
neprijatelja stoji na `0` — `HudPresenter` ga puni iz `context.Waves.Remaining`
samo dok val traje. Oboje je posljedica mjernog scenarija, ne zaseban problem.

![Arena na početku scenarija](Dokumentacija/Snimke/arena_benchmark_02.png)

*Slika 1. Početak scenarija, slava 3.780. Mjerač oduševljenja je pun jer je
razina zaključana na Pomahnitalu, ali je **naziv razine iznad mjerača prazan**
(**I8**), a množitelj uz desni kraj mjerača piše `×1` umjesto `×3` (**I17**).*

![Arena sredinom scenarija](Dokumentacija/Snimke/arena_benchmark_03.png)

*Slika 2. Sredina scenarija, slava 5.940. Neprijatelji se skupe u jednu hrpu oko
igrača: `Enemy` nema stanja ni vidljivu pripremu napada (**A5**), pa se
ponašanje svodi na prilaženje i udaranje.*

![Arena na kraju scenarija](Dokumentacija/Snimke/arena_benchmark_04.png)

*Slika 3. Kraj 60-sekundnog scenarija, slava 7.710. Isti nedostaci HUD-a stoje i
nakon pune minute — nisu posljedica jednog framea, nego toga što se
`multiplierText` upisuje samo u `Start` (**I17**).*

![Glavni meni](Dokumentacija/Snimke/meni_01.png)

*Slika 4. Glavni meni. Okvir **Najbolji rezultat** je prazan jer
`MainMenuController.Start` gasi taj element kad je `GameSettings.BestScore == 0`.
Rekord se sprema tek u `GameFlow.EndRun`, a benchmark runde izlaze preko
`ExitToMenu()`, pa nakon mjerenja `postavke.txt` ni ne postoji. Snimka je
odrezana po gornjem rubu (vidi `AI_LOG.md`).*

---

## 6. Što je promijenjeno u odnosu na isporučenu arhivu

Ništa u igri. Na razini repozitorija dodano je samo ovo:

| Datoteka | Zašto |
|---|---|
| `.gitignore`, `.gitattributes` | Z0.1 / R1.12 |
| `BASELINE.md`, `MINI_TDD.md`, `MJERENJA.md`, `AI_LOG.md` | M0 i M1 (MDD pogl. 13) |
| `BASELINE.docx`, `MINI_TDD.docx` | isti tekst u Word formatu, složen iz `.md` izvora; `.md` ostaje ono što se diffa |
| `Dokumentacija/Mjerenja/*`, `Dokumentacija/Snimke/*` | dokaz pokretanja i prvo mjerenje |

`Assets/` i `ProjectSettings/` identični su arhivi. Build je složen pomoćnom
Editor skriptom koja je nakon builda obrisana i **nije** u repozitoriju (vidi
`AI_LOG.md`); ista se funkcija dobiva ručno kroz *File → Build Profiles*.
