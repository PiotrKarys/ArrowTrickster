# Audyt opisów i tooltipów, 2026-12-11

Audyt zrobił agent Opus (tylko odczyt). Zapis i wdrożenie: główna sesja.

**Typy poprawek**
- **R** (redakcyjna albo zgodność z kodem): wdrażana od razu na `update/nowe-doty`.
- **D** (zmienia sens albo nazwę): wdrażana według rekomendacji na `nocne/rekomendacje` albo tylko opisana do decyzji.

**Wyniki zbiorcze**
- Liczby w opisach zgadzają się z `balans.json`, z dwoma wyjątkami: Mistrzostwo trików I (pozycja 1) i Wielki finał (pozycja 4).
- Kości w tooltipach są aktualne: Porażenie k6, Korozja 1/1/2/2/3 k4.
- Karta postaci jest aktualna: Oklaski z Kurtyną, wybory B na 3 i 9, FastHands na 6.
- Terminy PL są zgodne z vanillą. Wyjątki: „prędkość ruchu” (w vanilli „szybkość ruchu”) oraz „lekko/mocno osłonięty” (w vanilli „ograniczona widoczność” / „brak widoczności”).

## Poprawki loca

| # | Uchwyt | Gdzie | Zmiana (EN / PL) | Powód | Typ |
|---|---|---|---|---|---|
| 1 | `h5c8a2f17` | AT_Mastery_I | „Once per combat.” → „Once per turn.” / „Raz na walkę.” → „Raz na turę.”; `Tooltip="AT_Aimed_II"` → `"AT_Aimed"` | `AT_Sleight` ma `OncePerTurn` (`Spell_Shout.txt:13`) | R |
| 2 | `h62496e16` | AT_Mastery_II | `Tooltip="AT_Sleight"` → `"AT_Sleight_II"` | ranga | R |
| 3 | `hf10e01c3` | AT_Mastery_III | Tooltipy → `AT_Aimed_III`, `AT_Sleight_III`; „Movement Speed” → „movement speed”; PL „prędkość” → „szybkość” | ranga, termin vanilli | R |
| 4 | `h0f36dc58` | AT_GrandFinale | Bis: darmowy Prestiż tylko na wroga w zasięgu, który jest gotowy do detonacji (LSTag `AT_DETONABLE`); z takich wybierany ten z największą liczbą twoich efektów; bez takiego celu nic się nie dzieje. Fragmenty `FINALE_*` zostają | kod po decyzji 2026-12-11 | R |
| 5 | `he9930d28` | AT_Detonator | „next to” → „behind” / „obok celu” → „za plecy celu” | Lua `behind`; dopiero po teście w grze | R po teście |
| 6 | `h9f8b375f` | AT_AIMED_SLOWED | „Movement Speed” → „Movement speed” / „Prędkość ruchu” → „Szybkość ruchu” | termin | R |
| 7 | `hafb5c594` | AT_Aimed_III | jw. | termin | R |
| 8 | `hf1341466` | AT_SENTINEL_SPENT | PL „Odwrócenie uwagi wyczerpane” → „Odwrócenie uwagi: wyczerpane” | spójność | R |
| 9 | `h34d1e136` | AT_SHOCK_DISADV | EN „Shocked: Disadvantage” / PL „Porażenie: utrudnienie” | spójność nazw | R |
| 10 | `h7c3daa18` | podsumowanie tury | PL „wydane Triki” → „wydane triki” | mała litera w PL | R |
| 11 | `h8f0778e3` | AT_ShadowArcher | PL „lekko lub mocno osłonięty” → „w ograniczonej widoczności lub bez widoczności” | nazwy statusów vanilli (`polish.xml:126551`, `:99264`) | R |
| 12 | `hf16ae4ba` | AT_IN_SHADOW | PL „Osłonięcie.” → „Ograniczona widoczność lub brak widoczności.” | jw. | R |
| 13 | `hfdb6380e` | AT_Piercing_Base | EN „must succeed a” → „must succeed on a”; PL „i Atut i mogą dostać” → „oraz Atut i mogą otrzymać” | gramatyka | R |
| 14 | `h1435c733` | AT_Volley | „on a 3m area” → „in a 3m radius” / „obszar 3 m” → „obszar o promieniu 3 m”; zmienić wiązanie w `balans_loca.json` (ok. :448) | promień | R |
| 15 | `h4cdef715` | AT_Volley_Shock | „Once per target.” → „The saving throw is made once per target.” / „Raz na cel.” → „Rzut obronny wykonuje się raz na cel.” | jasność | R |
| 16 | `h3943803d` | AT_ACE_MARK | owinąć „Advantage” i „Opportunity Attacks” w LSTag (wzór `h25c7c972`) | spójność | R |
| 17 | `h5f1aa1f5` | AT_SLEIGHT_CHEER | „Quick Hands” / „Zręczne dłonie” → „Shuffle: Cheer” / „Przetasowanie: doping” | myli się z FastHands („Szybkie dłonie”) | D |
| 18 | `h5b400f44`, `hbfa298a6` | opisy biegłości (ProgressionDescriptions) | „Bow/Crossbow Proficiency” przy krótkich łukach / lekkich kuszach: usunąć albo nazwać dokładnie | mieszanka z opisami vanilli | D |
| 19 | statusy Rytmu | Rytm 1/2/3/4+ vs napisy II/III/IV! | bez zmian (prawdopodobnie celowe) | — | D |

## Generator i staty
- **G1:** `tools/gen_registry.py` ok. :537 (Atut, PL): „negatywnych efektów” → „efektów” (R).
- **G2:** `tools/gen_registry.py` ok. :545 (Oklaski, PL): „z twoim negatywnym efektem” → „z jednym z twoich efektów” (R).
- **G3:** wiązania w `balans_loca.json` dla liczb wpisanych cyfrą: CUP_ADD_TURNS „na 1 turę”, „do 2 kolejnych strzał”, „do 5 celów”. Opcjonalne (R).
- **G4:** `Distance(18)` i `DarkvisionRangeMin(18)` w `Passive.txt` przenieść do klucza balansu. Opcjonalne (R).
- **G5:** przy każdej zmianie podbić `version` w EN/PL oraz `;N` w odwołaniach.

## Bez uwag
- Wszystkie statusy DoT I–V, Zguba, Okaleczenie.
- Tempo, Pula trików, Owacja, Kurtyna, Mistrz ceremonii.
- Odwrócenie uwagi, Wyparowanie, Mignięcie, Ukłon, Rytm, Wielki pokaz, Przetasowanie.
- Odskok, Sokole oko, napisy rzutu triku.
