# Start dla nowego agenta — Arrow Trickster

Folder `docs/agent/` zawiera wszystko dla agenta przejmującego pracę: [`README.md`](./README.md) (indeks i procedura przejęcia), ten plik, [`PLAN_I_POSTEP.md`](./PLAN_I_POSTEP.md) (bieżący plan i statusy), [`SLOWNIK_NAZW.md`](./SLOWNIK_NAZW.md), [`PRZEKAZANIE_SZABLON.md`](./PRZEKAZANIE_SZABLON.md) (tekst do wklejenia nowemu agentowi).

Ten plik czytasz **pierwszy**, jeśli nie znasz projektu. Zbiera w jednym miejscu: czym jest projekt, jak pracujemy z autorem, gdzie co leży, jak uruchomić narzędzia (Windows i chmura), pułapki i znane rozbieżności. Szczegóły są w dokumentach, do których linkuje. Stan: 2026-12-11, gałąź na bazie `98a8f1d` + port `56d44bf` (P4–P11).

---

## 1. Projekt w 60 sekund

- **Co to jest:** mod klasy postaci do *Baldur's Gate 3* — „Sztukmistrz łuku” (Arrow Trickster), poziomy 1–20, bez podklas i bez czarowania. Rdzeń: zasób **Triki** (`AT_Tricks`), częste używanie zdolności i układanie ich w ciągi (Rytm). Debuffy (Krwawienie, Zatrucie, Rozżarzenie, Zguba) są dodatkiem.
- **Technologia:** dane gry (staty `.txt`, `.lsx`, loca `.xml`) + **BG3 Script Extender** (Lua, serwer, SE ≥ v33, twarda zależność, bez fallbacku). Poziomy 13–20 wymagają moda UnlockLevelCurve.
- **Autor:** Piotrek (właściciel repo `PiotrKarys/ArrowTrickster`, prywatne). Pisze po polsku. **Wszystkie decyzje projektowe należą do niego.**
- **Etap:** klasa 1–20 zaimplementowana; teraz playtest i weryfikacja w grze zmian z 6–10 grudnia, potem aktualizacja modelu balansu. Ostatnie wydanie: v2.1 (2026-12-05). Szczegóły: [`STAN_PROJEKTU.md`](../STAN_PROJEKTU.md).

## 2. Kolejność czytania

| # | Plik | Po co |
|---|---|---|
| 1 | `CLAUDE.md` | twarde zasady (krótko) |
| 2 | ten plik + [`PLAN_I_POSTEP.md`](./PLAN_I_POSTEP.md) | kontekst, workflow, pułapki; **co jest teraz robione** |
| 3 | [`docs/agent/SLOWNIK_NAZW.md`](./SLOWNIK_NAZW.md) | **ta sama zdolność ma 3–4 nazwy** (kod / gra PL / EN / robocza) |
| 4 | [`docs/STAN_PROJEKTU.md`](../STAN_PROJEKTU.md) | co jest zrobione, co do zrobienia |
| 5 | [`Arrow_Trickster_koncept_v6.md`](../../Arrow_Trickster_koncept_v6.md) | jak działa klasa (mechaniki, koszty, formuły) |
| 6 | [`docs/opencode/00_ZASADY_I_PULAPKI.md`](../opencode/00_ZASADY_I_PULAPKI.md) | architektura, flagi narzędzi, pułapki silnika — **obowiązkowe przed kodem** |
| 7 | [`docs/opencode/01_ODRZUCONE_I_OTWARTE.md`](../opencode/01_ODRZUCONE_I_OTWARTE.md) | czego nie proponować ponownie, otwarte pytania, lista VERIFY |
| 8 | [`decyzje_i_zmiany.md`](../../decyzje_i_zmiany.md) | obowiązujące decyzje autora (nowe dopisuj na końcu) |
| 9 | [`docs/projekt_progresji.md`](../projekt_progresji.md) | progresja v6 i doprecyzowania zasad |
| wg potrzeb | [`docs/projekt_most.md`](../projekt_most.md), `docs/BALANS_v6.md`, `docs/BAZY_PORÓWNAWCZE.md`, `tools/BALANS_README.md`, `uuid_registry.md`, `docs/CHECKLISTA_TESTU_GRA.md`, `docs/ZLOZONOSC.md` | most do gry, balans, UUID, checklista testu w grze |
| nigdy jako wymaganie | `docs/archiwum/**` | historia; szukaj tam tylko identyfikatorów decyzji i kontekstu |

