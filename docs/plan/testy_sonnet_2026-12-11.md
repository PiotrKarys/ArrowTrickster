# Testy w grze, 2026-12-11: brief dla sesji Sonnet

Wklej ten plik (albo ścieżkę do niego) jako pierwszą wiadomość w nowym czacie Sonnet. Repo `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_new`, gałąź `update/nowe-doty`. Zainstalowany pak pochodzi z ostatniego buildu tej gałęzi (patrz „Stan buildu”).

## Rola agenta testowego (Sonnet)
- **Prowadzisz test, zbierasz dane i zapisujesz wyniki.** Nie naprawiasz kodu, nie commitujesz, nie budujesz (`build.ps1`), nie zmieniasz plików moda. Wszystkie uwagi idą do pliku wyników, a poprawki zrobi główna sesja (Opus).
- **Most** (`docs/projekt_most.md`): `python -I tools/bridge.py status`, `python -I tools/bridge.py send <komenda> [arg...]`.
  - Nigdy `at_bridge on/off` ani dowolny kod Lua.
  - Komendy z manekinami (`at_spawn`, `at_test state|live|combo|all`, `at_force oa`) tylko z `--safe` i dopiero po tym, jak autor napisze w czacie „safe”, czyli że stoi bezpiecznie na save'ie testowym.
