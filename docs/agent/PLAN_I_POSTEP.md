# Plan bieżącego etapu i postęp (aktualizacja → build → testy → balans → wydanie)

**To jest żywy dokument przekazania pracy.** Każdy agent po każdym kroku: zmienia status zadania i dopisuje wpis w dzienniku (sekcja 6). Autor może przy przekazaniu po prostu napisać „E2.1 zrobione, E3.4 nie, E3.5 źle” — nowy agent przenosi to tutaj, zanim zacznie pracę.

Ostatnia aktualizacja: 2026-12-11 (sesja w chmurze, przygotowanie dokumentacji dla agentów).

## 0. Legenda statusów

| Znak | Znaczenie |
|---|---|
| ✅ | zrobione i sprawdzone (napisz czym: `check_mod`, offline, gra + build) |
| 🟡 | w toku / zrobione częściowo (napisz, co zostało) |
| ⬜ | nie zaczęte |
| ❌ | sprawdzone i **nie działa** — opis objawu + log; nie poprawiać bez planu i zgody autora |
| ⏸ | wstrzymane: czeka na decyzję autora (pytanie w kolumnie Uwagi) |
| 🎮 | wymaga gry (wykonuje autor lub agent przez most po zgodzie) |

Kto: **A** = autor (Piotrek), **W** = agent na Windows (główna sesja: build, most, logi gry), **C** = agent w chmurze / dowolny (źródła, generatory, `check_mod`, offline, dokumenty).

## 1. Cel etapu

Doprowadzić stan źródeł z 6–10 grudnia (formuły obrażeń broni, cooldown Przetasowania, Tempo, port P4–P11) do **zweryfikowanego w grze** buildu, potem zaktualizować model balansu i dopiero wtedy przygotować kolejne wydanie. Źródło zadań: `docs/STAN_PROJEKTU.md` („Do zrobienia”) i `docs/opencode/01_ODRZUCONE_I_OTWARTE.md` („VERIFY w grze”).

**Zasada etapu (z checklisty testu, decyzja autora):** w trakcie testu w grze nic nie poprawiamy — uwagi zbieramy (E3), poprawki planujemy razem (E4), potem jeden build.

## 2. Stan wyjściowy (punkt odniesienia)

- `main` zawiera port `56d44bf` (P4/P5/P6/P7A/P8/P11) i dokumentację `docs/agent/` (scalone 2026-12-11). Sprawdź: `git log --oneline -5`.
- Ostatni build deweloperski: 2026-12-06 22:29:22 (`M/Core/BuildInfo.lua`). Ostatnie wydanie: v2.1 (2026-12-05). Ostatni udokumentowany test w grze: 2026-12-05, build 16:41.
- Offline 2026-12-11: `check_mod` PASS; `static` PASS 1324 / FAIL 0 / SKIP 2; `state` PASS 1242 / FAIL 0 / SKIP 3. **Nowy agent: uruchom ponownie i porównaj** — inna liczba = ktoś zmienił kod/testy po 11.12 (sprawdź `git log`).

## 3. Zadania

### E0. Dokumentacja dla agentów
| ID | Zadanie | Kto | Status | Uwagi |
|---|---|---|---|---|
| E0.1 | Folder `docs/agent/` (start, słownik, plan, szablon przekazania), wskazania w `CLAUDE.md` i README | C | ✅ | 2026-12-11 |
| E0.2 | `STAN_PROJEKTU.md` uzupełniony o port z 10.12 | C | ✅ | 2026-12-11 |
| E0.3 | Commit + push dokumentacji | C (na polecenie A) | ✅ | 2026-12-11, `8181d6b` na `claude/hopeful-faraday-0yjntx` |

### E1. Weryfikacja offline źródeł (przed buildem)
| ID | Zadanie | Kto | Status | Uwagi |
|---|---|---|---|---|
| E1.1 | `gen_registry --check`, `gen_progression_lua --check` bez różnic | C | ✅ | 2026-12-11 |
| E1.2 | `check_mod` PASS | C | ✅ | 2026-12-11 (w chmurze po wygenerowaniu ikon) |
| E1.3 | Offline `static` i `state` bez FAIL | C | ✅ | 1324/0 i 1242/0 |
| E1.4 | Offline na niższych poziomach (`--level 1/3/5/8/10/14`) — wyłapuje błędy progresji, których nie widać na poz. 20 | C | ⬜ | `python -P tools/offline/run_tests.py static --level N`; wyniki wpisz tutaj |

### E2. Build deweloperski (Windows)
| ID | Zadanie | Kto | Status | Uwagi |
|---|---|---|---|---|
| E2.1 | `powershell -File build.ps1` (gra wyłączona), pak zainstalowany | W/A | ⬜ | zapisz godzinę buildu z `BuildInfo.lua` |
| E2.2 | W grze: `!at_bridge on`, `bridge.py status`, `at_test static` PASS (bez manekinów) | A + W | ⬜ 🎮 | wynik i liczby wpisz tutaj; inne niż offline — porównaj listy FAIL |
| E2.3 | `!at_sync` czysty na save'ie testowym | A | ⬜ 🎮 | suchy przebieg |

