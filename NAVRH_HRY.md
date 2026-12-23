# 🎮 Návrh hry (Viral Game Concept Canvas)

> **Stav dokumentu:** `v1.2 — Vertikálne 3-podlažné sektory + príbeh získavania 5 častí tela/duše + virálny twist s poisťovacím agentom`
> **Posledná aktualizácia:** `2026-12-23`
> **Autori konceptu:** `David` + AI Co-Designer

---

## 1. Základná identita hry

| Pole | Hodnota |
| :--- | :--- |
| **Pracovný názov** | `POLTERRUSH (SEO overené — čistý, bez kolízií na Steame aj itch.io; voliteľný podtitul: "Uninsured")` |
| **Elevator Pitch (1 veta)** | `Hyper-rýchla 3D akcia v štýle Ghostrunnera, kde ti agentúra lovcov duchov rozsekala dušu na 5 častí a zavrela ich do vitrín na najvyšších podlažiach mrakodrapu — posadáš a zliepaš každodenné predmety, prerážaš vertikálne 3-podlažné átriá a skladáš sa späť na človeka.` |
| **Žáner / Subžáner** | `High-Speed 3D Physics Action / Poltergeist Roguelike Flow-Runner (Singleplayer)` |
| **Referencie ("X meets Y, ale s Z")** | `Ghostrunner (rýchlosť, hudba, flow, 1-hit slow-mo) meets Prop Hunt / Katamari (absurdné každodenné predmety a fyzika) v štýle SUPERHOT × Hi-Fi Rush, s reálnym zliepaním vecí za jazdy a nulovou repetitívnosťou` |
| **Cieľová platforma** | `PC — najprv Free Demo na itch.io & Steam Demo, následne plná verzia na Steam (export z Godot 4)` |
| **Počet hráčov** | `Singleplayer (nulová závislosť od počtu hráčov, okamžité spustenie; voliteľne asynchrónne prvky ako seedy/rebríčky)` |
| **Dĺžka jednej session / runu** | `10–15 minút (Roguelike veža zložená z krátkych 30–60s intenzívnych poschodí + Speedrun / Seeded režim)` |

---

## 2. Hráčska fantázia a emócie

- **Hlavná fantázia (Kým sa hráč cíti byť?):**
  - `Okradnutý duch s akčným štýlom Ghostrunnera, ktorý sa na kancelárskej stoličke poháňanej hasičákom prebíja hore cez 3-podlažné mrakodrapové átriá, aby rozbil zapečatenú vitrínu na vrchole, získal späť kusy vlastnej ľudskosti (Ruka → Nohy → Hlas → Oči → Srdce) — a na samom konci ako znovuzrodený človek dostal do rúk Faktúru za škody $450,000.`
- **3 dominantné emócie počas hrania:**
  1. `Adrenalínový flow a pocit absolútneho „badass“ štýlu v rýchlom tempe`
  2. `Panický smiech z absurdného kontrastu (vážna akčná hudba + lietajúci hriankovač)`
  3. `Kreatívna eufória z improvizácie („počkaj, to som fakt prežil takto?!“)`
- **"Aha!" moment (čo hráč zažije v prvých 60 sekundách):**
  - `Prvé rozbehnutie sa na stoličke → prichytenie hasiaceho prístroja za jazdy → prerazenie sklenenej steny → slow-mo zásah nepriateľa a okamžitý preskok do ďalšieho predmetu v lete.`

---

## 3. Virálny motor (Prečo táto hra vybuchne?)

### 3.1 5-sekundový vizuálny hook (Scroll-Stopper)
> *Ak niekto scrolluje TikTok / Reels / Shorts bez zvuku, prečo zastaví prst práve na tomto klipe?*
- `Prvá osoba (Ghostrunner rýchlosť) s nalepeným hasičákom a iskriacou mikrovlnkou po bokoch obrazovky → prerazenie sklenenej steny → prepnutie do 0,4s 3rd-person slow-mo kill-cam, kde hriankovač zmetie taktického exorcistu za masívnej deštrukcie nábytku.`

