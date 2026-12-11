# Zasady architektury i pułapki silnika (stan 2026-12-10)

Ścieżki względem korzenia repo. `M` = `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua`.
Obowiązujące decyzje: `decyzje_i_zmiany.md`; pełna historia: `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`.

## Zasady (obowiązujące)
- **Data + BG3SE (Lua)**, SE ≥ v33 (`RequiredVersion`), bez fallbacku. Dane = UI, koszty, blokady, progresja, staty, loca; Lua = warunki, liczniki, zwroty, k20, „mój debuff” i Atut/Moc (D8).
- **Prefiks `AT_`** w statach, statusach, zasobach, komendach (`at_*`), stanie (`AT_State`) i logach (`[AT]`); każdy nowy obiekt = nowe UUID w `uuid_registry.md`.
- **Staty tylko w `tools/stats_src/*.txt`**; `tools/gen_registry.py` generuje `Public/.../Stats/Generated/Data/*.txt`.
- **Rejestr `tools/at_registry.json`** = jedno źródło spelli, pasywek, statusów i list; listy SpellId tylko makrami `{{SPELLID_OR:LISTA}}` / `{{NAMES:LISTA}}`.
- **Pliki generowane (nie edytować):** `M/Core/Registry.lua`, `M/Core/ProgressionData.lua`, `M/Core/BuildInfo.lua`, staty w `Public/`; liczby balansu w `Progressions.lsx`, `ProgressionDescriptions.lsx`, `ClassDescriptions.lsx`, `Levelmaps/LevelMapValues.lsx` i w powiązanych opisach loca nadpisuje `gen_registry.py` (tabela niżej).
- **Jedna mechanika w jednym miejscu:** plik `M/Mechanics/*.lua` ma w 1. linii `-- OWNS: <mechanika>`, a `tools/check_mod.py` ma wykrywacz w `OWNS_DATA`. Wyjątek: `ShadowArcher.lua` (logika w danych) na liście `LUA_NO_OWNS` (`tools/check_mod.py:472`).
- **Lua:** bez globali, stan w ModVars `AT_State` (klucze płaskie), zero `Osi.*` przy ładowaniu pliku, listenery silnika tylko w `M/Core/Events.lua`, niepewne API = `-- VERIFY:`. Każde pole stanu tury musi być w `M.FIELDS` (test `ST.TURN.FIELDS_PERSIST`).
- **Bez wpisów DEPRECATED**, `at_sync` tylko suchy przebieg (D7). Build wydaniowy usuwa testy i most.
- **Komentarze `//` w `tools/stats_src/` są kopiowane 1:1 do `Public/.../Stats/Generated/Data/`** (`tools/gen_registry.py`, `gen_stats`); zmiana samego komentarza bez regeneracji = `DIFF` w `gen_registry --check`, czyli FAIL `check_mod` (10b). Po zmianie komentarza zawsze `python -I tools/gen_registry.py`.

