# 📐 Game Design Document (GDD) — Viral Game Template

> **Projekt:** `POLTERRUSH`
> **Verzia:** `1.2 (Vertikálne 3-podlažné átriá + 5 získateľných častí tela/duše + Virálny záver s poisťovacím agentom)`
> **Nadväzuje na:** [NAVRH_HRY.md](./NAVRH_HRY.md)

---

## 1. Vízia a dizajnové piliere

### 1.1 Zhrnutie vízie (Vision Statement)
> *Krátky odsek (3–5 viet), ktorý vystihuje dušu hry. Každé rozhodnutie počas vývoja musí túto víziu podporovať.*

`Hyper-rýchla 3D fyzikálna akčná hra, ktorá spája nekompromisné tempo, akčnú hudbu a štýlové slow-mo likvidácie v štýle Ghostrunnera s absolútnou absurditou každodenného sveta. Ako nepolapiteľný poltergeist v reálnom čase posadáš bežné predmety, za jazdy na ne lepíš ďalšie a v priebehu zlomku sekundy preskakuješ medzi rozbitými troskami. Každá miestnosť je improvizovaný akčný film, v ktorom sa smiech bije s adrenalínom.`

### 1.2 Dizajnové piliere (3–4 pevné pravidlá)
1. **Pilier 1 — Badass akcia × Absurdný predmet:** `Hra sa tvári a znie ako smrtiaci high-speed akčný thriller (hudba, slow-mo, rýchlosť, rozbité sklo), ale tvoje zbrane a vozidlá sú stoličky, mikrovlnky, hasičáky a hriankovače. Ten kontrast JE virálny vtip.`
2. **Pilier 2 — Nikdy nezastavuj, stále improvizuj:** `Žiadne pomalé editorové menu a žiadna jedna „správna“ rutina. Veci chytáš, lepíš a preskakuješ za letu podľa toho, čo práve vidíš v miestnosti.`
3. **Pilier 3 — Fyzika a dopad musia bolieť (a baviť):** `Každý zásah nepriateľa, prerazenie steny či výbuch hasičáku musí mať brutálny Game Feel — slow-mo záber, odletujúce trosky, ragdoll a chrumkavý zvuk (napr. *DING!* mikrovlnky).`

### 1.3 Anti-Piliere (Čím táto hra zámerne NIE JE)
> *Rovnako dôležité ako vedieť, čo robíme, je vedieť, čo odmietame, aby sme sa neutopili v scope creepe.*
- ❌ **Žiadne bezduché opakovanie („robiť to isté dokola jak blbec“):** Žiadne pasívne "+5% damage" upgrady ani autopilot grind, kde hráč vypne mozog. Každá zmena/upgrade musí reálne zmeniť fyziku, stratégiu alebo spôsob pohybu.
- ❌ **Žiadne 10-minútové tutoriály a steny textu:** Hra musí baviť a vysvetliť sa akciou do 30 sekúnd.
- ❌ **Žiadna závislosť od matchmakingu / počtu hráčov:** Singleplayer jadro, ktoré si pustíš okamžite sám.

---

## 2. Gameplay architektúra & Herné slučky

### 2.1 Tri úrovne slučiek

| Úroveň slučky | Časový horizont | Popis | Hlavná motivácia hráča |
| :--- | :--- | :--- | :--- |
| **Micro Loop** *(Sekunda po sekunde)* | `3 – 15 sekúnd` | `Posadni predmet → naber rýchlosť → prilep kombo (E) → odpáľ/hoď (LMB/RMB) → 0,4s slow-mo kill-cam → v lete preskoč do ďalšej veci` | `Okamžitý Ghostrunner flow, chrumkavý dopad a smiech z fyziky` |
| **Session Loop** *(Jeden run vežou)* | `10 – 15 minút` | `5 poschodí (Kancelária → Kuchyňa → Supermarket → Posilňovňa → Strecha Boss). Po každom poschodí 5s výťah s výberom 1 z 3 Rule-Breaker perkov. Smrť holého ducha = 0,2s instant reštart poschodia (penalizácia do času/faktúry alebo limit žetónov v Ranked móde).` | `Eskalácia šialeného buildu, objavovanie komb, porazenie bossov a skóre na Faktúre z poisťovne` |
| **Meta Loop** *(Medzi hrami)* | `Dni – týždne` | `Odomykanie nových bizarných perkov a skrytého "Katalógu zakázaných komb" (encyklopédia), zbieranie S++ Rankov, Speedrun & Daily Seed rebríčky` | `Majstrovstvo pohybu, kompletný zoznam šialených komb a prekonávanie rekordov` |