- **Autor dostaje w czacie jedno polecenie naraz:** co ma kliknąć, w jakiej kolejności i co odpisać (np. „wpisz OK”, „podaj liczbę z paska”). Wszystko, co da się odczytać z logów, czytasz sam. Autora pytasz tylko o to, czego nie widać z serwera, czyli o wygląd UI (szary przycisk, tooltip, liczba na pasku).
- **Logi do pliku** (`%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\`):
  - `AT_ScriptLog.txt`
  - `AT_TestReport.json`
  - `AT_Obs.json`
  - `AT_TurnLog.json`
  - `AT_WatchLog.json`
  - `AT_CombatLog.json`
- **Wyniki:** zapisuj na bieżąco do `docs/plan/wyniki_testow_2026-12-11.md`. Każdy punkt ma mieć: ID, wynik ZALICZONE / NIEZALICZONE / NIE DA SIĘ, dowód (cytat z logu albo słowa autora) i dla NIEZALICZONE hipotezę.
- **Na koniec** przekaż autorowi krótkie podsumowanie i listę rzeczy do poprawki dla głównej sesji.

## Stan buildu (sprawdź przed startem)
- `git log --oneline -3` powinien pokazać commit „testy: przypadki L7” albo nowszy. Jeśli go nie ma, napisz autorowi, że główna sesja musi najpierw zbudować pak, i nie zaczynaj.
- `git status` czysty (poza nieśledzonymi plikami w `docs/plan`, `.opencode`, `docs/opencode`).

## Co jest nowe od wczoraj (wszystko do sprawdzenia)
| Zmiana | Gdzie testujemy |
|---|---|
| Zgodność starych save'ów: puste `AT_Curtain`, `AT_QUICK_ON`, `AT_AIMED_ROOTED/SLOWED`, zdejmowane po wczytaniu | 0.1 |
| Kurtyna jako akcja z Oklasków, Owacja, Szybkie dłonie na poz. 6, Korozja / Porażenie / Okaleczenie | 1.2, 2.2 (L6), 3.5 |
| Bis Wielkiego finału tylko na cel gotowy do detonacji | 2.2 (L6.ENCORE), 3.6 |
| Gwóźdź: tylko 3 m bieżącego ruchu (9/9 → 6/9), bez unieruchomienia i spowolnienia; reset po zabójstwie trybem `remove`, bez zwrotu ruchu; Krok w cień nie jest już blokowany po Gwoździu | 2.2 (L6.MOVE, L6.AIMED_KILL), 3.3, 3.4 |
| Twarde −1 do trafienia skilli z rzutem (`SKILL_ATTACK_PENALTY`, w pasywce Atut); Gwóźdź na każdej randze −1, rangi różnią się tylko obrażeniami 2k8/3k8/4k8 | 2.2 (L7.PENALTY), 3.11 |
| Status po Przetasowaniu nazywa się „Brawura” | 2.2 (L7.BRAVADO), 5 |
| Wyparowanie: niewidzialność do następnego ataku (maks. 2 tury), +50 do Skradania się (wykrycie tylko na nat. 20), w zwykłej grupie niewidzialności, reakcje działają przy niewidzialności | 2.2 (L7.VANISH), 3.10 |
| `SG_Condition` dla wszystkich rodzin efektów | 2.2 (L7.DOT_GROUPS) |
| Teleportujący strzał przyznany na poz. 9 | 0.2 (obs), 2.2 (L7.TELE_PROG), Faza 4 |
| Usunięte opisy biegłości łuków/kusz moda (zostają vanilli) | 5 |
| Poprawki z przeglądu kodu: próg Szybkich sztuczek po zwrocie akcji z Drabinki, Teleport po wczytaniu save'a | 3.7, Faza 4 |
| Ukłon przy 0 Trikach (otwarty błąd, diagnoza) | 2.2 (L6.BOW_ZERO), 3.1, 3.2 |
| 15 poprawek opisów i tooltipów | 5 |
- Pak zbudowany po tym commicie: sprawdź datę `ArrowTrickster.pak` w `%LocalAppData%\Larian Studios\Baldur's Gate 3\Mods` względem daty commita.

---

## Faza 0: start (autor ok. 2 min, reszta automatycznie)
Autor:
1. Włącza grę i wczytuje swój **stary save z postacią AT** (ten, który wczoraj wieszał grę na 75%).
2. W konsoli SE wpisuje `!at_bridge on` i pisze w czacie „most włączony”.

Agent, automatycznie:
- [ ] **0.1 Wczytanie starego save'a bez awarii.**
  - Sprawdź, że w `G:\SteamLibrary\steamapps\common\Baldurs Gate 3\bin` nie przybyło nowych `CrashDump*.dmp`: porównaj ich liczbę i najnowszą datę z 202 plikami sprzed testu.
  - W `AT_ScriptLog.txt` szukaj linii `zdjety stary status AT_QUICK_ON` i `zdjeta stara pasywka AT_Curtain` (pojawiają się tylko, jeśli postać je miała).
- [ ] **0.2 Zrzut stanu.**
  - Uruchom `python -I tools/live_suite.py`. Bez `--safe` puszcza tylko `at_bridge status`, `!at_obs` i `at_test static`.
  - Przeczytaj `tmp/live/raport_*.md`. Sekcja ostrzeżeń spójności z obs pokazuje stare wpisy, braki względem progresji, Szybkie dłonie, ruch < 7,5 m, Obciążenie i tryby inne niż domyślne.
  - Zapisz rasę, ruch maks., poziom i multiklasę postaci.
- [ ] **0.3 `at_test static`:** oczekiwane FAIL 0 albo tylko FAIL „stara pasywka” do czasu respecu. Każdy inny FAIL zapisz.

## Faza 1: respec (autor)
- [ ] **1.1** Autor robi respec u Withersa i w wyborze B bierze **Oklaski + Bis**.
- [ ] **1.2** Agent, automatycznie: drugi `!at_obs` (`python -I tools/bridge.py send at_obs po_respecu`). Ostrzeżenia o progresji powinny zniknąć, a pasek ma mieć Podniesienie kurtyny (`AT_Curtain_Active`) z Oklasków. Jeszcze raz `at_test static`: FAIL 0.

## Faza 2: automatyczne testy z manekinami
Autor: zapisuje grę jako save testowy (np. `AT_TEST_1112`), staje w spokojnym miejscu z wolną przestrzenią przed postacią (3 manekiny), poza walką i dialogiem, i pisze w czacie „safe”.

Agent:
- [ ] **2.1** `python -I tools/live_suite.py --safe` (fazy obs, static, state, live, combo, w sumie ok. 10–25 min). Autor w tym czasie nic nie klika. Jeśli runner zgłosi „w walce” albo „dialog”, poproś autora o wyjście z walki lub dialogu. Runner sam ponawia próbę 6 razy co 20 s.
- [ ] **2.2** Z raportu (`tmp/live/raport_*.md`, sekcja „Surowe pomiary”) przepisz do wyników:
  - **`L6.MOVE` (ruch):**
    - przed Gwoździem ruch maks. = bieżący (np. 9/9);
    - po Gwoździu bieżący = przed − 3 m, a maks. bez zmian (np. 6/9);
    - na starcie następnej tury pełny ruch;
    - brak statusów `AT_AIMED_ROOTED/SLOWED` (decyzja autora 2026-12-11).

    `Osi.UseSpell` może nie pobierać ruchu. Wtedy pomiar kosztu jest ręczny (punkt 3.3).
  - **`L6.BOW_ZERO` (Ukłon przy 0 Trikach):** jakie warstwy kosztu są na postaci po Ukłonie, osobno przy wolnej i przy zużytej akcji. Hipoteza z przeglądu danych: obok `AT_BOW_FREE` wiszą jeszcze `AT_QUICK_COST_N` albo `AT_IN_SHADOW`, bo ich warunek `not HasStatus('AT_BOW_FREE')` liczy się tylko przy nałożeniu. Zapisz dokładną listę statusów `AT_*` i ich kolejność.
  - **`L6.ENCORE`:** brak bisu przy celu niegotowym, darmowy Prestiż przy gotowym.
  - **`L6.AIMED_KILL`:** cooldown Gwoździa zdjęty po zabójstwie.
  - **`L6.SHOCK`:**
    - rzut obronny widać w logu;
    - rozbrojenie manekina z bronią, albo SKIP i wtedy punkt 3.5;
    - utrudnienie, gdy cel jest bez broni.
  - **`L6.CORROSION`, `L6.MAIM`, `L6.OVATION`, `L6.CURTAIN`, `L6.FASTHANDS`, `L6.ACE_MISS`:** wynik i liczby.
  - **Uruchomienie:** `live_suite.py --safe` puszczaj w tle bez własnego limitu czasu (przebieg trwa 10–25 min). Runner zapisuje raport częściowy po każdym poziomie (`tmp/live/raport_*.md`), więc przerwanie nie gubi wyników.
  - **`L7.*` (nowe zmiany):** `L7.VANISH` (status, tury, Skradanie się, zdjęcie atakiem, teleport), `L7.PENALTY` (kara −1 w boostach i w rzucie), `L7.DOT_GROUPS` (`SG_Condition`, grupa Wyparowania), `L7.TELE_PROG` (spell na poz. ≥ 9), `L7.BRAVADO` (status po Przetasowaniu na postaci i sojusznikach), `L7.AIMED_MOVE` jeśli jest. Szczegóły i SKIP: sekcja „Automatyczny przebieg” w `docs/CHECKLISTA_TESTU_GRA.md`.
  - **`L6.TELE`:**
    - ST 1: wróg zostaje;
    - ST 99: wróg przeniesiony;
    - sojusznik przeniesiony.

    SKIP oznacza, że `UseSpell` nie przenosi postaci. Wtedy przejdź do Fazy 4.
- [ ] **2.3** Każdy FAIL z `live`/`combo` przepisz z liniami logu. Pojedynczy FAIL może być przypadkowy, bo przypadki są oznaczone jako flaky. Puść go raz jeszcze z filtrem: `python -I tools/live_suite.py --safe --tiers live,combo --filter <ID>`. Zapisz, czy się powtarza.

## Faza 3: ręczne sprawdzenia w walce (autor, agent czyta logi)
Przed walką agent włącza obserwację:
- `python -I tools/bridge.py send at_watch on` (koszt i blokada każdego rzutu do `AT_WatchLog.json`);
- `python -I tools/bridge.py send at_clog on` (dziennik walki do pliku).

Autor wchodzi w zwykłą walkę albo w walkę z manekinem (agent: `send at_spawn 1 --safe`).
- [ ] **3.1 Ukłon przy 0 Trikach, próba A (akcja wolna).**
  - Agent ustawia 0 Trików: `send at_res tricks 0` (`Tests/Diag.lua:148`).
  - Autor: Ukłon, potem patrzy na pasek. Odpisuje, które skille kosztujące Triki są **aktywne, a które szare** (podaje nazwy).
  - Agent, automatycznie: `send at_bow`. Zapisz linie `uklon[diag]` i listę warstw kosztu.
- [ ] **3.2 Ukłon przy 0 Trikach, próba B (akcja zużyta).**
  - Agent zeruje akcję i Triki: `send at_res action 0` i `send at_res tricks 0`. Autor nie musi atakować, robi tylko Ukłon. Dalej jak w próbie A. Jeśli zerowanie akcji z Lua nie odświeży progu Szybkich sztuczek, powtórz próbę ze zwykłym atakiem i zapisz różnicę: to też jest dana.
  - Rozstrzyga to hipotezę z 2.2: jeśli skille są szare, a `at_bow` pokazuje `AT_QUICK_COST_N` lub `AT_IN_SHADOW` obok `AT_BOW_FREE`, hipoteza jest potwierdzona.
- [ ] **3.3 Ruch po Gwoździu (ręcznie, z paska).**
  - Autor podaje ruch z paska przed Gwoździem (np. 9/9), potem rzuca Gwóźdź programu z paska i podaje ruch po nim. Oczekiwane: −3 m bieżącego, maks. bez zmian (6/9).
  - W następnej turze: pełny ruch.
  - Agent sprawdza w `AT_WatchLog.json` koszt `Movement` tego rzutu.
- [ ] **3.4 Gwóźdź po zabójstwie.** Autor dobija wroga Gwoździem i odpisuje, czy Gwóźdź jest od razu dostępny ponownie. Agent szuka w logu `aimed_reset` i wpisu „odnowienie” w dzienniku walki: status trwa teraz 6 s, więc powinien być widoczny.
- [ ] **3.5 Porażenie na wrogu z bronią (G2).** Zwykły wróg z bronią, Rozdanie: Porażenie albo Deszcz: Porażenie.
  - Agent automatycznie czyta rzut na Kondycję i ST z dziennika walki.
  - Autor odpisuje, czy wróg upuścił broń.
  - Jeśli rzutu w ogóle nie ma: agent `send at_shock fallback on`, autor powtarza próbę, potem agent `send at_shock fallback off`.
- [ ] **3.6 Bis Wielkiego finału.** Wielki finał przy wrogu gotowym do detonacji i przy niegotowym. Agent czyta `finale`/`encore` w `AT_TurnLog.json`.
- [ ] **3.7 Szybkie sztuczki po zwrocie akcji z Drabinki** (poprawka z przeglądu kodu). Akcja zużyta, potem 4. skill w ciągu (szczebel Drabinki zwraca akcję), potem kolejny skill z listy Szybkich.
  - Oczekiwane: skill idzie **za akcję**, bez dopłaty Trików.
  - Agent: `AT_WatchLog.json` (koszt) i linia `zwrot akcji (drabinka)` w logu.
- [ ] **3.8 As w rękawie.** Agent `send at_force miss once`, autor używa skilla w manekina i chybia. Potem trafia w ten sam cel. Oczekiwane: +1 Trik. Agent: `send at_ace`.
- [ ] **3.10 Wyparowanie** (poz. ≥ 14). Postać w zasięgu wroga, reakcja włączona.
  - Wróg trafia postać: reakcja się pojawia, postać znika i teleportuje się ok. 3 m. Agent czyta `vanish` w logu i status `AT_VANISHED` (`send at_snap`).
  - Wróg w swojej turze podchodzi: autor odpisuje, czy postać została wykryta (oczekiwane: tylko przy naturalnej 20 wroga; agent szuka rzutu Percepcji w dzienniku walki).
  - Autor pije miksturę albo się rusza: niewidzialność zostaje. Potem strzela: pierwszy strzał z ułatwieniem (agent: dziennik walki), status znika.
  - Bez ataku: status znika po 2 turach (agent: `at_snap` na starcie każdej tury).
- [ ] **3.11 Kara −1 do trafienia.** Autor najeżdża na rzut ataku Rozdania w dzienniku walki: jest −1 ze źródłem Atut. Zwykły atak bronią bez tej kary. Agent porównuje modyfikatory w `AT_CombatLog.json`.
- [ ] **3.9 Atak okazyjny** (opcjonalnie). Autor ma broń wręcz w ręce. Agent `send at_force oa --safe`. Jeśli reakcji nie ma, zapisz NIE DA SIĘ. Ręczny sposób jest w sekcji U checklisty.

## Faza 4: Teleportujący strzał
Sekcja T w `docs/CHECKLISTA_TESTU_GRA.md`, próby P1–P6.
- Spell jest przyznany w progresji na poz. 9 (commit b1632ea). `send at_tele give` tylko gdy postać ma poziom < 9.
- Kolejność: P5, P6 (bez manekinów), P3 (potrzebny save z martwym i powalonym towarzyszem; jeśli go nie ma, pomiń), na końcu P1, P2, P4 z manekinami (wymaga „safe”).
- **Automatycznie:** agent sam wysyła `at_tele spot`, `at_tele dc 1|99|reset`, `at_tele mode a|b`, `at_tele status` i czyta linie `tele:` z logu. Autor tylko celuje i klika.
- Tryb `c` wymaga zgody autora w czacie.
- Na końcu: `at_tele mode a`, `at_tele dc reset`; `at_tele remove` tylko jeśli użyto `give`.

## Faza 5: przegląd opisów (autor, ok. 3 min)
Autor najeżdża na tooltipy i potwierdza, że teksty są czytelne i bez `[1]` czy surowych tagów:
- Mistrzostwo sztuczek I–III;
- Wielki finał;
- Gwóźdź programu: opis nie mówi już o unieruchomieniu ani spowolnieniu, tylko o koszcie 3 m ruchu;
- Deszcz sztuczek;
- Przebicie;
- Zgaszone światło;
- Podniesienie kurtyny;
- Atut (zdanie o −1 do testu ataku);
- Brawura (status po Przetasowaniu);
- Wyparowanie (pasywka, reakcja, status: +50 do Skradania się, „Wykryje cię tylko naturalna 20”);
- ekran biegłości postaci: łuki i kusze z opisem z gry, bez wpisów moda.

Agent może sam sprawdzić w `AT_ScriptLog.txt`, czy przy starcie nie było błędów wczytywania loca ani statów (szukaj `error`, `Failed`, `Unknown`).

## Faza 6: zakończenie
- Agent: `send at_spawn clear`, `send at_force off`, `send at_watch off`, `send at_clog off`. Autor może wyłączyć most (`!at_bridge off`, tylko autor).
- Agent uzupełnia `docs/plan/wyniki_testow_2026-12-11.md`, na górze tabela wszystkich punktów, i podaje autorowi listę „do poprawki” dla głównej sesji.

## Czego nie da się zautomatyzować (zostaje autorowi)
- Wczytanie save'a, respec, decyzje w kreatorze i u Withersa.
- Stan przycisków na pasku (aktywny czy szary), bo serwer go nie widzi.
- Liczby ruchu z paska, gdy `UseSpell` w teście nie pobiera ruchu.
- Celowanie Teleportem w konkretne miejsca (ogień, kwas, przepaść) i wybór martwego towarzysza.
- Ocena oprawy wizualnej (efekty, dźwięki, tooltipy).