## Balans: jedno źródło liczb (od 2026-12-10)
Instrukcja zmiany wartości: `tools/BALANS_README.md`.
- **Każda liczba rozgrywki** (koszty w Trikach, dopłaty, progi k20, kubek, zasięgi, promienie, kości, czasy, zwroty, HP, LevelMapy) jest w `tools/balans.json` (`wartosci`).
- **Staty:** tylko makra w liniach `data`: `{{VAL:KLUCZ}}`, `{{IDX:LISTA:N}}` (element od 1), `{{SUM:LISTA:N}}` (suma pierwszych N), `{{COST:SPELL}}` (pole `koszt` z rejestru). Pole `koszt` w `at_registry.json` też używa `{{VAL:COST_*}}`.
- **Lua:** stałe balansu tylko z `R.balance.KLUCZ` przy ładowaniu modułu (`M.X = R.balance.X`). Liczba techniczna = komentarz `-- TECH: powód` w tej samej linii; nazwy `*_MS`, `*_SEC` są zwolnione.
- **Testy offline:** oczekiwania z `R.balance`, bez liczb na sztywno.
- **Scenariusze tur offline (2026-12-10):** `tools/offline/run_scenarios.py` uruchamia `tools/offline/scenariusze/*.lua` na atrapie przez silnik `tools/offline/scen.lua`. Kroki wywołują prawdziwe zdarzenia moda. Koszt bierze się z rejestru i dopłaty Szybkich sztuczek, zwroty ze statusów `RestoreResource` i zmian z Lua, obrażenia to średnia z kości (bez krytyków, odporności i trafień). Wynik: tabela i asercje `S.expect`; FAIL albo nieznane `Osi.*` = kod 1. Ograniczenia: rzutów k20 nie ma (debuffy podaje scenariusz), wybory poziomów trzeba włączyć w `S.setup{passives_on = …}`.
- **Przełączniki diagnostyki w Lua:** `M.TRACE*`, `M.DIAG*`, `M.LOG*` nie mogą być `= true` (reguła `check_mod`); domyślnie `Log.Enabled()`, więc wydanie je wyłącza.
- **Statusy z wartością w nazwie** (`AT_QUICK_COST_N`, `AT_QUICK_SHADOW_N`, `AT_SENTINEL_NEXT_N`, `AT_DETO_D10_n`, `AT_STEP_SHADOW_1`) pisze się ręcznie w `Status_BOOST.txt`; `check_mod` pilnuje zgodności z balansem.
- **Loca i dokumenty:** fragmenty tekstu z liczbami są powiązane z kluczami w `tools/balans_loca.json` (`powiazania` = loca, `dokumenty` = pliki `.md`). Po zmianie wartości `check_mod` podaje brakujący fragment; tekst poprawia się ręcznie.
- **Pominięte celowo** (decyzja autora 9): krytyk 19/20, KP awaryjne 13, `TURNS_UNREAD`, okna czasowe w ms.

## Opisy zdolności i statusów (decyzja autora 2026-12-11, PL i EN)
- **Treść (opcja 1A):** `Description` opisuje tylko bazowy efekt zdolności, jak w vanilli. Interakcje z mechanikami moda (Szybkie sztuczki, Ukłon, Gwóźdź, Prestiż, Tarcza/Kurtyna, Teleport, Rytm) wynikają z opisu statusu lub pasywki podpiętej tagiem `<LSTag Type="Status|Passive" Tooltip="...">`. `ExtraDescription` tylko dla wyjątków, których nie da się wywnioskować z opisu tej pasywki lub statusu (jedno stałe zdanie).
- **Bez dublowania karty:** liczb, kości obrażeń, wzorów i ST, które gra pokazuje sama (`TooltipDamageList`, `TooltipAttackSave`, `TooltipStatusApply`, nagłówek obrażeń), nie wpisujemy do tekstu. Liczba w tekście tylko przez `DescriptionParams`/`[N]` i ze wskazaniem źródła („równe modyfikatorowi Charyzmy: [1]”).
- **Stats i loca razem (opcja 2A):** zmiana opisu zawsze z przeglądem pól `Tooltip*` i `DescriptionParams` w `tools/stats_src` tego samego wpisu (np. usunięcie liczby z tekstu = usunięcie zbędnego `DescriptionParams`, brak obrażeń na karcie = uzupełnienie `TooltipDamageList`). PL i EN zawsze równolegle, wersja uchwytu +1 i odwołania `;N` (pilnuje `check_mod`), liczby z balansu przez `tools/balans_loca.json`.

## Generatory: co z czego powstaje
| Źródło | Generator | Wynik (nie edytować ręcznie) |
|---|---|---|
| `tools/stats_src/*.txt` + `at_registry.json` + `balans.json` | `gen_registry.py` | `Public/…/Stats/Generated/Data/*.txt` |
| `at_registry.json` + `balans.json` | `gen_registry.py` | `M/Core/Registry.lua` (listy, spelle, `balance`) |
| `balans.json` (`TRICKS_PER_LEVEL`, HP, `*_BY_LEVEL`) | `gen_registry.py` | liczby w `Progressions.lsx`, `ProgressionDescriptions.lsx`, `ClassDescriptions.lsx`, `Levelmaps/LevelMapValues.lsx`, opisy puli w loca EN/PL |
| `Progressions.lsx` + `Lists/SpellLists.lsx` | `gen_progression_lua.py` | `M/Core/ProgressionData.lua` |
| wersja (repo, stała `build = "dev"`), czas buildu (tylko kopia w paku: `--stamp --out`) | `gen_buildinfo.py` (`build.ps1`; `--check` w `check_mod`) | `M/Core/BuildInfo.lua` |
| `art/icons/*.png` | `png_to_skill_icons.py`, `gen_gui_metadata.py` (`build.ps1`) | atlas DDS i lsx ikon (DDS w `.gitignore`) |