**Hierarchia prawdy:** kod i dane na gałęzi > `decyzje_i_zmiany.md` > `00/01` w `docs/opencode/` > koncept i progresja > README > archiwum. Gdy dokument przeczy kodowi — **nie poprawiaj kodu „pod dokument”**, zgłoś rozbieżność autorowi (plik:linia po obu stronach).

## 3. Jak pracujemy z autorem (najważniejsze)

1. **Luźny pomysł ≠ decyzja.** Gdy autor rzuca pomysł („może by…”, „a co jeśli…”), odpowiadasz wariantami (2–3, z wpływem na inne systemy i balans) i pytaniem. Kod dopiero po wyraźnej decyzji. Historyczny błąd procesu: szarża Prestiżu zrobiona 1:1 z pomysłu bez pytania — nie powtarzać.
2. **Najpierw zależności, potem plan, potem kod.** Przed zmianą mechaniki: które pliki/statusy/Lua/testy/loca dotyka, wpływ na inne mechaniki, szacunek wpływu na obrażenia 1 tury i kilku tur. Szacunki wyraźnie odróżniaj od wyników testów.
3. **Nie kilka dużych zmian naraz** bez testów pośrednich.
4. **Odrzucone nie wraca** bez wyraźnej decyzji autora (lista w `01_ODRZUCONE_I_OTWARTE.md`).
5. **Nie zmieniaj tożsamości klasy** na „zwykłego łucznika”; długofalowo klasa może przejść na rzut kartami (tylko kierunek, nie wdrażać).
6. **Styl odpowiedzi:** po polsku, zwięźle, konkretnie; przy decyzjach technicznych krótko, jak to się ma do gamedevu. Odwołania jako `plik:linia`. Terminy PL tylko takie, jakie są w grze (patrz słownik).
7. **Commit i push tylko na polecenie autora.** Format wiadomości `<obszar>: <co zmienione>` (obszary: `dane`, `lua`, `testy`, `stats`, `ikony`, `loca`, `tools`, `docs`, `config`, `balans`, `klasa`, `port`). Nigdy `push --force`, nigdy commit `.pak`/`.loca`/wygenerowanych DDS.
8. **Nowa decyzja autora** → dopisz na końcu `decyzje_i_zmiany.md` jako `## RRRR-MM-DD: temat` z odwołaniami plik:linia. Po większej zmianie zaktualizuj `docs/STAN_PROJEKTU.md`.
9. **Wyniki raportuj uczciwie:** co sprawdzone offline, co tylko w danych, co wymaga gry (VERIFY). Nie przenoś starych wyników testów w grze na nowy kod.

## 4. Mapa repozytorium

`<MOD>` = `ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896`; `M` = `Mods/<MOD>/ScriptExtender/Lua`.

