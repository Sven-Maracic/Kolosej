# AI_LOG

Evidencija upotrebe AI alata prema pravilu iz *KOLOSEJ — Zadaci i bodovanje*,
pogl. 7 i MDD pogl. 14: alat, što je generirano ili predloženo, što je
promijenjeno i zašto. Neprijavljena upotreba tretira se kao neovlaštena pomoć.

| Alat | Verzija / način |
|---|---|
| Claude (Anthropic), model Opus | Claude Code u Claude desktop aplikaciji, s pristupom datotekama projekta i Unity Editoru preko Unity MCP-a |

---

## M0 — Baseline

### 1. Postavljanje repozitorija (Z0.1)

**Generirano:** prijedlog `.gitignore` za Unity 6 i `.gitattributes` s LFS
obrascima; redoslijed commitova.

**Promijenjeno i zašto:**
- Iz prijedloga su **izbačeni** obrasci koji bi u LFS stavili `*.asset`,
  `*.unity`, `*.prefab` i `*.mat` u cjelini. Unity YAML mora ostati tekst da bi
  se vidio u `git diff` i spajao `UnityYAMLMerge` alatom; u LFS-u je stavljen
  samo onaj `.asset` koji je stvarno binaran (`*_Mesh.asset`,
  `**/Meshes/*.asset`, `*SDF*.asset`). Obrasci su odabrani tek nakon što je
  izmjeren sadržaj projekta po tipu datoteke (619 MB `.fbx`, 233 MB `.asset`
  meshova, 175 MB tekstura).
- Obrazac `**/Fonts & Materials/*.asset` iz prvog prijedloga **ne radi** — Git
  ne dopušta razmak u obrascu. Zamijenjen je s `*SDF.asset` / `*SDF*.asset`,
  što hvata istu putanju. Provjereno s `git check-attr filter`.
- Prototip je podijeljen na sedam commitova umjesto jednog, jer pravilo 7
  izrijekom kaže da jedan commit s cijelim projektom nosi 0 na R1.12.

### 2. Build i mjerenje (Z0.2)

**Generirano:** pomoćna Editor skripta `Assets/Editor/KolosejBuild.cs`
(`BuildPipeline.BuildPlayer` za StandaloneWindows64) i PowerShell skripte
`run-benchmarks.ps1` i `capture.ps1`.

**Promijenjeno i zašto:**
- `KolosejBuild.cs` je **obrisan nakon builda** i nije u repozitoriju. Postoji
  samo zato što se build iz MCP-a nije mogao pokrenuti izravno; isti se rezultat
  dobiva ručno kroz *File → Build Profiles → Windows*. Ništa u
  `Assets/_Kolosej` ni `Assets/_Tools` nije dirano.
- Prva verzija `run-benchmarks.ps1` nije se izvršila: Windows PowerShell 5.1
  čita `.ps1` bez BOM-a kao ANSI, pa su hrvatski znakovi razbili parser.
  Skripta je prepisana bez dijakritike.
- Argumenti `-screen-width 1920 -screen-height 1080 -screen-fullscreen 1`
  dodani su jer je zadana rezolucija projekta 1024×768, a Prilog A traži
  1920×1080. Provjereno u `Player.log` da `BenchmarkRunner` prijavljuje
  `1920x1080`.
- `Assets/_Tools/` nije mijenjan ni na koji način.

### 3. Analiza i popis problema (Z0.3, Z0.4)

**Generirano:** prvi prolaz kroz svih 60 skripti i prijedlog popisa problema.

**Promijenjeno i zašto:**
- Svaka tvrdnja u popisu provjerena je u izvoru prije upisa. Primjeri provjera
  koje su promijenile tekst:
  - tvrdnja „`DamageMultiplier` se ne koristi” potvrđena je brojanjem
    pojavljivanja (`grep`) — pojavljuje se točno jednom, na mjestu deklaracije.
    Isto za `PausePressed`, `SetPaused`, `pickupRadius` i `CameraRig.Shake`.
  - tvrdnja o praznom nazivu razine (I8) potvrđena je na snimci iz builda, gdje
    je mjerač pun, a naziv razine prazan i množitelj `×1`.
  - broj sjedala (442) i nepostojanje ijednog `AudioSource`a izmjereni su
    upitom u Editoru, nisu procijenjeni.
  - dangling GUID-ovi tablica bacanja (C3) provjereni su pretragom `.meta`
    datoteka; sva četiri GUID-a ne vode ni na jedan asset.
- Iz prijedloga su **izbačene** stavke koje se nisu dale potvrditi u kodu, te
  stilske primjedbe bez veze s kriterijima iz MDD pogl. 9.
- Veza „problem → ugroženi kriterij” upisana je ručno prema MDD pogl. 9; ona
  je ono što popis čini upotrebljivim za M1 i nije preuzeta od alata.

### 4. Snimke i ispravci u `BASELINE.md`

**Generirano:** prijedlog teksta uz snimke zaslona i pretvorba dokumenta u Word
format.

