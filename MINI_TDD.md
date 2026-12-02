# Mini TDD

Plan refaktoriranja prototipa Kolosej do kriterija iz MDD pogl. 9. Predaja za
**M1 (Z1.1)**, tag `m1`. Polazište je `BASELINE.md`; oznake (A1, P3, I4…) su
problemi iz pogl. 4 tog dokumenta. Živi dokument: odstupanja idu u pogl. 8.

## 1. Problem

1. **Statovi ne poštuju nadogradnje.** `PlayerStats` ignorira `UpgradeSet`
   (I1–I3), pa `UpgradePanelPresenter.ApplyUpgrade` trajno mijenja SO assete da
   bi se išta dogodilo (A1). Invarijanta 5.10 pada, runda ne kreće od nule.
2. **Sadržaj je u kodu.** Nadogradnje su `switch` (A3), valovi tri `int[]` (A4).
   R1.5 i R1.6 traže demonstraciju bez koda — danas nemoguće.
3. **Životni vijek nije riješen.** Statički `GameEvents` se u buildu ne čisti
   (A7), `HudPresenter` odjavljuje krivi rukovatelj (I12), `EnemyFactory`
   pretplaćuje lambdu na objekt iz bazena (I5). Otud ~190 iznimaka na deset
   rundi — R1.4 pada.

Nedostaju i cijeli sustavi: pauza i ekran rezultata (I16), zvuk (A9), pad
oduševljenja i tablice bacanja (A8). Brzina nije kritična (3,31 ms), ali trošak
je na krivom mjestu: `CrowdView` alocira po gledatelju po frameu (P3).

## 2. Ciljna struktura

```
ULAZ     PlayerInputReader / GladiatorAutoPilot ─▶ PlayerCommands
            │
SUSTAVI  ArenaContext (korijen kompozicije)
(scena)  GameFlow · WaveDirector · EnemyFactory · PoolService
         CrowdDirector · UpgradeController · ArenaEvents (instanca)
            │
DOMENA   čisti C#, bez MonoBehaviourâ, testabilno
         PlayerStats · StatPipeline · UpgradeSet · CrowdMeter · RunState
            │
PODACI   ScriptableObject, bez logike toka
         PlayerConfig · WeaponDefinition · EnemyDefinition · DropTable
         UpgradeDefinition · UpgradePool · WaveDefinition · WaveSet
         HazardDefinition · CrowdConfig · FeedbackBank

PRIKAZ   HudPresenter · UpgradePanel · PausePanel · ResultPanel
         CrowdView · AudioDirector · CameraRig
         ▲ pretplata na događaje sustava i domene
```

**Pravilo ovisnosti:** strelica ide samo prema dolje. Prikaz čita i pretplaćuje
se, ali ne mijenja stanje; jedini put natrag je radnja igrača kao poziv naredbe
(`UpgradeController.Choose(i)`, `GameFlow.TogglePause()`). Time padaju A1 i A2.

| Sustav | Danas | Ciljno |
|---|---|---|
| `PlayerStats` | vraća `config.*` | jedini izvor izvedenih statova: `PlayerConfig + UpgradeSet` kroz `StatPipeline`; invarijanta 5.10 je samo ovdje |
| `UpgradeDatabase` | `switch` u kodu | briše se; zamjenjuje ga `UpgradePool` (SO s popisom asseta) |
| `WaveDirector` | tri `int[]` | izvršava `WaveSet` → `WaveDefinition[]` |
| `Enemy` | pet usporednih `bool`ova | `EnemyStateMachine`, vremena iz `EnemyDefinition` |
| `GameEvents` (static) | nikad se ne čisti | `ArenaEvents` instanca, živi i umire sa scenom |

## 3. Obrasci

| Obrazac i gdje | Zašto | Odbačena alternativa |
|---|---|---|
| **SO kao podatak** — nadogradnje, valovi, oružja, neprijatelji, tablice bacanja | jedini Unity mehanizam gdje novi asset ulazi u igru bez prevođenja, s Inspectorom i GUID referencom; temelj R1.5, R1.6, R2.9 | JSON/CSV: gubi reference na prefab, ikonu i zvuk; demonstracija postaje uređivanje teksta |
| **Strategy** — `IWeaponBehaviour`, `IHazardBehaviour`, učinci nadogradnji | enum u podatku + registar implementacija; novi asset kombinira postojeću strategiju s novim brojkama (MDD 5.3, 5.5, 5.6) | podrazred SO-a: za **novi tip ponašanja** opet traži kod, pa bi R1.5/R2.9 pali |
| **State** — `Enemy`: `Entering`, `Chasing`, `Attacking` (`Windup`/`Strike`/`Recovery`), `Hurt`, `Dead` | R1.2 traži odvojena stanja i vidljivu pripremu; danas isprepleteni `bool`ovi i magične konstante (A5) | `StateMachineBehaviour`: logika bježi u animacijski graf, izvan code reviewa i EditMode testova |
| **Observer** — `ArenaEvents`: `EnemyKilled`, `WaveStarted/Cleared`, `CrowdLevelChanged`, `ItemLanded` | R1.8 (UI reagira, ne upravlja) i R1.4: događaji nestaju sa scenom, nema pretplatnika iz prethodne runde (A7) | SO „event channel”: tridesetak asseta, teže praćenje; veze ionako radi kod |
| **Object Pooling** — jedan `PoolService` | R1.4, R1.11, R2.6; `Projectile` napušta `Instantiate`/`Destroy` (P2) | — |
| **Presenter** — HUD, paneli, `CrowdView` | R1.8 doslovno: preslikava događaj → tekst/sliku, bez računanja | — |