### E3. Test w grze na świeżym buildzie (VERIFY)
Numery V* = lista „VERIFY w grze” w `docs/opencode/01_ODRZUCONE_I_OTWARTE.md`. Przed testami: `!at_watch on`. Komendy z manekinami tylko po słowach autora w czacie, że stoi bezpiecznie na save'ie testowym (`--safe`).

| ID | Co sprawdzić | Komendy / jak | Status | Wynik / uwagi |
|---|---|---|---|---|
| E3.1 | V1: obrażenia i **typ** obrażeń z broni: Rozdanie, Gwóźdź programu (bez podwójnej Zr), 1. cel Serii, Przebicie, 1. strzała Deszczu, cios Prestiżu (sztylet) | dziennik walki vs tooltip; `!at_clog` | ⬜ 🎮 | |
| E3.2 | V2: 2./3. strzała Deszczu i skoki Serii — stałe formuły (1k4 / krytyk 2k4; `DMG_SPLIT_HOP`) | `!at_volley`, `!at_split` | ⬜ 🎮 | |
| E3.3 | V3: Przetasowanie raz na **turę** (cooldown) | ręcznie + `!at_watch` | ⬜ 🎮 | |
| E3.4 | Tempo: +1 w 1. turze, potem +3 (0 Tricków na końcu tury) / +2; zwykły atak we własnej turze blokuje zwrot | `!at_tempo`; walka po wyjściu ze statku (prolog skryptowany) | ⬜ 🎮 | |
| E3.5 | Atak okazyjny poza turą: +1 Trick, zeruje Rytm, **nie** blokuje Tempa (VERIFY w `Tempo.lua`: czy hak daje `AT_BASIC_HIT`) | ręcznie (manekiny nie prowokują AoO) | ⬜ 🎮 | |
| E3.6 | V4: Prestiż — teleport z Lua, cios bez ataku okazyjnego (`AT_DETO_NOAOO`), zabójstwo +3 Triki | `!at_deto` | ⬜ 🎮 | |
| E3.7 | V5: kontener skilla bez `IsAttack` (klik nie robi zwykłego ataku) | Rozdanie, Deszcz | ⬜ 🎮 | |
| E3.8 | V6: `L2.VOLLEY3.SHOTS/DOTS` w pełnym przebiegu `live` (osobno 3/0) | `at_test live --safe` | ⬜ 🎮 | uwaga z 2026-12-05, nie potwierdzona jako błąd |
| E3.9 | V7: As w rękawie przy zabójstwie | `!at_ace` | ⬜ 🎮 | uwaga z 2026-12-05; `AC(100)` nie wymusza pudła |
| E3.10 | V8: przerwanie Strażnika (Odwrócenie uwagi) — czy `Counterspell()` anuluje atak bronią | `!at_sentinel` | ⬜ 🎮 | |
| E3.11 | V10: Seria nie wybiera martwego celu skoku (`not Dead()` w `AT_Split_Base`) | `!at_split` | ⬜ 🎮 | nowe 2026-12-10 |
| E3.12 | V11: skok Serii na cel zabity w trakcie łańcucha — bez obrażeń i Mocy | `!at_split`, `!at_moc` | ⬜ 🎮 | nowe 2026-12-10 (P4) |
| E3.13 | P6: czyszczenie po walce (Szybkie sztuczki, Wyparowanie); ostrzeżenie w logu Strażnika przy braku Tricków | `!at_quick`, `!at_vanish`, log `[AT]` | ⬜ 🎮 | nowe 2026-12-10 |
| E3.14 | P7A: w dzienniku walki brak wpisu k20 (rzut i efekty bez zmian) | dziennik walki | ⬜ 🎮 | nowe 2026-12-10 |
| E3.15 | Automaty: `at_test state`, `live --safe`, `combo --safe` na poz. testowym | most, po zgodzie | ⬜ 🎮 | wyniki + lista FAIL |
| E3.16 | Pozostałe otwarte punkty `docs/CHECKLISTA_TESTU_GRA.md` (B–F) wg uznania autora | — | ⬜ 🎮 | checklista jest ze stanu 2026-12-04 (patrz E4.3) |

Zgłaszanie wyniku testu przez autora: poziom postaci, co robił, objaw, potem „czytaj logi” — agent na Windows czyta sam `AT_ScriptLog.txt`, `AT_WatchLog.json`, `AT_TestReport.json` itd. (folder w `docs/projekt_most.md`).