| Ścieżka | Zawartość | Edytujesz? |
|---|---|---|
| `tools/at_registry.json` | **jedyne źródło** spelli, pasywek, statusów, list, flag, wyborów | tak |
| `tools/stats_src/*.txt` | źródła statów (makra `{{VAL:…}}`, `{{SPELLID_OR:…}}`, `{{NAMES:…}}`) | tak |
| `tools/balans.json` | liczby i formuły balansu (`wartosci`; klucze `_` = komentarze); opis: `tools/BALANS_README.md` | tak |
| `Public/<MOD>/Stats/Generated/**` | staty **generowane** | **nigdy** (także komentarze) |
| `Public/<MOD>/Progressions/*.lsx`, `Lists/`, `ClassDescriptions/`, `ActionResourceDefinitions/`, `MultiEffectInfos/`, `RootTemplates/`, `Content/`, `GUI/` | dane gry lsx | tak (ostrożnie, UUID w rejestrze) |
| `Mods/<MOD>/Localization/{English,Polish}/*.xml` | loca EN/PL (xml, nie `.loca`) | tak, obie naraz |
| `M/BootstrapServer.lua` | kolejność `Ext.Require` = kolejność listenerów | tak |
| `M/Core/Events.lua` | **jedyne** miejsce rejestracji listenerów silnika i komend `at_*` | tak |
| `M/Core/{Constants,Log,Util}.lua` | stałe/UUID, log `[AT]`, narzędzia | tak |
| `M/Core/{Registry,ProgressionData,BuildInfo}.lua` | **generowane** | **nigdy** |
| `M/Mechanics/*.lua` | jedna mechanika = jeden plik, 1. linia `-- OWNS: <nazwa>` | tak |
| `M/Tests/**` | testy w grze (tiery `static`/`state`/`live`/`combo`), diagnostyka `at_clog`, `at_watch`, `at_diag` | tak |
| `tools/check_mod.py` | bramka spójności (woła oba generatory w trybie `--check`) | tak, gdy dodajesz regułę/wykrywacz |
| `tools/gen_*.py` | generatory (rejestr, progresja Lua, BuildInfo, metadane GUI) | rzadko |
| `tools/offline/` | atrapa BG3SE w Pythonie+Lua (`lupa`) do testów offline | tak |
| `tools/bridge.py` | strona agenta mostu plikowego do gry | rzadko |
| `tools/balance_v6.py`, `balance_model.py`, `vanilla_top_model.py`, `complexity_model.py` | modele balansu i złożoności (v6 nieaktualny wobec formuł z 6.12) | wg zadania |
| `tools/.cache/` | zrzuty z vanilli (ikony, efekty, szablony, pola int) — pozwalają `check_mod` działać bez rozpakowanej gry | nie ręcznie (`--rebuild-icon-cache`) |
| `art/icons/AT_Icon_*.png` | źródła ikon (min. 1024 px) → `tools/png_to_skill_icons.py` | tak |
| `uuid_registry.md` | **każde** UUID z lsx i `Constants.lua` musi tu być | tak |
| `build.ps1` | build (Windows, Divine.exe) | tylko główna sesja |
| `.opencode/commands/` | komendy agenta OpenCode (`commit`, `review`) | — |

## 5. Narzędzia i komendy