**Promijenjeno i zašto:**
- Prvi je nacrt među izvorima popisa problema navodio i provjerni način iz
  Priloga C. **Sekvenca nije bila pokrenuta**, pa je tvrdnja ispravljena:
  navedeni izvori su čitanje koda, build, `Player.log` i upozorenja
  prevoditelja, uz izričitu napomenu da Prilog C ulazi u rad od M2 kao
  regresijska provjera.
- Tablica u poglavlju Snimke upućivala je na `arena_benchmark_01.png`, koja je
  obrisana jer je na njoj bila obavijest operativnog sustava. Ispravljeno na
  stvarno stanje (`_02`, `_03`, `_04`).
- Opis uz `meni_01.png` glasio je „glavni meni s najboljim rezultatom”. Na
  snimci je taj okvir **prazan**. Provjereno u kodu:
  `MainMenuController.Start` gasi element kad je `GameSettings.BestScore == 0`,
  rekord se sprema tek iz `GameFlow.EndRun`, a benchmark runde izlaze preko
  `ExitToMenu()`. Opis je zamijenjen onime što se na snimci stvarno vidi.
- Snimke su umetnute u dokument s potpisima. Svaka tvrdnja u potpisu provjerena
  je u kodu prije upisa: zaključana razina publike i stvaranje neprijatelja
  mimo `WaveDirectora` (`BenchmarkArenaAdapter.BeginScenario`), brojač
  neprijatelja koji se puni iz `context.Waves.Remaining` samo dok val traje
  (`HudPresenter`), množitelj koji se upisuje samo u `Start` (I17).
- `meni_01.png` je **odrezan po gornjem rubu za 114 px** jer je u desnom kutu
  bila obavijest upravljačkog programa grafičke kartice. Rez je izmjeren, ne
  procijenjen: donji rub obavijesti je na 111. retku, a prvi svijetli piksel
  natpisa igre na 118. Ostatak kadra nije diran. Isto je bio razlog brisanja
  `arena_benchmark_01.png`.
- `BASELINE.docx` je **isti tekst u Word formatu**, složen skriptom preko Word
  COM-a iz `BASELINE.md` (stilovi naslova, tablice, slike s potpisima, podnožje
  s brojem stranice). Sadržaj nije mijenjan pri pretvorbi; `.md` ostaje izvor
  koji se diffa u gitu. Uz prvi takav dokument u repozitoriju dodan je i LFS
  obrazac `*.docx`.

---

## M1 — Plan

### 5. `MINI_TDD.md` (Z1.1)

**Generirano:** struktura dokumenta prema predlošku iz priloga dokumenta
zadataka, prijedlog slojeva i popis obrazaca s alternativama.

**Promijenjeno i zašto:**
- Redoslijed koraka refaktoriranja složen je prema ovisnostima iz baselinea:
  R0 (testna mreža) prije R1 (statovi), R1 prije R2 jer nadogradnje bez
  ispravnog `PlayerStats`a nemaju gdje djelovati, R4 (životni vijek događaja)
  prije R5 i R6 jer oni dodaju nove pretplatnike.
- Odabir Strategy obrasca kao *enum + registar* umjesto podrazreda
  `ScriptableObject`a donesen je zbog R1.5/R2.9: podrazredi bi pri dodavanju
  novog tipa ponašanja ipak tražili kod.
- Rizik 7.8 (tiho brisanje polja `dropTable`, `retreatRange`,
  `projectileSpeed`, `projectilePrefab`) dodan je nakon čitanja samih
  `.asset` datoteka; alat ga nije predložio.
- Odluka da se „prije” mjerenje za R1.11 ponovi na commitu prije koraka R9, a
  ne preuzme iz M0, donesena je zato što je baseline mjeren uz otvoren Unity
  Editor, što Prilog A ne dopušta.
- Prvi je nacrt bio dug oko devet kartica. **Skraćen je na opseg koji Z1.1
  traži (1–2 stranice)**: zadržani su svi dijelovi koji se boduju (ciljna
  struktura, obrasci s alternativama, R1.5/R1.6, plan mjerenja, rizici), a
  izbačeni su opisi koji ponavljaju `BASELINE.md`. Duga radna verzija nije u
  repozitoriju; čuva se izvan njega kao bilješka za M2.
- `MINI_TDD.docx` je **isti tekst u Word formatu**, složen istom skriptom preko
  Word COM-a kao i `BASELINE.docx`. Sadržaj nije mijenjan pri pretvorbi; `.md`
  ostaje izvor koji se diffa u gitu.

---

## Što nije radio AI

- Nijedna datoteka u `Assets/_Tools/` nije mijenjana.
- Nijedna datoteka u `Assets/_Kolosej/` nije mijenjana u M0 ni M1 — oba
  milestonea su mjerenje, analiza i plan.
- Odluke o opsegu (što ide u Razinu 1, što u Razinu 2, redoslijed koraka,
  izbor uskog grla za R1.11) donesene su i obrazložene u `MINI_TDD.md`.