### E4. Porządki i decyzje (po zebraniu uwag z E3)
| ID | Zadanie | Kto | Status | Uwagi |
|---|---|---|---|---|
| E4.1 | Lista uwag z E3 → warianty poprawek (wpływ na inne systemy, szacunek obrażeń) → decyzje autora → `decyzje_i_zmiany.md` | C/W + A | ⬜ | jedna paczka poprawek, potem jeden build |
| E4.2 | Ujednolicić nazwy w dokumentach do nazw z gry? (Tarcza ze sztuczek → Mistrz ceremonii itd., `SLOWNIK_NAZW.md`) | A decyduje | ⏸ | pytanie do autora |
| E4.3 | Odświeżyć `docs/CHECKLISTA_TESTU_GRA.md` o zmiany 6–10.12 (oczekiwane liczby `at_test static`, nowe punkty P4/P6/P7A, Seria) | C | ⬜ | po E2.2 (znane liczby) |
| E4.4 | Komentarze „DO AUDYTU”: `Ladder.lua:4` (rozstrzygnięte — usunąć przy najbliższej zmianie Lua); `Ace.lua:8` i `Audience.lua:2` — potwierdzić z autorem i zapisać w `01_…` | C + A | ⏸ | pytanie do autora |

### E5. Balans (dopiero po E3.1–E3.2)
| ID | Zadanie | Kto | Status | Uwagi |
|---|---|---|---|---|
| E5.1 | `tools/balance_v6.py` — uwzględnić bieżące formuły z `tools/balans.json` (broń, sztylet Prestiżu) | C | ⬜ | blokowane przez E3.1/E3.2; skrypt działa > 2 min |
| E5.2 | `docs/BALANS_v6.md` — przeliczyć i opisać; porównanie z `BAZY_PORÓWNAWCZE.md` | C | ⬜ | szacunki ≠ testy |
| E5.3 | Otwarte pytania balansu autora (`01_…`: obrażenia bazowe, Prestiż bez debuffów, wartości debuffów, sumowanie premii do trafienia, multiclass) | A decyduje | ⏸ | |

### E6. Wydanie (na sam koniec, osobny build)
| ID | Zadanie | Kto | Status | Uwagi |
|---|---|---|---|---|
| E6.1 | `powershell -File build.ps1 -Release <wersja>` — wersję wybiera autor | W/A | ⬜ | build odmówi przy próbach `AT_Probe_*` |
| E6.2 | Kontrola D5: konsola bez `[AT]`, brak `!at_test`/`!at_bridge`, klasa działa | A 🎮 | ⬜ | |
| E6.3 | Notatka wydania + `STAN_PROJEKTU.md`; tag tylko na polecenie autora | C | ⬜ | |

## 4. Zależności (kolejność)

E1 → E2 → E3 → E4 (jedna paczka poprawek) → nowy build → powtórka dotkniętych punktów E3 → E5 → E6. E4.2/E4.4 (dokumenty i komentarze) mogą iść równolegle w dowolnym momencie, ale zmiana Lua (nawet komentarza) = nowy build przed testem.

## 5. Zasady przy kontynuacji (obowiązują każdego agenta)

- Kod na gałęzi wygrywa z dokumentami; rozbieżność → zgłoś autorowi, nie „naprawiaj pod dokument”.
- Pomysł autora ≠ decyzja: warianty i pytanie. Zależności → plan → kod. Nie kilka dużych zmian naraz.
- Staty tylko `tools/stats_src/`, rejestr `tools/at_registry.json`, liczby `tools/balans.json`; po zmianie `gen_registry` → `check_mod` PASS → offline.
- Most: nigdy `at_bridge on/off`, `at_sync apply`, dowolny Lua; manekiny tylko z `--safe` po zgodzie w czacie.
- Subagent: nigdy commit/push, `build.ps1`, most. Commit/push tylko na polecenie autora; nigdy `--force`, `.pak`, `.loca`.
- Nie przenoś wyników testów w grze na nowszy kod. Szacunki odróżniaj od testów.
- Zawsze aktualizuj ten plik: status + wpis w dzienniku.

## 6. Dziennik przekazań i postępu (dopisuj na końcu)

Format: `### RRRR-MM-DD HH:MM — kto (chmura/Windows), czego dotyczy` + co zrobione (ID zadań), wyniki (liczby), co zostało, otwarte pytania, stan gałęzi (`git log -1 --oneline`, czy zacommitowane).

### 2026-12-11 — agent w chmurze, przygotowanie dokumentacji
- Zrobione: E0.1, E0.2, E1.1–E1.3. Sprawdzone: `check_mod` PASS, offline static 1324/0, state 1242/0.
- Przygotowanie kontenera: `pip install --user lupa pillow numpy`, wygenerowanie ikon (`docs/agent/START_AGENTA.md` pkt 5).
- Zostało: E1.4, cały E2–E6.
- Pytania do autora: E4.2 (nazwy w dokumentach), E4.4 (komentarze „DO AUDYTU” w Ace/Audience).
- Gałąź: `claude/hopeful-faraday-0yjntx`; dokumentacja zacommitowana i wypchnięta na polecenie autora (`8181d6b`, potem ten wpis). Na polecenie autora scalone z `main` (fast-forward, bez konfliktów).