### 2.2 Ovládanie, kamera a "Game Feel" (Juice)
- **Pohľad kamery:** `Štart v First-Person (Ghostrunner rýchlosť + prilepené predmety viditeľné na okraji obrazovky ako „zbrane“), voľné prepínanie do 3rd-Person (napr. kláves V) + automatická 0,4s dynamická 3rd-Person Kill-Cam pri štýlových slow-mo likvidáciách.`
- **Vstupy (koľko tlačidiel hráč potrebuje?):** `WASD + Space (pohyb/drift/impulz), LMB (aktivácia predmetu/komba), RMB podrž/pusť (1,5s Slow-Mo Eject + hod starého predmetu do nového cieľa), E (Magnet Snap — prilepenie druhého predmetu za jazdy), V (prepnutie 1st/3rd-Person), R (0,2s instant reštart poschodia)`
- **Faktor "Juice" (čo robí základnú akciu uspokojivou?):**
  - Vizuálna odozva (screen shake, hit-stop, častice, ragdoll): `FOV roztiahnutie a speed-lines pri vysokej rýchlosti, trieštiace sa sklo/kancelársky nábytok, ragdoll exorcistov, krátky hit-stop + 0,4s slow-mo kill-cam`
  - Zvuková odozva (pitch-shifting pri combe, chrumkavé SFX): `Pumpujúca elektronická/synthwave/DnB hudba (ktorá sa v slow-mo dramaticky ztlmi/spomalí na basy a pri dopade vybuchne dropom!) + komické reálne SFX (*DING!* mikrovlnky, syčanie hasičáku, pískanie koliesok stoličky)`
  - Fyzikálny / hmatový pocit: `Ťažký náraz objektu vs. ľahký bleskový preskok holého ducha`

### 2.3 Kľúčové mechaniky

| Mechanika | Ako funguje | Ako vytvára zábavu / viralitu | Potenciálny problém / balans |
| :--- | :--- | :--- | :--- |
| **Slow-Mo Eject & Throw (`RMB`)** | `Podržaním spomalí čas (1,5s), zamieri na nový predmet a vystrelí ducha; starý predmet letí zotrvačnosťou ako projektil` | `Plynulé reťazenie akcie bez zastavenia + clutch záchrany vo vzduchu tesne pred smrťou` | `Príliš dlhé slow-mo by zabilo tempo — riešenie: tvrdý 1,5s cooldown resetovaný killom` |
| **Magnet Snap & Zakázané kombá (`E`)** | `Štandardne 1 hlavný + 1 nalepený predmet; špecifické páry spustia real-world reakciu (kov+mikrovlnka, voda+olej, hasičák+stolička)` | `Obrovský discovery/experiment faktor a okamžite zrozumiteľný meme humor` | `Fyzika dvoch spojených RigidBody3D v úzkych dverách — riešenie: zlúčený zjednodušený collider + široké prechody` |
| **Polter-Overload (Katamari Golem mód)** | `Po 5 rýchlych killoch v rade (alebo cez vzácny perk) sa na 8s zapne magnetická aura, prilepí 4–5 vecí, prepne na 3rd-Person a preráža sadrokartónové steny` | `Extrémny kulminačný klip na TikTok (totálny nábytkový demolačný guličkový chaos) bez toho, aby kazil bežné 1st-Person ovládanie` | `Drop FPS pri množstve trosiek — riešenie: pooling objektov a limit aktívnych fyzikálnych trosiek` |
| **Štít predmetu vs. 1-Hit Holý duch** | `Zásah/náraz rozbije predmet a vyhodí hráča do vzduchu (slow-mo šanca na záchranu); zásah holého ducha = 0,2s instant reštart poschodia` | `Ghostrunner napätie bez frustrujúceho čakania; núti neustále meniť predmety` | `Ak v miestnosti dôjdu predmety — riešenie: zničiteľné kusy stále nechávajú menšie použiteľné trosky + pasce/zbrane nepriateľov` |

### 2.4 Krivka rizika a odmeny (Risk vs. Reward)
> *Väčšina virálnych hier núti hráča rozhodnúť sa medzi "zober bezpečnú výhru" a "riskuj všetko pre slávu / jackpot".*
- **Čo hráč riskuje?** `Čistý bezsmrtí run (S++ Rank), čas na rebríčku, a pri agresívnom preskoku na holého ducha okamžitý reštart poschodia.`
- **Čo môže získať, ak bude chamtivý?** `Rýchlejšie naplnenie Polter-Overload (Katamari Golem), vyššiu Faktúru za škody ($) za štýlové multi-killy a bonusové tajné kombá.`
- **Časový / eskalačný tlak (čo zabráni nudnému bezpečnému hraniu?):** `Exorcisti sa preskupujú a naťahujú vysávače/lasery; Combo-meter rýchlo padá, ak sa nehýbeš a neničíš; rýchlosť násobí škodu aj deštrukciu.`

---

## 3. Dizajn pre viralitu a tvorcov obsahu (Viral Engineering)