### Windows (maszyna autora, właściwe środowisko)
```powershell
python -I tools/gen_registry.py            # po każdej zmianie rejestru/stats_src/balans.json (także samego komentarza!)
python -I tools/check_mod.py               # musi być PASS
python -P tools/offline/run_tests.py static   # też: state, --level N, --filter X, --exec plik.lua, --baseline/--save
powershell -File build.ps1                 # tylko główna sesja, gra WYŁĄCZONA; -NoInstall; -Release <wersja>
python -I tools/bridge.py status           # most do gry (gdy autor włączył !at_bridge on)
python -I tools/bridge.py send at_test static
```
Ścieżki zewnętrzne (tylko odczyt): dane gry `…\BG3Tools\Multitool\UnpackedData\`, mody referencyjne i loca gry `…\BG3Reference\`, logi SE i pliki mostu `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`.

### Chmura / Linux (sesja Claude Code w kontenerze)
Nie ma tu gry, Divine.exe, PowerShella ani mostu. Możesz: edytować źródła, generować, walidować, testować offline, liczyć modele.
```bash
pip install --user lupa pillow numpy          # raz na kontener (lupa: testy offline i składnia Lua; pillow+numpy: ikony)
M=$(ls -d Mods/*/); P=Public/$(basename "$M")
python3 -P tools/png_to_skill_icons.py art/icons "$M" "$P"   # świeży klon: bez tego check_mod = FAIL (6× brak AT_Tricks.DDS)
python3 -I tools/gen_registry.py
python3 -I tools/check_mod.py                 # PASS (WARN o lupie przy -I jest normalny; -P sprawdza też składnię Lua)
python3 -P tools/offline/run_tests.py static  # 2026-12-11: PASS 1324 / FAIL 0 / SKIP 2
python3 -P tools/offline/run_tests.py state   # 2026-12-11: PASS 1242 / FAIL 0 / SKIP 3
```
Wygenerowane ikony (`AT_Icons.dds`, `AT_Icon_*.DDS`, `AT_Tricks.DDS`, `art/icons/.generated.json`) są w `.gitignore` — nie commitujesz ich. `tools/balance_v6.py` (Monte Carlo) działa > 2 min — uruchamiaj w tle.

### Flagi (pełna tabela w `00_ZASADY_I_PULAPKI.md`)
- `gen_registry.py` / `gen_progression_lua.py`: `--quiet`, `--check` (diff bez zapisu, kod 1).
- `check_mod.py`: jedyna flaga `--rebuild-icon-cache`; sam woła oba `--check`.
- `bridge.py`: `status`, `send <cmd> [arg...]`, `--timeout S`, `--safe`, `--json`.
- `-I` vs `-P`: skrypty bez zależności zewnętrznych uruchamiaj z `-I`; te, które potrzebują `lupa`/Pillow z site-packages użytkownika — z `-P`.

## 6. Typowe zadania — przepisy

**Zmiana liczby balansu** → `tools/balans.json` (`wartosci`) → `gen_registry` → `check_mod` → offline `static` → wpis w `decyzje_i_zmiany.md`, jeśli to decyzja autora. Obrażenia w `stats_src/Spell_*.txt` tylko przez `{{VAL:KLUCZ}}` (reguła 10c; wyjątek: Prestiż 2k10 za debuff).

**Zmiana statu (koszt, warunek, flaga)** → `tools/stats_src/<plik>.txt` → `gen_registry` → `check_mod`. Pamiętaj: `using` tylko na wpis wyżej w tym samym pliku i nie przenosi `UseCosts`; pola int muszą być całkowite; wartość `data` < 4000 znaków i tylko ASCII.

**Zmiana tekstu** → ten sam `contentuid` w `english.xml` **i** `polish.xml`, podbij `version` w obu (muszą być równe) i w uchwycie w statach (`"h…;N"`). PL: wyłącznie terminy z gry (loca gry w `BG3Reference`).

**Nowa mechanika Lua** → nowy `M/Mechanics/X.lua` z `-- OWNS: X` w 1. linii, `Ext.Require` w `BootstrapServer.lua`, listenery tylko przez `Core/Events.lua`, stan w `AT_State` (klucze płaskie; pola stanu tury w `M.FIELDS`), bez globali, bez `Osi.*` przy ładowaniu pliku, niepewne API oznacz `-- VERIFY:`; wykrywacz w `OWNS_DATA` w `check_mod.py`; komenda `at_x` + dopisanie do białej listy mostu (`Mechanics/Bridge.lua`); testy w `M/Tests/Cases/`.

**Nowy skill** → pełna checklista w `00_ZASADY_I_PULAPKI.md` („Checklista nowego skilla”): rejestr → staty → Lua → loca EN/PL → UUID → progresja (`AddSpells`, bez rang) → wzorzec z vanilli/BG3Reference potwierdzony plik:linia → ikona → test.

**Pytanie „czy to działa w grze?”** → offline nie zastąpi gry. Dopisz punkt VERIFY do `01_ODRZUCONE_I_OTWARTE.md` / `STAN_PROJEKTU.md` i poproś autora o test (komendy z `docs/CHECKLISTA_TESTU_GRA.md`).

## 7. Most do gry i testy w grze — zasady bezpieczeństwa

- Most włącza **tylko autor** ręcznie: `!at_bridge on` w konsoli SE. Agent nigdy nie wysyła `at_bridge on/off`, `at_sync apply` ani dowolnego kodu Lua.
- Komendy z manekinami (`at_spawn` bez `clear`, `at_test` bez tieru albo `state`/`live`/`combo`/`all`) — **tylko z `--safe` i dopiero po tym, jak autor napisze w czacie, że stoi bezpiecznie na save'ie testowym.**
- Próby techniczne `AT_Probe_*` nigdy w progresji ani na listach; wydanie (`-Release`) odmówi budowy, jeśli istnieją.
- `Osi.UseSpell` omija koszt, akcję i cooldown — testy automatyczne nie sprawdzą kosztów; od tego jest `!at_watch` (prawdziwe rzuty gracza).

## 8. Delegacja (subagenci)

- `haiku` — odczyt, grep, rozpoznanie wzorców w vanilli. `sonnet` — implementacja według **gotowej** specyfikacji.
- Główna sesja weryfikuje każdy wynik (plik:linia, diff, `check_mod`). Subagent nigdy: commit/push, `build.ps1`, most.
- Drobne zmiany we wspólnych plikach (`Passive.txt`, loca, rejestr, `TurnCounter.lua`) rób w głównej sesji — delegacja grozi konfliktami edycji.

## 9. Pułapki, które najczęściej gryzą (skrót; pełna lista w `00_…`)

- Zmiana **samego komentarza** w `stats_src` bez `gen_registry` = FAIL `check_mod` (10b), bo komentarze są kopiowane do `Generated`.
- Świeży klon bez wygenerowanych ikon = FAIL `check_mod` (brak `AT_Tricks.DDS`) — to nie błąd moda.
- Ten sam spell w dwóch `UnlockSpellVariant` jednego pola = crash gry przy ładowaniu.
- Ujemny `ModifyUseCosts(Add,…)` nie działa — zniżka przez `Replace`.
- Statusy pomocnicze zawsze z `DisableCombatlog` (znaczniki też `DisableOverhead;DisablePortraitIndicator;IgnoreResting`).
- `IF(HasStatus(..))` w `Boosts` liczy się tylko przy nałożeniu statusu.
- „Mój debuff” i Moc liczy **wyłącznie Lua** (D8) — w danych zakaz list `HasAnyStatus` z 3+ statusami `AT_`.
- Logiki warunkowej w danych już nie poprawiamy — przechodzi do Lua; w danych tylko UI i definicje.
- Pliki generowane mają końce linii LF (`.gitattributes`); `--check` porównuje bajty.
- Nazwy: `Detonator` w kodzie = **Prestiż** w grze; `Volley`/„Salwa” = **Deszcz sztuczek**; `Split`/„Rozszczepiony” = **Seria**; `Aimed` = **Gwóźdź programu**; `Sleight`/„Szybka ręka” = **Przetasowanie**. Pełna lista: [`SLOWNIK_NAZW.md`](./SLOWNIK_NAZW.md).

## 10. Znane rozbieżności i otwarte znaczniki (stan 2026-12-11)

Do zgłoszenia/rozstrzygnięcia przez autora, nie do samodzielnej „naprawy”:

1. **Nazwy w dokumentach ≠ nazwy w grze.** README, koncept i `01_…` używają nazw roboczych: „Tarcza ze sztuczek” (gra: Mistrz ceremonii), „Cienisty łucznik” (Zgaszone światło), „Strażnik mroku” (Odwrócenie uwagi), „Znikający łucznik” (Wyparowanie), „Ostatni trik” (Podwinięte rękawy), „Kurtyna” (Podniesienie kurtyny), „Moc” (pasywka Atut). Do decyzji autora: ujednolicić dokumenty do nazw z gry czy zostawić robocze.
2. **Nieaktualne komentarze „DO AUDYTU” w Lua:** `M/Mechanics/Ladder.lua:4` (rozstrzygnięte 2026-12-10: zostaje), `M/Mechanics/Ace.lua:8` (uproszczenie As w rękawie bez dawnego `AT_ACE_PRIMED`), `M/Mechanics/Audience.lua:2` („raz na turę” w opisie vs „raz na rundę” w kodzie i koncepcie). Ladder — usunąć przy najbliższej zmianie Lua; Ace i Audience — brak wpisu w `01_…`, wymagają potwierdzenia autora.
3. **`docs/CHECKLISTA_TESTU_GRA.md`** opisuje stan v2.0 z 2026-12-04 (np. oczekiwane `!at_test static` 1148/2); przed kolejnym testem w grze wymaga odświeżenia o zmiany z 6–10 grudnia.
4. **`docs/BALANS_v6.md` i `tools/balance_v6.py`** nie uwzględniają formuł broni z 2026-12-06 — nie cytuj z nich procentów jako stanu bieżącego.
5. **`BuildInfo.lua`** wskazuje build 2026-12-06 22:29; zmian z 7–10 grudnia nikt jeszcze nie zbudował ani nie testował w grze.

## 11. Zanim oddasz pracę — checklista

- [ ] `python -I tools/gen_registry.py` (jeśli dotykałeś rejestru, `stats_src`, `balans.json`)
- [ ] `python -I tools/check_mod.py` = PASS
- [ ] `python -P tools/offline/run_tests.py static` (i `state`, jeśli dotykałeś stanu/tur) — bez nowych FAIL
- [ ] nowe UUID w `uuid_registry.md`; loca EN=PL `version`
- [ ] decyzja autora dopisana w `decyzje_i_zmiany.md`; `STAN_PROJEKTU.md` aktualny
- [ ] w raporcie: co zmienione (plik:linia), jak sprawdzone, co zostaje VERIFY w grze
- [ ] status zadania i wpis w dzienniku w [`PLAN_I_POSTEP.md`](./PLAN_I_POSTEP.md)
- [ ] bez commita, dopóki autor nie poprosi