### 3.2 "Clippable Moments" (Čo ľudia budú strihať a zdieľať?)
- **Moment 1 (Fail / Chaos):** `Stolička sa rozletí o stĺp, hráč letí vzduchom ako holý duch priamo do vysávača exorcistu a v poslednej milisekunde sa zachytí o stropný ventilátor.`
- **Moment 2 (Clutch / Zázračná záchrana):** `Vyskočenie z rozbitého predmetu vo vzduchu v slow-mo, prilepenie kovovej panvice na letiacu mikrovlnku a zničenie 4 exorcistov jedným plazmovým výbuchom.`
- **Moment 3 (Zrada / Sociálny konflikt / WTF twist):** `Objavovanie tajných "zakázaných" kombo reakcií z reálneho života (kov + mikrovlnka, hriankovač + automat na vodu) + šialená Faktúra z poisťovne na konci runu.`

### 3.3 Sociálny & komunitný spúšťač (Prečo to pošlú kamarátovi?)
- `[ ] "Toto MUSÍME zahrať spolu dnes večer"` *(Co-op / Party efekt)*
- `[x] "Prekonaj toto moje skóre / môj build"` *(Speedrun čas, Daily Seed & výška škody v $ na faktúre)*
- `[x] "Pozri, akú šialenú vec som vytvoril / čo sa mi stalo"` *(Kill-Cam fotka + Faktúra z poisťovne + objavovanie tajných fyzikálnych komb)*
- `[x] "Nechápem, ako som toto prehral, skús to ty"` *(Chaotické 1-hit faily v slow-mo)*
- **Konkrétny mechanizmus zdieľania:** `End-of-run "Faktúra z poisťovne & CCTV správa" (Čas, celková škoda v $, najabsurdnejší kill, Rank S++ a automaticky zachytená fotka najlepšieho slow-mo zásahu) + zdieľateľný Seed veže.`

### 3.4 Unikátny twist (USP — prečo nejde len o klon?)
- `Spojenie Ghostrunner flow a 1st/3rd person akcie s reálnym "Don't try this at home" spájaním každodenných predmetov, ktoré fyzicky aj chemicky reagujú (kov+mikrovlnka, hriankovač+voda) proti parodickej agentúre lovcov duchov.`

---

## 4. Jadrová slučka (Core Loop — 30 sekúnd)

```text
[1. Cieľ / Impulz] ──▶ [2. Akcia / Rozhodnutie] ──▶ [3. Reakcia / Chaos / Riziko] ──▶ [4. Odmena alebo Eskalácia]
        ▲                                                                                       │
        └───────────────────────────── Opakuj s vyššou stávkou ─────────────────────────────────┘
```

- **Krok 1 (Impulz & Posadnutie):** `Vletíš do miestnosti v 1st-Person, posadneš prvý predmet (stolička / vozík / mikrovlnka) a naberieš Ghostrunner rýchlosť.`
- **Krok 2 (Fúzia za jazdy):** `Za letu magneticky prilepíš (E) druhý predmet a spustíš "Zakázané kombo" (napr. stolička + hasičák = Turbo Drift, mikrovlnka + kov = Plazmová bomba).`
- **Krok 3 (Akcia, Slow-Mo Eject & Riziko):** `LMB odpáli efekt predmetu / komba; RMB spustí 1,5s Slow-Mo preskok do ďalšieho predmetu, pričom starý predmet letí zotrvačnosťou na lovca duchov (0,4s 3rd-Person Kill-Cam!). Zničenie predmetu ťa vyhodí do vzduchu — ako holý duch si 1-hit.`
- **Krok 4 (Eskalácia, Časť duše & Výťah):** `Na najvyššom 3. podlaží sektora rozbiješ zapečatenú vitrínu a získaš späť 1 z 5 častí svojho tela/duše (odomyká permanentnú schopnosť ako Wall-Run, Parry alebo X-Ray!), nastúpiš do Prekliateho výťahu po Rule-Breaker perk a stúpaš do ďalšieho sektora až na strechu.`

---

## 5. Cieľová skupina a distribúcia