### 3.1 Čitateľnosť pre diváka (Spectatability)
- **Test bez kontextu:** Pochopí divák, ktorý zapol stream uprostred runu, do 5 sekúnd, kto vyhráva a čoho sa má báť?
  - `ÁNO: Sterilne biele/čisté pozadie (štýl SUPERHOT / Mirror's Edge) okamžite oddeľuje sýto farebné použiteľné predmety s hrubým komiksovým obrysom od čierno-oranžových lovcov duchov. V 1st-Person vidíš po bokoch prilepené predmety, nad nárazmi vyskakujú 3D nápisy ("DING!", "BONK!", "-$4,200!") a 0,4s 3rd-Person Kill-Cam ukáže každú absurdnú likvidáciu v plnej kráse.`

### 3.2 Generátor príbehov (Emergent Systems)
> *Namiesto naskriptovaných cutscén necháme dve jednoduché pravidlá zraziť sa a vytvoriť nečakaný chaos.*
- **Pravidlo X + Pravidlo Y = Nečakaná situácia Z ("Zakázaná fyzika každodenného života"):**
  1. `Kancelárska stolička + Hasiaci prístroj = Turbo Rocket Drift (extrémna rýchlosť + dymová clona, ktorá oslepí ostreľovačov)`
  2. `Mikrovlnka + Akýkoľvek kov (hrniec, panvica, vidlička, kovový rám) = Iskriaca plazmová bomba pri náraze`
  3. `Hriankovač + Barelový automat na vodu / sprinkler = Elektrický šok po celej mokrej zóne miestnosti`
  4. `Kávovar + Ventilátor = Vriaci kávový hurikán (knockback + poškodenie v zóne)`

### 3.3 Zdieľateľné výstupy (Shareable Artifacts)
- `[x]` **Výsledková karta / štatistika** (Faktúra z poisťovne: čas, škoda v $, najabsurdnejší kill, Rank)
- `[x]` **Automatický klip / fotka z najhoršieho momentu** (CCTV / Kill-Cam zmrazený záber najštýlovejšej likvidácie)
- `[x]` **Zdieľateľný seed / level kód / build kód** (Seed veže pre Speedrun a Daily Challenge porovnávanie)
- **Konkrétny návrh:** `Na konci poschodia/runu vybehne „Správa poisťovne & CCTV záznam“ s automaticky odfoteným najlepším slow-mo zásahom, rozpisom zničeného nábytku v dolároch a tlačidlom na skopírovanie karty + seedu.`

### 3.4 Nulové trenie pri vstupe (Zero-Friction Onboarding)
- **Prvých 10 sekúnd po spustení:** `1 klik ("PLAY") → hráč sa objaví priamo v prvej zamknutej kancelárii ako duch pred žiarivou červenou stoličkou a sklenenou stenou, za ktorou stojí 1 osamelý exorcista. Žiadne úvodné cutscény.`
- **Ako učíme mechaniky bez textu:**
  - `Miestnosť 1 (5s): Svietiaca stolička + ikona [RMB] → posadneš ju a rozbiješ sklo.`
  - `Miestnosť 2 (10s): Vedľa stoličky syčí červený hasičák s ikonou [E] → prilepíš ho, stlačíš [LMB] a katapultuješ sa cez exorcistu.`
  - `Miestnosť 3 (15s): Prvá reálna miestnosť s 3 lovcami a voľným výberom predmetov — hudba vybuchne naplno.`

---

## 4. Vizuál, zvuk a identita

### 4.1 Art Direction
- **Vizuálny štýl:** `Hybrid SUPERHOT / Mirror's Edge čistého kontrastu + Hi-Fi Rush komiksového Cel-Shadingu (hrubé čierne 3D obrysy okolo objektov a nepriateľov + vyskakujúce komiksové 3D onomatopoje ako "DING!", "BONK!", "ZAP!", "-$4,200!").`
- **Prečo práve tento štýl? (Rýchlosť výroby + rozpoznateľnosť):** `V Godote 4 sa cel-shader + inverted-hull outline + čisté ploché materiály bez náročných PBR textúr robia extrémne rýchlo (ideálne pre 2-mesačný sólo+AI vývoj), vyzerajú prémiovo a udržujú 100% čitateľnosť aj pri 100 km/h.`
- **Farebná paleta & kontrast:**
  - `Prostredie (steny, podlahy):` Jasné, čisté, mierne desaturované (biela, svetlosivá, jemný pastel podľa poschodia).
  - `Použiteľné predmety:` Sýte, ikonické farby (krikľavo červený hasičák, žltá stolička, chrómová/modrá mikrovlnka) + cel-shaded čierny obrys.
  - `Hráč / Duch:` Elektrická azúrovo-tyrkysová (Cyan) aura, speed-lines a energetický chvost.
  - `Nepriatelia (Agentúra lovcov duchov):` Matná čierna + varovná neónovo-oranžová/červená (lasery, vysávače, UV štíty).