## Sekcje `tools/check_mod.py`
| Sekcja | Co sprawdza |
|---|---|
| 1 | lokalizacja: każdy uchwyt w EN i PL, ta sama `version` |
| 2 | `SpellId`, G7, próby `AT_Probe_*` poza progresją i listami |
| 3 | ikony (atlas, nazwy) |
| 4 | UUID: każde UUID z lsx i `Constants.lua` w `uuid_registry.md` |
| 5 | „mój debuff” tylko w Lua (D8) |
| 6–8 | prefiksy `AT_`, duplikaty, referencje `AT_*` |
| 10 | BG3SE (Lua): `-- OWNS:`, zakazane API, most, `gen_progression_lua --check` (P8) |
| 10a | mechaniki klasy 1–20 (spójność danych z Lua); w tym Ukłon: spell z `grupa_showmana`, kosztem w Trikach i bez `bez_uklonu` (też warianty, `koszt_wariantow`) musi być na liście TRICKS, a koszt większy niż max `koszt_trikow` listy TRICKS = FAIL „koszt N wypadnie z Ukłonu; dodaj N do koszt_trikow listy TRICKS” |
| 10b | dane = źródło + rejestr (`gen_registry --check`) |
| 10c | obrażenia skilli tylko makrem `{{VAL:}}` |
| 10d | balans w jednym pliku: nieużywane/nieznane klucze, liczby w Lua i `stats_src`, statusy z wartością w nazwie, loca i dokumenty z `balans_loca.json` |
| 11 / 11b / 11c | UUID efektów (MEI), RootTemplates, pola całkowite (`ConstantInt`) |

## Checklista nowego skilla
Rejestr (`tools/at_registry.json`, koszt makrem `{{VAL:COST_*}}`) → staty w `tools/stats_src/` (koszt i blokada w danych, listy i liczby makrami, bez „mój debuff”/Atutu) → nowe liczby w `tools/balans.json` → Lua z `-- OWNS:` + wykrywacz w `check_mod.py` + komenda `at_*` na białej liście mostu → loca EN i PL (ta sama `version`, terminy PL z gry; fragmenty z liczbami do `tools/balans_loca.json`) → UUID w `uuid_registry.md` → progresja przez `AddSpells` w `Selectors` (bez rang) → wzorzec potwierdzony plik:linia w vanilli/BG3Reference → ikona `art/icons/AT_Icon_<Nazwa>.png` (min. 1024) → test w `M/Tests/Cases/` (oczekiwania z `R.balance`) + `check_mod` PASS + offline static PASS.

## Narzędzia — rzeczywiste flagi (stan 2026-12-10)
| Narzędzie | Flagi |
|---|---|
| `tools/gen_registry.py` | `--quiet`, `--check` (diff bez zapisu, kod 1) |
| `tools/gen_progression_lua.py` | `--quiet`, `--check` (diff bez zapisu, kod 1; P8) |
| `tools/gen_buildinfo.py` | `--quiet`, `--release`, `--out <plik>` |
| `tools/check_mod.py` | tylko `--rebuild-icon-cache`; sam woła `gen_registry.py --check --quiet` (10b) i `gen_progression_lua.py --check --quiet` (10, P8) |
| `tools/offline/run_tests.py` | `static` / `state`, `--level N` (domyślnie 20), `--filter X`, `--exec plik.lua`, `--save` / `--baseline plik.json` (nowe FAIL względem bazy = błąd); uruchamiać z `python -P` (wymaga `lupa`) |
| `tools/bridge.py` | `status`, `send <cmd> [arg...]`, `--timeout S`, `--safe`, `--json` |
| `build.ps1` | ikony → generatory z `--quiet` (zapis) → `check_mod.py` jako bramka → pak; `-Release <wersja>` |