- **Primárny hráč:** `Fanúšikovia rýchlej skillovej akcie a indie chaosu (Ghostrunner, Ultrakill, Megabonk, Neon White, Hotline Miami, Getting Over It) — hráči, ktorých nudí grind a chcú okamžitý adrenalín + kreativitu.`
- **Primárny divák (Twitch / YouTube / TikTok):** `Publikum TikTok/Shorts klipov, speedrun komunity a variety streamerov (hľadajúce 15-minútové vysoko-energetické hry plné failov, smiechu a šialených komb).`
- **Biznis model:** `Bezplatné Demo (itch.io + Steam Demo / Next Fest) → Plná verzia na Steam za impulzívnu virálnu cenu ($4.99 – $6.99).`
- **Kde sa hra prvýkrát ukáže svetu:** `15-sekundové TikTok / YouTube Shorts klipy už z Míľnika 2 (Týždeň 3–4) → itch.io Free Demo pre prvých testerov a menších YouTuberov → Steam Demo + Steam Next Fest → Full Launch.`

---

## 6. Realita a rozsah (Reality Check)

| Parameter | Nastavenie |
| :--- | :--- |
| **Veľkosť tímu a roly** | `Sólo dev + AI asistencia (kód, dizajn, pomoc s assetmi)` |
| **Skúsenosti & silné stránky** | `Skúsenosti s webom a jednoduchšou hrou v Godote cez AI` |
| **Preferovaný engine / technológia** | `Godot 4 (GDScript + Jolt 3D Physics — najlepšia voľba pre 3D fyziku, rýchlu iteráciu a vývoj s AI)` |
| **Časový rozpočet na prvý hrateľný prototyp** | `1–2 týždne (Core Toy test)` |
| **Časový rozpočet na vydanie (MVP)** | `~2 mesiace (flexibilné, ale mierime na ostrý, dokončiteľný scope)` |
| **Najväčšie obmedzenie** | `Nulová bezduchá repetitívnosť („robiť to isté dokola jak blbec“); hra musí udržať pozornosť aj hráča, ktorého väčšina hier rýchlo omrzí` |

---

## 7. Parkovisko nápadov (Brainstorming Log)

| # | Zdroj (Ty / AI / Mix) | Nápad / Twist | Virálny potenciál (1–5) | Realizovateľnosť (1–5) | Verdikt |
| :-: | :--- | :--- | :-: | :-: | :--- |
| 1 | `Mix (Spore × Jump King)` | *Mutant Climb (starší zárodok)* — fyzikálna zmena pohybu novými dielmi | `5` | `4` | `Transformované → A/B/C` |
| 2 | `Mix (Spore × Megabonk)` | *SporeBonk (starší zárodok)* — lepenie dielov v boji | `5` | `4` | `Odložené (príliš Spore-mutant)` |
| 3 | `Mix (CS2 × Jump King)` | *Kickback* — pohyb len spätným rázom | `4` | `5` | `Odložené (menej customizácie)` |
| 4 | `AI + Anti-Repetition` | *Host Hopper (starší zárodok)* — nútené preskakovanie tiel + prenos 1 vlastnosti | `4` | `4` | `Transformované → A/B` |
| 5 | `Mix (#1 + #4 + Sci-Fi)` | **A) Scrap Core (Junkjacker):** AI jadro preskakuje medzi prehrievajúcimi sa strojmi v mega-továrni, lepí na ne šrot a pri slow-mo katapulte prenáša 1 obľúbený diel na ďalší stroj | `5` | `4` | `Odložené (zvíťazilo B+)` |
| 6 | `Mix (David + AI)` | **B+) POLTERRUSH (Poltergeist × Ghostrunner):** Hyper-rýchla 3D akcia v absurdnom každodennom svete — posadáš objekty (1st/3rd person), za jazdy na ne lepíš Zakázané kombá, ničíš lovcov duchov v slow-mo kill-cam do Synthwave/DnB/Phonk hudby a spúšťaš Polter-Overload | `5` | `5` | `✅ FINÁLNY KONCEPT` |
| 7 | `Mix (#1 + Spore Freedom)` | **C) Overengineered:** Rýchly 3D editor vlastného stroja/bábky do deštruktívnej prekážkovej dráhy s bossmi, kde ti pasce trhajú diely za jazdy a každá etapa mení fyzikálne zákony | `5` | `4` | `Odložené (zvíťazilo B+)` |