- **Ikonický prvok (čím hru spoznáš z miniatúry na YouTube?):** `Pohľad na letiacu kancelársku stoličku s prilepeným hasičákom a iskriacou mikrovlnkou v komiksovom obryse s nápisom "-$14,500!" a odletujúcim exorcistom.`

### 4.2 Zvukový dizajn & Meme potenciál
- **Ikonické zvuky (ktoré si ľudia budú pamätať / citovať):** `Krištáľovo čisté mikrovlnkové *DING!* pri kill-came, komické pískanie koliesok kancelárskej stoličky pri 120 km/h, syčanie hasičáku, štrngot rozbitého skla, zvuk vysávača zapínajúceho sa za chrbtom.`
- **Hudba / ticho (3-vrstvový adaptívny kontrast):**
  - `Základný flow:` Temný **Synthwave / Cyberpunk Electro** (Ghostrunner energia).
  - `Vysoké kombo / Polter-Overload:` Plynulý prechod do agresívneho **Breakcore / Drum & Bass / Phonk** adrenalínu.
  - `Slow-Mo (RMB / Kill-Cam):` Low-pass filter (hudba klesne na dunivé basy) a pri dopade vybuchne späť do beatu!
  - `Prekliaty výťah (5s výber perku):` Okamžitý strih do trápne pokojnej **výťahovej bossa-novy** → dvere sa otvoria → masívny bass drop!
- **Hlasová komunikácia (ak multiplayer):** `N/A (Singleplayer) — ale lovci duchov majú krátke komické rádio-hlášky cez vysielačku ("Pozor, pohybuje sa mikrovlnka!", "Zase rozbil tlačiareň, šéf nás zabije!").`

### 4.3 UI / UX
- **Diegetické UI (súčasť sveta) vs. HUD:** `Minimálny HUD v duchu Ghostrunnera — žiadny neporiadok. Stav výdrže predmetu je viditeľný prasklinami/iskrením priamo na predmete; Slow-Mo energia ako tenký azúrový oblúk okolo zameriavača; v rohu beží živé počítadlo škody v $ a Combo-Rank (D → C → B → A → S → S++).`
- **Čitateľnosť na mobile (9:16 video orez):** `Všetky kľúčové prvky (zameriavač, prilepené predmety po okrajoch, 3D pop-upy škody, Kill-Cam) držať v strednej tretine obrazovky, aby každý gameplay klip vyzeral perfektne aj po oreze na TikTok/Shorts!`

---

## 5. Obsah, variabilita a progresia

### 5.1 Štruktúra obsahu — 5 vertikálnych sektorov & Znovuzrodenie na človeka
> *Agentúra B.O.O. rozdelila tvoju ľudskú dušu/telo na 5 častí a zavrela ich do vitrín na najvyšších podlažiach každého sektora. Každý sektor je **vertikálne 3-podlažné átrium**, kde už od prvej sekundy na prízemí vidíš vysoko nad sebou svetelný stĺp svojej vitríny!*
- **Sektory budovy & Získané časti tela (každá odomyká reálnu schopnosť!):**
  1. `Sektor 1: Open-Space Kancelária (3 podlažia)` *(stoličky, sklenené lávky/podlahy, kopírky, hasičáky, kuchynka — Mini-Boss: Manažér s UV štítom)* → **Získaš `RUKU` (Hmat):** Prízračná ruka v 1st-Person, dlhší magnetický dosah `[E]` a odrážanie laserov/projektilov (Parry)!
  2. `Sektor 2: Reštauračná Kuchyňa (3 podlažia)` *(mikrovlnky, panvice/kov, hriankovače, fritéza + voda — Mini-Boss: Pyro-Dezinfektor)* → **Získaš `NOHY` (Pohyb):** Ghostrunner Wall-Run a Double-Jump aj ako holý duch!
  3. `Sektor 3: Supermarket / Sklad (3 podlažia)` *(nákupné vozíky, palety, sóda, chladiaky — Mini-Boss: Skladník na vysokozdvižnom vozíku)* → **Získaš `HLAS` (Pľúca):** Polter-Scream akustická tlaková vlna, ktorá triešti sklá a odhadzuje lovcov!
  4. `Sektor 4: Posilňovňa & Spa (3 podlažia)` *(činky, bežiace pásy, voda, sauna — Mini-Boss: Duo Taser Sniper + Vysávač)* → **Získaš `OČI` (Zrak):** X-Ray v Slow-Mo (vidíš lovcov aj predmety cez steny) + 2× dlhší Slow-Mo!
  5. `Sektor 5: Penthouse / Strecha (Finálny 3-fázový Boss)` *(Generálny Riaditeľ B.O.O. v obrom Mech-Vysávači napájanom tvojím bijúcim srdcom!)* → **Získaš `SRDCE` (5/5 — Znova človek!)**