## Pułapki silnika BG3 (potwierdzone, nie powtarzać)
**Staty i dziedziczenie**
- Ten sam spell w dwóch `UnlockSpellVariant` jednego pola = crash przy ładowaniu (reguła `check_mod`).
- Wartość `data` ≥ ~4096 znaków zawiesza ładowanie; limit moda 4000 (WARN), znak spoza ASCII = FAIL.
- `using` tylko na wpis z tego samego pliku i leżący **wyżej**; `using` nie przenosi `UseCosts` na kontener (koszt wpisz wprost, też `DualWieldingUseCosts`).
- Pole `Base` i inne pola int to `ConstantInt` ("2.5" → 2); `check_mod` 11c = FAIL.
- Ujemny `ModifyUseCosts(Add,…)` nie działa — zniżka przez `Replace`. Dwa warianty kosztu na jednym spellu się nie łączą (osobne statusy).
- `MinimumRollResult` z typem rzutu ataku podejrzany o crash przy wczytaniu save'a (nieużywany).
- Spell w ziemię (GROUND): `Character()` w `TargetConditions` wymusza postać; używaj `not Self() and not Ally() and not Item() and not Dead()`.
- Typ `Teleportation` zawsze przenosi — rzutu obronnego wroga przed teleportem nie da się zrobić w danych.

**Statusy**
- Statusy pomocnicze z `DisableCombatlog` (inaczej pusty wpis w dzienniku); znaczniki też `DisableOverhead;DisablePortraitIndicator;IgnoreResting`.
- `IF(HasStatus(..))` w `Boosts` statusu liczy się tylko przy nałożeniu — po zmianie warunku nałóż status ponownie.
- Statusy-napisy z czasem 0 znikają od razu (używaj 6 s); napisy z jednej klatki się scalają (odstęp ~350 ms, `STAGGER_MS`).
- Dwa statusy `DealDamage` z tej samej klatki się nie sumują; `DealDamage(MainRangedWeapon,…)` nałożony z Lua bierze broń strzelca.
- Silnik bierze większe temp HP; vanillowe `FALSE_LIFE` nadpisuje Tarczę (Tarcza zapisuje komponent `health`).

**Przerwania i Osiris**
- Przerwania nie pytają niewidzialnej postaci bez `InterruptWhileInvisible`.
- Reakcja na obrażenia od wroga: `InterruptContext OnPreDamage` (brak kontekstu „po obrażeniach”).
- `Osi.UseSpell` omija koszt, akcję i cooldown w walce. `Osi.PlayAnimation` bierze zasób animacji, nie `SpellAnimation`.
- `Osi.RemoveSpell` na spellu z `AddSpells` nie trzyma. `Ext.Require` działa tylko przy ładowaniu pliku.
- SE v33 zwraca pola funktorów jako `Array<stats::FunctorGroup>` — testy runtime N/A, pola sprawdza `check_mod`.

**Progresja i ekran awansu**
- Ramkę „Akcje” rysuje tylko `AddSpells` albo widoczna pasywka z `UnlockSpell`; ukryty nośnik jej nie pokaże.
- `PassivePrototype` ukrywa wpis w panelu awansu; `IsHidden` wygrywa z `ForceShowInCC`.
- `PassivesRemoved` na wyższym poziomie zdejmuje pasywkę (i jej `UnlockSpell`) także na istniejącym save'ie — mechanizm Mistrzostwa trików.
- Pierwsza grupa ekwipunku startowego przepada (krótki łuk ×2 w `Equipment.txt`).
- Lokalizacja tylko jako `english.xml`/`polish.xml` (format `.loca` nie był przyjmowany).

## Wzorce danych (do ponownego użycia)
- Przełącznik: pasywka `IsToggled;ToggledDefaultAddToHotbar;Highlighted` + własny `ToggleGroup`, bez MetaMagic; `ToggleOn/OffFunctors` nakłada status-znacznik.
- Łańcuch skoków (Seria): wzorzec DA (`ProjectileCount "4"`, `IgnorePreviouslyPickedEntities`, `WeaponTypes "None"`, bez `IsAttack`).
- Efekty z DA kopiowane jako MEI z nowymi UUID (`check_mod` reguła 11).
- Bonus cech w kreatorze: `SelectAbilityBonus(...)` tylko w wierszu poz. 1 single-class.