**Singleton kritički:** `ArenaContext` ostaje korijen kompozicije, ali gubi
`static Instance` (A6) — statika preživi scenu, skriva ovisnosti i onemogućuje
EditMode test; ovisnosti idu kroz Inspector ili `Init(context)`. `GameSettings`
ostaje statičan (procesno je globalan), ali dobiva `Load()`/`Save()` i prestaje
ovisiti o kulturi sustava (I11).

**Pravilo pretplate:** svaki `+=` ima parni `-=` s istim rukovateljem (I12),
nijedna pretplata ne ide lambdom na objekt iz bazena (I5), sve se gasi u
`IPooled.OnDespawned`.

## 4. Plan refaktoriranja

Svaki korak ostavlja igru u radnom stanju i završava commitom koji se pokreće.

| # | Korak | Rješava → kriterij |
|---|---|---|
| R0 | asmdef za runtime i testove; EditMode test invarijante 5.10 koji **pada** | C6 → mreža prije prve izmjene |
| R1 | `PlayerStats` zbraja `UpgradeSet` kroz `StatPipeline`; `ApplyUpgrade` se briše iz UI-a | I1–I3, A1 → R1.9 |
| R2 | `[CreateAssetMenu]`, osam nadogradnji kao asseti, `UpgradePool`; `UpgradeDatabase` se briše | A3, I6, I7 → **R1.5** |
| R3 | `WaveDefinition` + `WaveSet`; ispravak indeksa vrata | A4, I4 → **R1.6** |
| R4 | `ArenaEvents` instanca; revizija svih pretplata; ugovor bazena | A7, I5, I12, A6 → **R1.4** |
| R5 | `EnemyStateMachine`; `telegraph` se pali u pripremi | A5 → **R1.2** |
| R6 | pauza, ekran rezultata, Ponovo; HUD prestaje voditi petlju | A2, I16 → **R1.1, R1.3, R1.8** |
| R7 | `CrowdMeter` u domeni; razine i `DropTable` iz podataka | A8, I8, C3 → **R1.7** |
| R8 | `AudioDirector` + `FeedbackBank`; pet događaja iz MDD pogl. 7 | A9 → **R1.13** |
| R9 | projektili u bazen, `CrowdView` na `DrawMeshInstanced`, HUD na događaje | P1–P6 → **R1.11** |
| R10 | čišćenje builda, `README.md`, `PROMJENE.md`, Prilog C u buildu | C4, C7 → **R1.14** |

R0–R6 su **M2**, R7–R10 **M3**. Redoslijed slijedi ovisnosti: mreža prije
statova, statovi prije nadogradnji kao podataka (inače nemaju gdje djelovati),
životni vijek događaja prije R5/R6 koji dodaju nove pretplatnike.
**Ne dira se `Assets/_Tools/`** (pravilo 7); adapteri u `DevTools` moraju
zadovoljavati `IBenchmarkArena`/`IBenchmarkMenu`, što se provjerava
pokretanjem `-benchmark` nakon R4, R6 i R9.

## 5. R1.5 i R1.6 — podaci umjesto koda

**Nadogradnja bez koda.** `UpgradeDefinition` nosi `id`, naziv, opis, ikonu,
`repeatable`, polje `StatModifier` (`StatType` × `Flat|Percent` × iznos) i polje
`BehaviourModifier`; `UpgradePool` je jedini izvor koji `UpgradeController`
čita. Na obrani (npr. „+30 % brzine izmicanja”): `Create → Kolosej →
Nadogradnja` → `StatModifier { DodgeCooldown, Percent, −30 }` → povuci u
`UpgradePool.upgrades` → Play. Skripta se ne otvara jer `StatPipeline` čita
učinak generički po `StatType`, a ne `switch`em po `id`-u; pri assetiranju
Priloga D provjerava se da su svi učinci pokriveni i dodaju se rezervne stavke
(`DodgeDuration`, `PickupRadius`).