- **Virálny záverečný plot-twist (Ending Punchline):** `Keď na streche získaš srdce a znova sa staneš živým človekom uprostred trosiek, podíde k tebe Poisťovací Agent a odovzdá ti kompletnú Faktúru za škody ($450,000+) — lebo teraz, keď si znova legálny človek, za všetku tú deštrukciu právne zodpovedáš!`
- **Predmety / Schopnosti / Modifikátory:** `12–15 ikonických každodenných predmetov, 8–10 tajných "Zakázaných komb" (zapisovaných do Encyklopédie komb), 12–15 Rule-Breaker výťahových perkov`
- **Prekážky / Nepriatelia / AI správanie (Parodická agentúra lovcov duchov):**
  - `Vysávač (Sweeper):` Ťahá ľahké objekty a holého ducha k sebe → proti-hra: ťažký objekt alebo raketový náraz.
  - `Bariérnik (UV Priest):` Stavia svetelné bariéry, ktoré pália holého ducha → proti-hra: preraz v pevnom predmete.
  - `Lapač (Trapper):` Hádže podlahové pasce → proti-hra: skok/let alebo mu hoď predmet priamo do pasce.
  - `Taser Ostreľovač:` Zameriava červeným laserom a rozbije tvoj predmet na 1 ranu → proti-hra: drift, dym z hasičáku alebo odrazenie kovom.

### 5.2 Krivka obtiažnosti, Replayabilita & Endgame
- **Prečo si hráč povie "ešte jednu hru"?** `0,2s reštart, 10–15 min runy, zakaždým iné výťahové perky a snaha prekonať vlastný čas/škodu na Faktúre.`
- **Prečo sa vráti aj zajtra?** `Daily Seed veže (všetci hrajú rovnaký seed a porovnávajú čas + $ škody), dopĺňanie "Encyklopédie zakázaných komb" a honba za S++ bez smrti.`
- **Skill ceiling (čím je skúsený hráč výrazne lepší než nováčik?):** `Plynulé reťazenie mid-air slow-mo preskokov bez dotknutia zeme, cielené zliepanie komb za 0,5 sekundy v plnej rýchlosti a využívanie odrazov/recoilov predmetov (ako CS2/Ghostrunner pohyb).`

### 5.3 Endgame Architektúra (Anti-Repetitívna, nulové náklady na nové 3D mapy)
> *Po prvom porazení Finálneho Bossa na 5. poschodí sa hra nekončí nudným "+50% HP" režimom, ale odomkne 4 prepojené Endgame piliere:*
1. **Zmluvy chaosu (Hazard Contracts / Ascension — ako *Hades Heat*):** Fyzikálne mutátory, ktoré si zapneš pred runom a ktoré násobia tvoju Faktúru v $:
   - *Nízka gravitácia* (vzdušné súboje lietajúceho nábytku)
   - *Sklenená budova* (každý predmet vydrží len 1 náraz, ale má 2× rýchlosť — hardcore Ghostrunner mód)
   - *Podlaha je svätená voda* (čistý „floor is lava“ parkour po nábytku a vo vzduchu)
   - *Všetko je horľavé* (reťazové explózie po celej miestnosti)
   - *Elitná pohotovosť* (Mini-Bossovia sa miešajú naprieč poschodiami)
2. **Endless Overclock Loop (Suterén -1, -2, -3...):** Po zabití Finálneho Bossa sa môžeš rozhodnúť neukončiť run, ale **vrátiť sa výťahom do nekonečných cyklov** — necháš si všetky svoje nastackované Výťahové perky (totálne „rozbitie hry“ ako v *Megabonk / Balatro*), zatiaľ čo agentúra posiela dvoch Mini-Bossov naraz a násobí sa skóre v miliónoch dolárov.
3. **Encyklopédia zakázaných komb & Štýlové výzvy:** Zašifrovaný katalóg všetkých 10–12 skrytých komb (`??? + ???`) + šialené výzvy (*„Zabi Bossa len hriankovačmi“*, *„Prejdi Kanceláriu bez dotyku zeme“*), ktoré odomykajú kozmetické aury a efekty ducha.
4. **Daily Seed & Dual Speedrun Rebríček:** Každý deň rovnaká veža pre všetkých hráčov sveta s dvoma samostatnými rebríčkami — **Najrýchlejší čas** (Ghostrunner speedrun) a **Najvyššia Faktúra z poisťovne v $** (kreatívny chaos).

---

## 6. Sociálne prvky & Asynchrónna komunita (Singleplayer-First)

- **Typ interakcie:** `100 % Singleplayer hrateľnosť (nulové čakanie na hráčov) + ľahké asynchrónne prvky: Daily Seed veže, zdieľateľné Seed kódy a porovnávanie Faktúr z poisťovne (Čas + $ škody + Kill-Cam fotka).`
- **Úloha chaosu a "friendly fire":** `Exorcisti si vedia omylom ublížiť navzájom (napr. Taser Ostreľovač prestrelí nádrž Pyro-Dezinfektora alebo Vysávač vtiahne tvoju zapálenú mikrovlnku rovno medzi svojich kolegov!).`
- **Technická náročnosť sieťovania:** `Žiadny real-time multiplayer ani dedikované servery (šetrí mesiace práce!). Pre MVP stačia lokálne štatistiky + kopírovateľný Seed/Karta; pre Steam verziu jednoduché Steam Leaderboards.`

---

## 7. Uvedenie na trh & Growth stratégia

- **Hook pre devlogy / krátke videá (TikTok / Shorts / X / Reddit):**
  - `Formát 1 ("Don't try this at home"): "Pridal som do svojej hry reálnu fyziku kovu v mikrovlnke..." (15s ukážka komba + kill-cam).`
  - `Formát 2 ("Ghostrunner, ale si stolička"): Rýchly 12-sekundový strih prerazenia kancelárie s Phonk/DnB dropom a strihom do tichej výťahovej hudby.`
  - `Formát 3 ("Faktúra za škody"): "Urobil som škodu za $250,000 za 30 sekúnd pomocou hriankovača."`
- **Stratégia pre tvorcov obsahu (Streameri / YouTuberi):**
  - `Free Demo na itch.io a Steame (0 € bariéra na stiahnutie), 10–15 min run ideálny na jedno 20-minútové YouTube video ("Skúsil som najšialenejšie kombá v POLTERRUSH!"), zabudovaná Encyklopédia komb a Endless Loop ("$10,000,000 škoda!") motivujú tvorcov k opakovaným videám.`
- **Cenotvorba & monetizácia:** `Bezplatné Demo (Poschodie 1 + 2, 1 Mini-Boss, 4+ tajné kombá, Speedrun mód) → Plná hra na Steame za $4.99 – $6.99 (žiadne mikrotransakcie ani pay-to-win).`
- **Kľúčové komunitné momenty:** `Týždeň 4: Prvé TikTok/Shorts klipy + otvorený itch.io playtest → Týždeň 6–7: Steam stránka + Free Demo + rozoslanie kľúčov/linkov menším YouTuberom → Týždeň 8+: Steam Next Fest / Launch.`

---

## 8. Technický Stack, Plán výroby, Prototyp & Riziká (8-týždňový plán)

### 8.0 Technický Stack (Prečo Godot 4 + Jolt Physics)
- **Engine:** `Godot 4.3+ (s Jolt 3D Physics)` — nulové poplatky, 1-sekundové spúšťanie projektu (extrémna rýchlosť iterácie), čisté textové `.tscn` scény a **GDScript**, ktoré sa výborne generujú a debugujú s AI, plus AAA kvalita 3D fyziky cez Jolt.
- **3D Assety (rýchla produkcia):** `CSG / primitívne bloky pre M1 prototyp → bezplatné CC0 low-poly .glb balíčky (Kenney / KayKit / Quaternius / Poly Pizza) + jednoduché Blender úpravy pre M2–M4, všetko zjednotené naším jediným Cel-Shaded + Outline shaderom, takže hra vyzerá súdržne a štýlovo.`
- **Export:** `Natívny Windows build pre Steam & itch.io (+ voliteľný Linux/Web build).`

### 8.1 Test "Core Toy" (Týždeň 1–2)
> *Predtým než nakreslíme jediný finálny asset alebo menu: aká je najmenšia verzia hry (šedé/farebné bloky), pri ktorej sa tester zasmeje alebo povie "woah"?*
- **Čo MUSÍ byť v prototype:**
  - `[x]` `1 testovacia Kancelária s rozbitnými sklenenými stenami (cel-shaded/kontrastné bloky)`
  - `[x]` `Pohyb v 1st-Person + prepnutie do 3rd-Person (V) + pocit rýchlosti (FOV, speed-lines)`
  - `[x]` `RMB Slow-Mo Eject & hod starého predmetu do nového predmetu + 0,2s instant reštart (R)`
  - `[x]` `E Magnet Snap (prilepenie 2. predmetu) + prvých 6 predmetov (Stolička, Hasičák, Mikrovlnka, Kovový kôš, Hriankovač, Automat na vodu) a 3 Zakázané kombá`
  - `[x]` `2 typy lovcov duchov (Vysávač + Taser Ostreľovač, lietajúci ragdoll pri náraze) + 0,4s 3rd-Person Kill-Cam + procedurálne SFX (*DING!*) a adaptívna Synthwave/DnB hudba + Faktúra z poisťovne`
- **Čo VÔBEC NEPATRÍ do prototypu:**
  - `[ ]` `Hlavné menu, nastavenia, ukladanie, príbeh, všetkých 5 poschodí, finálne 3D modely, finálny boss`

### 8.2 Vývojové míľniky (Roadmap — ~2 mesiace)