**Val bez koda.** `WaveDefinition`: `{EnemyDefinition, broj}[]`, `GateMask`,
razmak ulaska, najviše živih, veličina skupine, `finale`. `WaveSet` drži uređeni
popis i zamjenjuje `WaveCount`, `IsLastWave` i sve `int[]`. Na obrani: otvori
`WaveSet_Standard` → element 2 → promijeni broj, vrata i razmak → Play. Novi
val: `Create → Kolosej → Val` i povuci u `WaveSet.waves`. Dok Strijelac ne
postoji, `WaveDirector` preskače unos s praznim `EnemyDefinition` — bez koda.

## 6. Mjerenje

Protokol je Prilog A, nepromijenjen: Release build za vremena frameova,
Development Build na Profileru za alokacije i draw callove, 1920×1080, VSync
isključen, **Editor i ostale aplikacije zatvoreni**, tri ponavljanja, medijan.
Baseline iz M0 mjeren je uz otvoren Editor, pa se **„prije” za R1.11 mjeri
iznova** neposredno prije R9: usporedivo je samo mjereno u istim uvjetima.

| Što | Čime | Kada | Kriterij |
|---|---|---|---|
| medijan / p95 / max framea | `-benchmark` | nakon R4, R6; prije i poslije R9 | R1.11, R2.4 |
| `GC.Alloc`, draw callovi, SetPass | Profiler, Frame Debugger | prije i poslije R9 | R1.11, R2.5 |
| managed memorija i objekti, runda 1 → 10 | `-benchmark-runde` | nakon R4 i R9 | R2.6 |
| najdulji frame prijelaza | `-benchmark-runde` | nakon R6 | R2.7 |
| iznimke u `Player.log` | pet rundi u buildu | nakon R4 i R6, pred predaju | R1.4 |

**Usko grlo za R1.11: P3 — `CrowdView`**, 442 gledatelja × (`new
MaterialPropertyBlock()` + `DrawMesh` po podmeshu) svaki frame. Mjerivo istim
scenarijem prije i poslije (`-benchmark` drži publiku na Pomahnitaloj), popravak
jasan: jedan `MaterialPropertyBlock` izvan petlje i `DrawMeshInstanced` u
serijama do 1023 matrice. Rezerva: **P1 — `Projectile.Update` s
`FindObjectsByType`**, mjeren s Rascjepom, jer je baseline zabilježio najviše
jedan projektil istovremeno. Unosi u `MJERENJA.md` idu u obliku iz priloga.

## 7. Rizici i plan B

| # | Rizik | Plan B |
|---|---|---|
| 7.1 | **LFS kvota** (visoka): 1,1 GB premašuje besplatnu GitHub kvotu od 1 GB | fakultetski GitLab ili Azure DevOps, ili data pack; odluka **prije M2**, jer R1.12 traži dokazan klon |
| 7.2 | **Verzija Unityja** (srednja): projekt je 6000.3.25f1, MDD traži 24f1 (C2) | provjeriti kopiju u 24f1 s URP 17.3; ako prolazi, spustiti verziju zasebnim commitom, inače ostati i navesti u `README.md` |
| 7.3 | **Gašenje statičkog `GameEvents`** (R4) dira mnogo datoteka odjednom | dva commita: `ArenaEvents` uz `GameEvents` koji prosljeđuje, pa zamjena sustav po sustav, pa brisanje statike |
| 7.4 | **Opseg** (visoka): Razina 1 je ~60 h, Z3.1 sam nosi 7 h i ovisi o R2 i R4 | prioritet cijela Razina 1; Z3.1 se isporučuje s točno onim predmetima koje R1.7 nabraja, bez poliranja |
| 7.5 | **Regresija** (srednja): sve što radi mora i dalje raditi, uključujući Prilog C | nakon svakog koraka `-provjera` do kraja + `-benchmark` da adapteri rade; README prototipa je referentni popis |
| 7.6 | **Tiho brisanje podataka** (visoka, C3): `Publika.asset` i `Macevalac.asset` nose polja kojih u kodu nema | prije izmjene sačuvati `git show baseline:…`; polja vratiti u kod u R3/R7 (`dropTable`, `retreatRange`, `projectileSpeed`, `projectilePrefab`) |

Kartica varijante još nije dodijeljena, pa se R2.12/R2.13 ne planiraju; Razina 2
gradi se redoslijedom neovisnim o kartici (Z4.1 Strijelac, Z4.2 opasni predmeti,
Z4.8 testovi), a plan varijante dopisuje se ovdje po primitku.

## 8. Odstupanja tijekom rada

| Datum | Korak | Odstupanje | Obrazloženje |
|---|---|---|---|
| — | — | — | — |