| Fáza | Cieľ | Kritérium úspechu (Go / Kill test) | Odhadovaný čas |
| :--- | :--- | :--- | :--- |
| **M1: Core Toy Prototyp** | Overiť pohyb, slow-mo preskok, 4 predmety, 2 kombá, 1 nepriateľa a kill-cam v 1 kancelárii | Tester sa reálne zasmeje a nechce pustiť ovládanie ani po 10 minútach v jednej miestnosti | `Týždeň 1 – 2` |
| **M2: Vertical Slice & Viral Clip Test** | Dokončiť Poschodie 1 (Kancelária), 1. Mini-Bossa (UV štít), Faktúru z poisťovne, Polter-Overload a 3-vrstvovú hudbu | Nahrať 3–5 TikTok/Shorts klipov; organické reakcie a prví playtesteri na itch.io pýtajú viac poschodí | `Týždeň 3 – 4` |
| **M3: Veža & Obsah (Poschodia 2–4)** | Pridať Kuchyňu, Supermarket, Posilňovňu + ich Mini-Bossov, Prekliaty výťah (12+ perkov) a Encyklopédiu zakázaných komb | Kompletný 10-minútový Roguelike run je hrateľný od začiatku po 4. poschodie a každý run sa hrá inak | `Týždeň 5 – 6` |
| **M4: Finálny Boss, Polish & Demo/Launch** | Poschodie 5 (Strecha + 3-fázový Boss Mech-Vysávač), Daily Seed, optimalizácia FPS, Free Demo (itch.io/Steam) a príprava na Steam release | Stabilných 60+ FPS, nula game-breaking bugov, publikované hrateľné Demo a promo balík pre streamerov | `Týždeň 7 – 8` |

### 8.3 Register rizík

| Riziko | Pravdepodobnosť | Dopad | Ako ho overíme / znížime včas |
| :--- | :-: | :-: | :--- |
| **Fyzika 2 spojených predmetov sa zasekáva o rohy a dvere** | `Vysoká` | `Kritický` | `V M1 použiť jediný hladký zlúčený capsule/sphere collider pre pohyb hráča (nalepený predmet je vizuálny + má vlastný hitbox len na zásah nepriateľov) a široké priechody` |
| **V 1st-Person nie je jasné, aký predmet práve máš alebo čo si nalepil** | `Stredná` | `Vysoký` | `Nalepený predmet je vždy zobrazený ako štylizovaný FPS viewmodel na okraji obrazovky + okamžitý 3D popis pri snape + prepínač V do 3rd-Person` |
| **Chaos a rýchlosť zahltia hráča (nevie, odkiaľ prišiel zásah)** | `Stredná` | `Vysoký` | `Čisté kontrastné pozadie (SUPERHOT štýl), výrazné červené lasery pred výstrelom a 1,5s Slow-Mo pri zničení predmetu dávajú priestor na reakciu` |
| **Scope creep (príliš veľa predmetov/poschodí nestihneme za 2 mesiace)** | `Vysoká` | `Vysoký` | `Striktný limit MVP: 12–15 predmetov, 8–10 komb, 4 zdieľané Mini-Boss rigy + 1 veľký Boss. Najprv vydať Free Demo (Poschodia 1–2) a až podľa odozvy rozširovať` |
| **Kolízia názvu v SEO** | `Vyriešené` | `Nízky` | `Zvolený čistý, overený názov POLTERRUSH (žiadna kolízia na Steame ani itch.io; pôvodné "Grush" kolidovalo so zubnou kefkou)` |

---

## 9. Playtest & Iterácie Log

| Dátum | Verzia | Testeri | Čo fungovalo najlepšie (klip momenty) | Kde sa zasekli / nudili | Zmena pre ďalšiu iteráciu |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `2026-12-23` | `v0.1 (M1)` | `David` | `Základná hrateľnosť funguje a je hrateľná hneď po oprave zachytenia myši` | `Pravé tlačidlo (RMB) pôsobilo náhodne (žiadna vizuálna čiara, teleport za 1 snímku, mohlo vyhodiť holého ducha) + chýbala vizuálna jasnosť cieľa a atmosféra` | `v0.2: 2D Lock-On diamanty + 3D grapple línia + plynulý 0,13s zip-dash + bezpečné zrušenie RMB + červené ukazovatele nepriateľov + Mirror's Edge západ slnka/mrakodrapy/cel-rim shader/lietajúce papiere` |
| `2026-12-23` | `v0.3–v0.4` | `David` | `Vertikálne 3-podlažné átrium so žiariacou Vitrínou duše a získaním Prízračnej ruky (1/5 Človeka)` | `Chýbalo hlavné menu, rýchla nápoveda pred spustením a silnejšia grafika (odrazy, textúry, osvetlenie, detaily)` | `v0.4: Živé 3D Hlavné menu, Rýchla nápoveda pred štartom, Pauza [Esc] + Nastavenia (myš, hudba, SFX, grafika), SSR/SSIL/Volumetric Fog, ReflectionProbe, nový Hi-Fi Rush cel-light shader, svietiace okná mrakodrapov, koberce/zábradlia/plagáty B.O.O. a animovaní lovci` |
| `2026-12-23` | `v0.5 (Overhaul)` | `David` | `Menu a základná štruktúra fungujú; vygrilované požiadavky na veľký vizuálny overhaul a výťah` | `Hranaté kockové postavy/nábytok, príliš hektické tempo bez priestoru na kombá, potreba lietania, chýbajúci mini-bossovia a slabá procedurálna hudba` | `v0.5: 25 reálnych CC0 Kenney 3D .glb modelov (nábytok, kuchyňa, animované 3D postavy + blastery), reálna CC0 165 BPM Cyberpunk MP3 hudba, Neon-Noir nočný dážď a tmavé lesklé podlahy, obmedzené Lietanie ducha [Drž Space], 2 Mini-Bossovia (UV Štít + Pyro Šéfkuchár), Fyzický Prekliaty Výťah so Zrkadlom ľudskosti a 3 perkami, a Sektor 2: Neónová Kuchyňa s 3 novými kombami + NOHY (Wall-Run & Double-Jump)` |
| `2026-12-23` | `v0.6 (Cinema & Robots)` | `David` | `Koncepcia, atmosféra a vertikálna hrateľnosť sa zlepšujú` | `Smiešne chibi postavy, emoji vzhľad v UI/3D textoch, vizuálny bordel v miestnostiach, chabá scéna výťahu, a požiadavka na epický slow-mo kill-cam len pri poslednom nepriateľovi + schopnosť ovládnuť robota` | `v0.6: 0 emoji v celej hre (čisté Control × Ghostrunner UI), výmena chibi postáv za dospelých Quaternius Cyberpunk robotov a mechov (vybuchujú do plátov a iskier), 5s Enemy Robot Hijacking (plazmová streľba + autodeštrukcia), 21:9 Finale Slow-Mo Kill-Cam (len posledný nepriateľ / Mini-Boss) s prerazením panoramatických skiel mrakodrapu a Spider-Verse impact frame, luxusný sklenený výťah s rolujúcim nočným mestom a 1,85m ľudským hologramovým skenerom, rozšírenie na 19 hrateľných predmetov a 10 Zakázaných komb` |
| `2026-12-27` | `v0.7 (Clarity, Roguelike & Black Market)` | `David` | `Hudba, veľkí roboti, ohnivé výbuchy a 1st-person Hijack priezor sedia výborne` | `Chaos v HUD — nebolo hneď jasné čo robia schopnosti ani ako z gameplayu skladať kombá + rovnaké LMB na predmetoch a málo dôvodov na opakovaný run` | `v0.7: Čistý 3-slotový Action Dock ([LMB] | [E] COMBO RADAR | [Q] SUPERPOWER), automatické zlaté podsvietenie kompatibilných kombo predmetov v aréne + 3-krokový živý tutorial, unikátne LMB schopnosti predmetov (EMP Stun, Flashbang, Bass Yeet, Cryo, Bulldozer, Air Slam [C/Ctrl]), 12 náhodných Roguelike perkov vo výťahu, 6 náhodných Floor Mutátorov (vrátane Low Gravity, Blackout a VIP Golden Robota), a B.O.O. Black Market na nákup 3 [Q] superschopností (Hijack / Telekinesis Tornado / EMP Blackout) a 4 Aura skinov za doláre zo škôd` |
| `2026-12-27` | `v0.8 (The Debt Breach — Lore, Complex Map & Visual Overhaul)` | `David` | `Hra začína byť reálne hrateľná a baví` | `Vizuál stále pôsobil trochu „mid“, mapa chcela väčšiu komplexnosť, chýbal príbehový lore (dlh + únos), príliš dlhá vysvetlivka, nákupy chceli ísť priamo in-game, kombá viac zaslúžené a odomknutie častí tela malo mať väčší efekt` | `v0.8: 18s 3D in-engine Intro Cutscéna (byt v daždi → červený list o $1,000,000 dlhu → vpád B.O.O. robotov → prebudenie ako duch), 60×104m viac-miestnostný mrakodrap (Lobby s Black-Market Terminálom & Dlhovým Hologramom, sklenená Konferenčka, Serverovňa s animovanými LED rackmi, 2 sklenené Skybridges, Penthouse), AgX filmový tonemapping + mokrý mramor + brutalistický betón + volumetrické God-Ray kužele + lietajúci prach, 0,35s nabíjací zlatý Fuse [Drž E] pre zaslúžené kombá (+$1,500 + masívny výbuch), dramatický slow-mo efekt + kinetické vlny pri získaní častí tela, in-game nákupy cez [B] v Lobby aj vo Výťahu a ultra-krátka 4-riadková vysvetlivka` |
