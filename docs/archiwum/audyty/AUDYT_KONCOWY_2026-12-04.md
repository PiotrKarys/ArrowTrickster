# Końcowy audyt porównawczy Arrow Trickster (2026-12-04)

Stan repo: HEAD `083a25f` + zmiany niezacommitowane (`BuildInfo.lua`, `GUI/AT_Icons.lsx`, `tools/vanilla_top_model.py`; nowe: `docs/BALANS_v6.md`, `docs/ZLOZONOSC.md`, `tools/balance_v6.py`, `tools/complexity_model.py`, analiza balansu w `docs/audyty/`).
Zakres: trzy dokumenty w `docs/audyty/`, weryfikacja w repo, walidatory uruchomione dziś. Gry nie uruchamiałem, nic w repo nie poprawiałem (jedyny nowy plik to ten raport).

**Źródła:**
- **[A]** `Audyt_Klasy_Arrow_Trickster.md`: analiza manifestu archiwum zip (nazwy i rozmiary plików, bez treści) plus benchmarki D&D/BG3 z zewnątrz.
- **[B]** `Raport_audytowy_Arrow_Trickster_2026-12-04.md`: odczyt kodu, danych i dziennika, snapshot `b405facf56` z repo `classoutside`, „progresja v5”.
- **[C]** `Arrow Trickster  wstępna analiza balansu.md`: dokumenty, staty i model balansu na commicie `083a25f` (obecny HEAD), bez Lua.

Dowody własne (uruchomione 2026-12-04):
- `gen_registry --check`: 11 plików, 0 różnic.
- `check_mod`: PASS (231 wpisów, loca EN 222 / PL 222, 102 UUID, 42 UUID efektów).
- Testy offline: `static` 1282 PASS / 0 FAIL, `state` 1187 PASS / 0 FAIL.

---

## Trzy pytania na start

**1. W jakim rzeczywistym stanie jest projekt?**
Klasa jest kompletna w danych i w kodzie: poziomy 1–20, loca EN/PL w komplecie, generatory, bramka `check_mod`, tryb wydania bez narzędzi deweloperskich. Testy statyczne i offline przechodzą. Ale **obecna wersja nie była ani razu uruchomiona w grze**. Ostatni log z gry (`AT_ScriptLog.txt`) jest z 2026-12-04 00:27. Później weszły trzy commity, które przebudowały klasę: `9e01f52` o 08:08 (bez rang, kubek DoT-ów, nowa Salwa), `21a9fe8` o 14:03 i `083a25f` o 15:32 (tooltipy, animacje, usunięty AutoEquip). Checklista testu w grze ma 66 niezaznaczonych pozycji i 0 zaznaczonych. Pak wydania v2.0 nie istnieje (w `release/` leży tylko `ArrowTrickster_v1.0.pak`).

**2. Największe zalety i zagrożenia.**
Zalety:
- Inżynieria rzadko spotykana w modach BG3: jedno źródło prawdy (rejestr i `stats_src`), generowane staty i Lua, walidator z kilkudziesięcioma regułami, około 2500 przypadków testów offline, odłączalna diagnostyka.
- Dyscyplina zasad: prefiks `AT_`, każda mechanika ma jednego właściciela, zero globali.

Zagrożenia:
- Rdzeń klasy, czyli **kubek DoT-ów**, stoi na niepotwierdzonym zachowaniu silnika: czy ponowne nałożenie statusu ustawia nowy czas (`DebuffRoll.lua:355`, `-- VERIFY`).
- Integracja z silnikiem zależy od timingu: opóźnienia 600 i 1500 ms, `pending`, zdarzenia statusów z czasem 0 (VERIFY F13).
- W kodzie i statach jest 110 znaczników `VERIFY`.
- Strzelec wyborowy +10 na skillach może rozbić balans (niesprawdzone).
- Opis wydania deklaruje tryb Honor i multiclass bez testu.

**3. Co musi się wydarzyć, żeby uznać projekt za ukończony?**
1. Zbudować `build.ps1 -Release v2.0` i sprawdzić zawartość paka.
2. Przejść w grze checklistę (`docs/CHECKLISTA_TESTU_GRA.md`, sekcje B, E, F) na tym paku, w tym kubek, Salwę na grupie, Tarczę, Mistrzostwo I–III, wybory 3/9/13 i wczytanie save'a.
3. Rozstrzygnąć Strzelca wyborowego +10.
4. Poprawić znane fałszywe teksty (tooltip Tempa).
5. Przetestować tryb Honor i multiclass albo usunąć te deklaracje z opisu.
6. Wydać z czystego, zacommitowanego stanu.

---

## 1. Executive Summary

Projekt jest technicznie dojrzały i kompletny funkcjonalnie, ale **niezweryfikowany w środowisku docelowym po ostatniej przebudowie**. Brakujące rzeczy to praca weryfikacyjna, nie budowa:
- test w grze aktualnego buildu,
- jedno rozstrzygnięcie balansowe (Strzelec wyborowy),
- jedna poprawka tekstu (Tempo),
- porządek w nieaktualnych dokumentach.

Z trzech audytów **[B] jest najbardziej rzetelny technicznie**, ale opisuje stan sprzed kilku poprawek z tego samego dnia. **[C] jest najbardziej aktualny** (ten sam commit co HEAD) i trafnie wskazał dwa realne problemy, których pozostali nie zauważyli. **[A] ma najniższą wartość dowodową**: autor sam przyznaje, że nie czytał treści plików. Jego ryzyka techniczne są albo nieaktualne, albo już rozwiązane, a rekomendacje projektowe (podklasy) przeczą decyzjom autora.

**Status: NOT READY** (uzasadnienie na końcu). Droga do wydania jest krótka i dobrze zdefiniowana.

## 2. Ogólny stan projektu

| Obszar | Stan | Dowód |
|---|---|---|
| Dane klasy (staty, listy, progresja 1–20) | kompletne, spójne | `check_mod` PASS; `Progressions.lsx` ma wiersze do 20 (wybory na 3/9/13: `:41-45`, `:100-103`, `:138-141`) |
| Lua (23 mechaniki + QoL_ProgressionSync) | kompletne | `BootstrapServer.lua:11-34`; każdy plik z `-- OWNS:` |
| Testy offline | zielone | static 1282/0, state 1187/0 (dziś) |
| Tryb wydania | zaimplementowany | `BootstrapServer.lua:27-30`, `build.ps1:52-58`, bramka `build.ps1:117` |
| Test w grze | **brak dla obecnej wersji** | ostatni log 2026-12-04 00:27 sprzed `9e01f52`; checklista: 66 pozycji `[ ]` |
| Pak wydania v2.0 | **nie istnieje** | `release/` zawiera tylko `ArrowTrickster_v1.0.pak`; zainstalowany pak 16:38 to build deweloperski (`BuildInfo.release = false`) |
| Balans | model v6 istnieje, **niezacommitowany** | `tools/balance_v6.py`, `docs/BALANS_v6.md` (`??` w `git status`) |
| Opis wydania | szkic gotowy | `docs/WYDANIE_v2.0.md`, `meta.lsx` 2.0.0.0 |

## 3. Porównanie trzech analiz

### 3.1. Analiza każdego źródła

| | [A] Audyt klasy | [B] Raport audytowy | [C] Analiza balansu |
|---|---|---|---|
| **Obszary** | architektura z manifestu, tożsamość fabularna, D&D 5e, meta BG3 (Honor), koncepcje podklas | progresja, koszty, ryzyka balansu skill po skillu, dokumentacja, narzędzia deweloperskie, zależności, multiclass, timing zdarzeń, plan testów | model balansu, krzywa mocy, wybory A/B, nadmiar skilli, multiclass, tooltip Tempa, Strzelec wyborowy |
| **Metoda** | rozmiary plików i nazwy modułów; wnioski z nazw („Bow.lua może znaczyć ukłon albo łuk”); benchmarki zewnętrzne | odczyt danych i Lua, dziennik decyzji; oznaczenia „potwierdzone / ryzyko / do gry” | odczyt dokumentów i statów, własna uproszczona symulacja kubka, liczby z modelu autora |
| **Mocne strony wskazane** | pipeline, testy, modele balansu | tożsamość, modułowość, rejestr, testy offline | spójny model, przemyślana ekonomia Tricków, dokumentacja decyzji |
| **Słabe strony wskazane** | statusy jako maszyna stanów, próba w paku, Tests/ w paku, dokumentacja, „omni-klasa” | Odskok na 1, Tarcza, Salwa, Detonator, ekonomia akcji, model v4 nieaktualny, dokumentacja, narzędzia w wydaniu, Strażnik bez reakcji, „mój debuff” bez źródła | model nieaktualny, Rytm 3–8, Gwóźdź dominuje, wybory nie są wyborami, Bis najmocniejszy, Detonator skrajny, Strażnik przeczy Detonatorowi, tooltip Tempa, multiclass `Level`, Strzelec +10 |
| **Pominięte** | cała treść plików, testy w grze, loca, konkretne liczby | balans z modelem v6 (nie istniał), loca (tooltip Tempa), Strzelec wyborowy | Lua (świadomie), tryb wydania, kompatybilność, save/load |
| **Twierdzenia bez dowodów** | korytarz DPR Honor (11–14 / 24–35 / …): brak źródła i modelu w dokumencie; tezy o Patch 8 (Arcane Archer 4→7→10 strzał, Aura of Murder); „ucina złożoność o 39–61%”; przypisanie modułów do „filarów” po nazwach | nieliczne; pułap Detonatora ok. 212 to rachunek, poprawnie opisany jako teoretyczny | tabela kubka to uproszczona symulacja (sam to zaznacza); liczby % pochodzą z modelu v4 |
| **Aktualność** | **niska**: `AT_PROBE_Card.txt` usunięty (`at_registry.json:124`), `QoL_AutoEquip.lua` usunięty (`decyzje_i_zmiany.md`, obszar 5), Tests/ wycinane w `-Release` | **średnia**: snapshot spoza tego repo (`git cat-file b405facf56` = brak obiektu); Salwa opisana sprzed decyzji B3 (dziś strzały 2. i 3. mają rzut ataku, `Volley.lua:7-9`); narzędzia w wydaniu już rozwiązane; model v4 już zastąpiony przez v6 (niezacommitowany) | **wysoka**: ten sam commit; nieaktualna tylko w tym, że cytuje model v4, a model v6 powstał później |

### 3.2. Macierz zagadnień

Legenda: ✔ dokument zgłasza, — nie zgłasza. Werdykt = mój, po sprawdzeniu repo.

| # | Zagadnienie | A | B | C | Werdykt | Dowód |
|---|---|---|---|---|---|---|
| 1 | Brak testu obecnej wersji w grze | — | ✔ | ✔ (pośrednio) | **POTWIERDZONE, krytyczne** | log gry 00:27 vs commity 08:08–15:32; checklista 66× `[ ]` |
| 2 | Model balansu nieaktualny (v4) | ✔ (pośrednio) | ✔ | ✔ | **CZĘŚCIOWO NIEAKTUALNE**: `balance_model.py` dalej v4 (`:21` `DOT_DIE=[2.5]`, `:130` Echo), ale `balance_v6.py` + `BALANS_v6.md` liczą v6, tylko są niezacommitowane | `git status` |
| 3 | Narzędzia deweloperskie / Tests/ w wydaniu | ✔ | ✔ | — | **NAPRAWIONE w kodzie, NIEPRZETESTOWANE** | `BootstrapServer.lua:27-30`, `build.ps1:56-58,117` |
| 4 | Próba `AT_PROBE_Card` w paku | ✔ | — | — | **NIEAKTUALNE** | brak pliku w `stats_src` i `Generated/Data`; `at_registry.json:124` |
| 5 | Tooltip Tempa kłamie o Strażniku | — | — | ✔ | **POTWIERDZONE** | `english.xml:65`, `polish.xml:65` vs `Sentinel.lua:2` („Bez wplywu na Tempo”), w `Tempo.lua` brak odwołań do Strażnika |
| 6 | Kubek stoi na VERIFY (ponowne nałożenie) | — | ✔ (timing) | ✔ | **POTWIERDZONE, krytyczne do testu** | `DebuffRoll.lua:355` |
| 7 | Strzelec wyborowy +10 na skillach | — | — | ✔ | **POTWIERDZONE jako niezweryfikowane** | `PLAN_PO_AUDYCIE.md` obszar 2 (decyzja: sprawdzić w grze) |
| 8 | Multiclass: `Level` = poziom postaci | — | ✔ (test) | ✔ | **POTWIERDZONE, decyzja autora** („zostaw”) | `Spell_Projectile.txt:139,160` (`1d8+Level+…`); `PLAN_PO_AUDYCIE.md` odp. 10 |
| 9 | Odskok na poz. 1 | — | ✔ | — | **POTWIERDZONE, zamierzone** | `Progressions.lsx:13`, `Passive.txt:86` |
| 10 | Strażnik bez kosztu reakcji | — | ✔ | — | **POTWIERDZONE, zamierzone** | `Interrupt.txt:21` (`AT_Tricks:2`), `Sentinel.lua:4` |
| 11 | Strażnik zdejmuje debuffy (niszczy pracę pod Detonator) | — | — | ✔ | **POTWIERDZONE, zamierzone; spór projektowy** | `Sentinel.lua:6` |
| 12 | Tarcza: wspólna pula temp HP, zapis wprost | — | ✔ | — | **POTWIERDZONE ryzyko; sprzeczne komentarze** | `Shield.lua:4` („sprawdzony w grze w starej klasie”) vs `:139` („ZAPIS niepotwierdzony”) |
| 13 | Salwa: dodatkowe strzały bez rzutu ataku | — | ✔ | — | **NIEAKTUALNE**: dziś rzut k20+Zr+biegłość | `Volley.lua:7-9` |
| 14 | Salwa: 2. i 3. strzała ignorują premie (magia łuku, Łucznictwo, Rytm) | — | — | — | **POTWIERDZONE, zaakceptowane**, w znanych ograniczeniach | `PLAN_PO_AUDYCIE.md` odp. 2; `WYDANIE_v2.0.md` |
| 15 | Nieaktualne dokumenty i komentarze | ✔ | ✔ | — | **POTWIERDZONE** | lista w §4 |
| 16 | Rytm słaby na 3–8 | — | ✔ (historycznie) | ✔ | **POTWIERDZONE modelem v6**: Rytm 61% top4 (1 cel, 1–8) | `BALANS_v6.md`, tabela „Pasma” |
| 17 | Wybory A/B to tylko kolejność odblokowań | — | ✔ | ✔ | **POTWIERDZONE** (A: 3 i 9, B: 3, 9, 13) | `Progressions.lsx:45,103,141` |
| 18 | Bis najmocniejszy wybór | — | — | ✔ | **POTWIERDZONE modelem v6**: +14–25% na 1 celu, +37–62% na grupie | `BALANS_v6.md` |
| 19 | AT za mocny na grupie | — | ✔ (Salwa) | ✔ (kubek) | **POTWIERDZONE modelem v6**: 123–157% top4 (3 wrogów), choć model sam zaznacza zawyżenie | `BALANS_v6.md` |
| 20 | Słabe poz. 2 i 5–6 | — | — | ✔ (2–3) | **POTWIERDZONE modelem v6**: poz. 2 = 58% (1 cel), 5–6 = 73–74% | `BALANS_v6.md` |
| 21 | Detonator: skrajności (0 użyć albo ok. 200) | — | ✔ | ✔ | **WIARYGODNE, do gry**; model v6 liczy Prestiż, ale pomija zabójstwa | `BALANS_v6.md` „Pominięte” |
| 22 | Obciążenie poznawcze / „omni-klasa” | ✔ | ✔ (pośrednio) | ✔ | **POTWIERDZONE pomiarem**: 10 liczników (1–8) i ok. 20 (9–20) vs 2–8 u topek; 3,7–4,2 decyzji na turę | `docs/ZLOZONOSC.md` |
| 23 | Podklasy / podział na archetypy | ✔ | — | — | **SPRZECZNE z decyzją autora** („Bez podklas”, CLAUDE.md) | — |
| 24 | ULC nie jest twardą zależnością | — | ✔ | ✔ | **ZAMIERZONE**, opisane | `meta.lsx:31` |
| 25 | Multi-hit + Arcane Acuity, DRS, podwójne kusze ręczne | ✔ | — | — | **W WIĘKSZOŚCI ZŁAGODZONE**: dodatkowe strzały Salwy to statusy, nie ataki bronią; funktory broni tylko na 1. strzale; zwykły atak +1 Trick raz na rundę; **NIEPRZETESTOWANE** w grze | `Volley.lua:3-9`, `WYDANIE_v2.0.md` |
| 26 | Stan trwały (PersistentVars / UserVariables) | ✔ | — | — | **NIE DOTYCZY**: stan w ModVars `AT_State` | `Core/Util.lua` (CLAUDE.md) |
| 27 | „Mój debuff” = dowolny status AT | — | ✔ | — | **POTWIERDZONE, zamierzone** (decyzja B5); opis „twój” lekko mylący przy dwóch AT | `Sentinel.lua:8` |
| 28 | Deklaracja Honor i multiclass w opisie bez testu | — | — | ✔ (multiclass) | **POTWIERDZONE** | `WYDANIE_v2.0.md`, wymagania; sekcja E checklisty niewykonana |
| 29 | Pak wydania v2.0 nie zbudowany | — | ✔ | — | **POTWIERDZONE** | `release/` |
| 30 | Niezacommitowane zmiany przed wydaniem | — | — | — | **POTWIERDZONE** (nikt nie zgłosił) | `git status` |
| 31 | `BALANS_v6.md` błędnie podaje poziom wyboru B | — | — | — | **POTWIERDZONE** (nikt nie zgłosił): „z poz. 6 (Bis…)”, a progresja ma 3 | `BALANS_v6.md:41` vs `Progressions.lsx:45` |
| 32 | `ZLOZONOSC.md` bierze aktywacje AT z modelu v4 | — | — | — | **POTWIERDZONE** (nikt nie zgłosił) | `ZLOZONOSC.md`, tabela „Metoda” (`balance_model.py --v4 -v`) |

### 3.3. Kategorie macierzy

- **Wspólne dla wszystkich trzech:** praktycznie tylko nieaktualny model balansu (#2) i obciążenie poznawcze (#22). Pierwsze dziś jest już częściowo nieaktualne.
- **Zgłoszone przez dwa:** #1, #3, #15, #16, #17, #19, #21, #24.
- **Zgłoszone przez jeden:** A: #4, #23, #25, #26. B: #9, #10, #12, #13, #27, #29. C: #5, #7, #11, #18, #20.
- **Nie zauważył nikt:** #30, #31, #32, sprzeczne komentarze Tarczy (#12, część), 110 znaczników VERIFY.
- **Oceny rozbieżne:**
  - Salwa: [B] widzi ryzyko przewagi, [A] ryzyko Acuity. Model v6 potwierdza przewagę na grupie, ale głównie przez Bis i kubek, nie przez liczbę strzał.
  - Odskok: [B] nazywa go „największym bonusem defensywnym”, [C] go pomija, model v6 obrony nie liczy. Nierozstrzygnięte.
- **Rekomendacje wzajemnie się wykluczające:**
  - [A] „rozbić na rdzeń + 3 podklasy”, [B] „nie dodawać mechanik, najpierw pomiar”, [C] „ciąć i scalać skille (Przebicie/Salwa/Seria, Przetasowanie)”.
  - [C] „przenieść drugą opcję A z 9 na 6/7” vs [B] „nie zmieniać selektorów tylko dlatego, że obie opcje są dostępne”.
  - [C] „naprawić Rytm dochodem na turę” vs decyzja autora („wersja boosted zostaje”, `BALANS_v6.md`).
- **Bez wystarczającego potwierdzenia:** korytarz DPR i tezy o meta po Patchu 8 z [A], pułap Detonatora z [B] (rachunek poprawny, osiągalność nieznana), tabela kubka z [C] (uproszczona).
- **Już naprawione lub nieaktualne:** #3 (w kodzie), #4, #13, AutoEquip z [A], Tests/ z [A].

## 4. Zbiorcza lista potwierdzonych problemów

| ID | Problem | Waga | Dowód |
|---|---|---|---|
| K1 | Obecna wersja (po `9e01f52`) nie była uruchomiona w grze | krytyczna | `AT_ScriptLog.txt` 00:27; checklista 0/66 |
| K2 | Kubek DoT-ów zależy od niepotwierdzonego zachowania silnika | krytyczna (rdzeń klasy) | `DebuffRoll.lua:355` |
| K3 | Pak `-Release v2.0` nie zbudowany, bramka wydania nieprzetestowana | krytyczna dla wydania | `release/`, `build.ps1:117` |
| W1 | Tooltip Tempa (EN i PL) opisuje usuniętą zasadę Strażnika | wysoka (fałsz w UI) | `english.xml:65`, `polish.xml:65` |
| W2 | Strzelec wyborowy +10 na skillach niezweryfikowany; jeśli działa, Gwóźdź programu staje się przepałem | wysoka (balans) | `PLAN_PO_AUDYCIE.md` obszar 2 |
| W3 | Opis wydania deklaruje Honor i multiclass bez testu | wysoka (obietnica wobec graczy) | `WYDANIE_v2.0.md` „Wymagania” |
| W4 | Tarcza: zapis `TemporaryHp` z komentarzami „sprawdzony” i „niepotwierdzony”; wspólna pula temp HP | średnia | `Shield.lua:4`, `:138-139`, `:41-46` |
| S1 | Nieaktualne dokumenty i komentarze opisujące v4 | średnia (ryzyko dla kolejnych sesji) | `STAN_PROJEKTU.md:3-5`; `projekt_progresji.md:1` i `:148` („AKTUALNA” przy v4 i v6); `at_registry.json:2`; `BootstrapServer.lua:2`; `Sentinel.lua:2`; `Spell_Projectile.txt:179` („poz. 5”); `WYDANIE_v1.0.md`, `AUDYT_DO_ZROBIENIA.md`, `BALANS_v4.md` bez oznaczenia jako historia |
| S2 | Model v6 i analiza złożoności niezacommitowane; `BALANS_v6.md:41` podaje zły poziom wyboru B; `ZLOZONOSC.md` liczy aktywacje z modelu v4 | średnia | `git status`; patrz #31, #32 |
| S3 | 110 znaczników `VERIFY` bez listy, które już rozstrzygnięto | średnia | grep `VERIFY` w Lua i `stats_src` |
| S4 | Drzewo robocze brudne (3 zmienione pliki, 5 nowych) | średnia (powtarzalność wydania) | `git status` |
| N1 | Rozmiar dokumentacji: 56 plików w `docs/`, `decyzje_i_zmiany.md` 424 KB / 2733 linie | niska | `ls docs`, `wc` |
| B1–B6 | Balans: poz. 2 = 58% top4, 5–6 = 73–74%; Rytm 3–8 = 61%; Bis dominuje; grupa 123–157%; Strażnik przeczy Detonatorowi; wybory A/B to kolejność | decyzje autora, nie błędy | `BALANS_v6.md`; `Progressions.lsx`; `Sentinel.lua:6` |

## 5. Mocne strony
- **Jedno źródło prawdy.** Rejestr i `stats_src` → generatory, a `gen_registry --check` blokuje ręczne edycje.
- **`check_mod` jako bramka buildu.** Pilnuje loca 1:1, UUID, efektów, `OWNS`, list „mój debuff” w danych (D8) i pułapek silnika.
- **Rozdział danych i logiki** zgodny z zasadami (koszt widoczny w danych, zwroty w Lua). Mechaniki mają po jednym właścicielu.
- **Testy** w trzech warstwach: offline static i state, live/combo przez most, symulacje. Do tego wyrocznia kosztu `!at_watch`.
- **Tryb wydania z twardą weryfikacją zawartości paka** (`build.ps1:117`).
- **Udokumentowane decyzje i ryzyka.** Każde VERIFY ma plan testu, a ryzyka silnika są w CLAUDE.md.
- **Model balansu v6 (Monte Carlo) z odwołaniami plik:linia** i scenariuszami 1 cel / grupa / boss. Analiza złożoności to rzadkość w modach.

## 6. Słabe strony
- Brak dowodu działania obecnej wersji w grze. Cała jakość jest dziś „statyczna”.
- Zależność od timingu zdarzeń silnika (opóźnienia, `pending`, statusy z czasem 0). Testy offline tego nie pokażą, co sama atrapa ma opisane (audyt D8).
- Złożoność walki znacznie powyżej vanilli (`ZLOZONOSC.md`). To świadomy wybór, ale ryzyko odbioru.
- Dryf dokumentacji: dokumenty „aktualne” wskazują v4 (włącznie z `CLAUDE.md` → `STAN_PROJEKTU.md`).
- Krzywa mocy nierówna: dołek na 2 i 5–6, przewaga na grupie.

## 7. Ocena kategorii (0–5)

Kryterium ogólne: 5 = wzorcowe i zweryfikowane w działaniu, 4 = bardzo dobre z drobnymi brakami, 3 = poprawne z istotnymi lukami, 2 = istotne braki, 1 = poważne braki, 0 = brak. „Brak danych” tam, gdzie ocena wymaga gry.

| # | Kategoria | Ocena | Argumenty i mocne strony | Słabe strony i do poprawy |
|---|---|---|---|---|
| 1 | Architektura | **4** | warstwy Core → Mechanics → Tests, rejestr generowany, szyny `TC.Subscribe`, stan w ModVars, OWNS | wiele mechanik spina się przez zdarzenia statusów i timery; wysoki „promień rażenia” zmian w TurnCounter (wiele subskrybentów) |
| 2 | Jakość implementacji | **4** | zero globali, `pcall` w routerze, cache, debounce (audyt D2–D4 naprawione), testy funkcji czystych | 110 VERIFY; sprzeczne komentarze (Tarcza); komentarze v4 |
| 3 | Spójność danych | **4** | `gen_registry --check` 0 różnic, loca 222/222, 102 UUID, listy z flag | fałszywy tooltip Tempa (W1); `check_mod` nie sprawdza treści tekstu |
| 4 | Integracja komponentów | **3** (statycznie) / runtime: brak danych | kolejność ładowania jawna (`BootstrapServer.lua`), testy integracyjne state | kubek, Salwa i Tarcza zależą od zachowania silnika; nic po przebudowie nie przeszło przez grę |
| 5 | Kompatybilność | **brak danych** (statycznie 4) | prefiks `AT_`, brak nadpisań vanilli, zależności GustavDev/GustavX, SE v33 w `Config.json` | Honor, multiclass, ULC 13–20, inne mody: nic nieprzetestowane na v2.0 |
| 6 | Stabilność | **brak danych** (kod 3) | obsługa wczytania w walce, reset znaczników, sprzątanie po walce | brak sesji gry na obecnym buildzie; mechanizmy timerów i `pending` niesprawdzone |
| 7 | Wydajność | **3**, bez pomiaru | router O(1) w Events, mniej zapisów ModVars, diagnostyka wyłączana w wydaniu | żadnego pomiaru w grze (np. długa walka, 10+ wrogów) |
| 8 | Łatwość rozwoju | **4** | checklista skilla, generatory, makra list, testy na `T.Hook` | złożoność reguł walki utrudnia ocenę skutków nowego skilla |
| 9 | Utrzymywalność | **3** | narzędzia i bramki | 56 dokumentów, dziennik 424 KB, dryf „aktualnej” wersji w kilku miejscach |
| 10 | Dokumentacja | **3** | dziennik decyzji, checklista testu, szkic Nexusa EN/PL, model balansu z plik:linia | dokumenty stanu nieaktualne (S1), model v6 niezacommitowany (S2) |
| 11 | Kompletność techniczna | **4** | poz. 1–20, loca EN/PL, ikony, animacje, tryb wydania | animacja Salwy per wariant nierobiona (świadomie); pak v2.0 nie istnieje |
| 12 | Gotowość do wydania | **2** | wszystko statyczne zielone, szkic wydania gotowy | K1–K3 otwarte, W1–W3 otwarte |

## 8. Nierozstrzygnięte kwestie
1. Czy ponowne nałożenie statusu DoT ustawia nowy czas (od tego zależy cały kubek)? `DebuffRoll.lua:355`.
2. Czy zdarzenie `StatusApplied` przychodzi dla statusów z czasem 0 (F13)? Wiele mechanik (Moc, zadania DoT, zwykły atak +1) na tym stoi. Stara klasa działała na tym wzorcu, ale nowa nie była testowana.
3. Czy `CharacterWeaponDamage(10)` Strzelca wyborowego działa na `DealDamage` ze stałą kością?
4. Czy zapis `Health.TemporaryHp` jest trwały i poprawnie sprzątany (Tarcza) przy innych źródłach temp HP?
5. Czy Strażnik bez kosztu reakcji zachowuje się poprawnie w UI przerwań (R10: tylko z bliska?).
6. Realny sufit i częstość Prestiżu (Detonatora) w normalnych walkach.
7. Czy klasa zachowuje się poprawnie w trybie Honor i w multiclass (deklarowane w opisie).
8. Decyzje projektowe autora: dołek poz. 2 i 5–6, Rytm 3–8, dominacja Bis, przewaga na grupie, Strażnik vs Detonator, wybory A/B jako kolejność. Model v6 mówi „wersja boosted zostaje”: to trzeba potwierdzić jako decyzję, nie zostawić jako cichą konsekwencję.
9. Czy deklaracja „Odskok na 1” jest świadomie wliczona w obronę (model v6 pomija obronę)?

## 9. Audyt gotowości do wydania

| Element | Status | Uzasadnienie |
|---|---|---|
| Kompletność wymaganych plików | **VERIFIED** (statycznie) | `check_mod` PASS: staty, loca, ikony atlasu, progresja, listy |
| Metadane i konfiguracja | **VERIFIED** (statycznie) | `meta.lsx` 2.0.0.0, `PublishVersion` 2.0.0.0, `Config.json` SE 33, `ModTable` |
| Identyfikatory i odwołania | **VERIFIED** (statycznie) | 102 UUID, 42 UUID efektów, loca 222/222 |
| Rejestracja komponentów (ładowanie w grze) | **NOT TESTED** | wymaga uruchomienia; ostatnie uruchomienie sprzed przebudowy |
| Zależności i konflikty | **NOT TESTED** (runtime); statycznie OK | prefiksy `AT_`; brak testu z innymi modami klas na v2.0 |
| Instalacja i struktura paka wydania | **NOT TESTED** | pak `-Release v2.0` nie istnieje; bramka `build.ps1:117` nieuruchomiona dla v2.0 |
| Aktualizacja istniejącej instalacji | **NOT APPLICABLE** | v1.0 nigdy nie była publiczna (decyzja autora, `decyzje_i_zmiany.md`); brak save'ów z AT |
| Zachowanie po ponownym uruchomieniu / wczytaniu save'a | **NOT TESTED** | sekcja E i F checklisty niewykonana |
| Działanie w środowisku docelowym | **NOT TESTED** | brak logów z gry po `9e01f52` |
| Dokumentacja użytkownika | **FAILED** | tooltip Tempa fałszywy (W1); opis deklaruje Honor i multiclass bez testu (W3) |
| Wersjonowanie i dystrybucja | **FAILED** (na dziś) | drzewo robocze brudne, brak taga, brak paka v2.0; numer wersji poprawny |

## 10. Dług techniczny

**Zachować:**
- rejestr i generatory, `check_mod` jako bramkę, rozdział danych i Lua z OWNS,
- tryb `-Release` z weryfikacją listingu,
- most plikowy z białą listą, `!at_watch` jako źródło prawdy o koszcie,
- model v6 (po zacommitowaniu).

**Uprościć (opcjonalnie, po wydaniu):**
- Dokumentację: `docs/archiwum/` dla v1–v5, BV2, pakietów 2–5, audytów 12-01 i `WYDANIE_v1.0`. Jeden żywy dokument stanu.
- `decyzje_i_zmiany.md`: zamrozić historię do pliku archiwalnego i prowadzić nowy log od v2.0.
- `balance_model.py` (v4): oznaczyć jako historyczny albo usunąć po zacommitowaniu v6. Dwa modele to duplikacja.

**Przebudować:** nic nie wymaga przebudowy przed wydaniem. Jeśli K2 wypadnie źle w grze, kubek trzeba będzie oprzeć na jawnym zdjęciu i ponownym nałożeniu statusu z czasem z Lua. To jedyna potencjalnie architektoniczna zmiana.

**Niepotrzebne duplikacje:** dwa modele balansu; dwa szkice wydania (v1.0 nieaktualny); wiele dokumentów audytowych z nakładającym się zakresem (`AUDYT_2026-12-01`, `AUDYT_2026-12-04`, `AUDYT_DO_ZROBIENIA`, `AUDYT_PYTANIA_OTWARTE` i trzy w `audyty/`).

**Nadmierne skomplikowanie:** reguły walki (ok. 20 liczników stanu na 9–20). To decyzja projektowa, nie dług kodu. Technicznie największy koszt to wzajemne zależności QuickTricks / Bow / Shield / TurnCounter / Ladder (warstwy kosztu, [B] §5.6).

**Problemy przy rozbudowie:**
- każdy nowy skill wpływa na Show, Drabinkę, Tarczę i Szybkie sztuczki naraz, więc wymaga przeliczenia modelu v6;
- zmiany w TurnCounter mają wielu subskrybentów;
- nowe zdarzenia statusów obciążają router Events.

**Ulepszenia bez nadmiernej złożoności:**
- reguła `check_mod`, która wiąże tekst loca z markerem decyzji (np. słowa „Sentinel/Strażnik” w opisie Tempa = FAIL), albo prostszy test „opis wymienia mechanikę X, a Lua mechaniki nie importuje”;
- lista VERIFY generowana skryptem z kolumną „rozstrzygnięte / test / plik:linia”;
- `build.ps1 -Release` odmawiający builda przy brudnym drzewie.

**Konieczne:** K1–K3, W1–W3, S4. **Opcjonalne:** S1–S3, N1, pozostałe uproszczenia.

## 11. Plan działań P0–P3

### P0: blokujące wydanie

| # | Co | Dlaczego | Czego dotyczy | Co może naruszyć | Jak potwierdzić | Niezależne? |
|---|---|---|---|---|---|---|
| P0.1 | Zbudować `build.ps1 -Release v2.0` (gra wyłączona) i sprawdzić listing paka | brak artefaktu; bramka wydania nieużyta (K3) | `build.ps1`, `release/` | nic w źródłach | build bez błędu; listing bez `Tests/` i `Bridge.lua`; `BuildInfo.release = true` | tak (najlepiej po S4) |
| P0.2 | Test dymny wydania: sekcja E checklisty (brak `[AT]` w konsoli, `!at_*` nieznane), nowa postać poz. 1 | tryb wydania nie był uruchomiony | pak v2.0 | — | konsola SE bez linii `[AT]`; klasa w kreatorze; łuk i sztylet | po P0.1 |
| P0.3 | Pełny test w grze na buildzie deweloperskim z tego samego commita: checklista B (1→3→5→10→20), E, F | K1: obecna wersja nie była w grze | całość | ewentualne poprawki dotkną Lua i staty | `AT_ScriptLog.txt`, `AT_TestReport.json`, `!at_watch`; 0 krytycznych uwag | tak (równolegle z P0.1) |
| P0.4 | W ramach P0.3 priorytetowo: kubek (I→1, +1, awans II/2, Bis, maks. V/4), Salwa na 3–5 wrogach, Tarcza z innym temp HP i po walce, Mistrzostwo I→II→III, wybory 3/9/13 (13 z ULC), wczytanie save'a w walce | K2 i W4: rdzeń na VERIFY | `DebuffRoll.lua`, `Volley.lua`, `Shield.lua`, progresja | jeśli kubek nie działa: przebudowa `CupApply` | `GetStatusTurns` po nałożeniu = oczekiwany czas; temp HP po walce = tylko część nie-Tarczy | część P0.3 |
| P0.5 | Strzelec wyborowy na Rozdaniu i Gwoździu: czy +10 wchodzi (dziennik walki) | W2: możliwy przepał | `Spell_Projectile.txt` | decyzja balansu (np. blokada `CharacterWeaponDamage` na skillach) | dziennik walki: obrażenia z i bez Strzelca | część P0.3; decyzja autora po wyniku |
| P0.6 | Honor i multiclass: test (AT 1 + inna klasa; Honor nowa gra) albo usunięcie deklaracji z `WYDANIE_v2.0.md` | W3: obietnica bez pokrycia | `WYDANIE_v2.0.md` | — | zapisany wynik testu albo zmieniony opis | tak |

### P1: przed wydaniem

| # | Co | Dlaczego | Czego dotyczy | Co może naruszyć | Jak potwierdzić | Niezależne? |
|---|---|---|---|---|---|---|
| P1.1 | Poprawić tooltip Tempa EN/PL (usunąć Strażnika), podbić `version` | W1 | `english.xml:65`, `polish.xml:65` | nic | `check_mod` PASS; tooltip w grze | tak |
| P1.2 | Zacommitować stan przed buildem wydania (decyzja autora), potem tag `v2.0` | S4: powtarzalność wydania | repo | — | `git status` czysty przy buildzie | przed P0.1 |
| P1.3 | Model v6: poprawić `BALANS_v6.md:41` (wybór B na 3, nie 6), zacommitować `balance_v6.py`, `complexity_model.py`, oba dokumenty; w `ZLOZONOSC.md` przeliczyć aktywacje z v6 albo zaznaczyć źródło v4 | S2 | `docs/`, `tools/` | — | ponowne uruchomienie modeli, te same liczby | tak |
| P1.4 | Zaktualizować wskaźniki „aktualnej wersji”: `STAN_PROJEKTU.md`, nagłówek `projekt_progresji.md` (i „AKTUALNA” przy v4 `:148`), `at_registry.json:2`, `BootstrapServer.lua:2`, `Sentinel.lua:2`, `Spell_Projectile.txt:179`; oznaczyć `WYDANIE_v1.0`, `BALANS_v4`, `AUDYT_DO_ZROBIENIA` jako historię | S1: ryzyko pracy według starych opisów | dokumenty, komentarze | `at_registry.json` → regeneracja (`gen_registry`) | `gen_registry --check` 0, `check_mod` PASS | tak |
| P1.5 | Ujednolicić komentarz Tarczy (`Shield.lua:4` vs `:139`) po wyniku P0.4 | W4 | `Shield.lua` | nic | — | po P0.4 |
| P1.6 | Zapisać jako decyzje autora skutki modelu v6 (dołek 2 i 5–6, Rytm, Bis, grupa, Strażnik vs Detonator) w `decyzje_i_zmiany.md` | dziś to wnioski modelu, nie decyzje | dziennik | — | wpis w dzienniku | tak |

### P2: zalecane, niewymagane do pierwszego wydania
- **P2.1 Triaż 110 znaczników VERIFY.** Usunąć rozstrzygnięte, a resztę spiąć z checklistą. Potwierdzenie: lista w dokumencie z plik:linia. Niezależne.
- **P2.2 Archiwum dokumentów.** Utworzyć `docs/archiwum/`, zamrozić `decyzje_i_zmiany.md` do v2.0. Ryzyko: zerwane odwołania plik:linia w starszych wpisach, więc najlepiej przenieść bez zmiany treści. Niezależne.
- **P2.3 Balans po teście** (decyzje autora): poz. 2 i 5–6, Rytm 3–8 (dochód na turę), druga opcja A z 9 na 6/7, Bis, Strażnik vs Detonator. Każda zmiana: przeliczyć `balance_v6.py` i dopisać testy. Zależne od P0.3 i P0.5.
- **P2.4 Wybory A/B.** Nazwać je uczciwie („kolejność odblokowań”) albo zrobić z nich trwały wybór. Dotyczy loca i opisu wydania.
- **P2.5 Ulepszenia bramek.** `build.ps1 -Release` odmawia przy brudnym drzewie; reguła `check_mod` dla znanych sprzecznych opisów.
- **P2.6 Test z dwiema postaciami AT** i z modami AI towarzyszy (znane ograniczenie).

### P3: przyszły rozwój
- Podklasy lub archetypy (koncepcja 1 z [A]). Przeczy obecnej decyzji „bez podklas”, temat na v3.
- Filar pozabojowy (biegłości, sztuczka eksploracyjna).
- MCM (napisy, diagnostyka), strojenie AI.
- Animacja Salwy per wariant.
- Card Trickster, Faza A (osobne repo, potrzebny plik spec).
- Kandydaci do scalenia skilli z [C] (Przebicie / Salwa / Seria; Przetasowanie): dopiero na danych z gry.

## 12. Rekomendacja

1. Nie zmieniać mechanik przed testem w grze. Tu [B] ma rację: „najpierw pomiar, potem nerfy”.
2. Kolejność: P1.2 (czysty commit) → P0.1 i P0.2 (pak wydania i test dymny) oraz P0.3–P0.5 (pełny test na buildzie deweloperskim) → P1.1 i P1.5 → P0.6 → wydanie.
3. Jeśli P0.4 (kubek) wyjdzie źle, wydanie wstrzymać: to rdzeń klasy, nie kosmetyka.
4. Rekomendacji [A] o podziale na podklasy nie realizować w v2.0. Jest oparta na nazwach plików, nie na grze, i przeczy decyzji autora.

---

## Status: **NOT READY**

Uzasadnienie dowodami:
- **Wymagane testy nie zostały zaliczone, bo nie zostały wykonane.** Obecna wersja (commity `9e01f52`, `21a9fe8`, `083a25f`, 2026-12-04 08:08–15:32) nie ma ani jednej sesji w grze; ostatni log jest z 00:27. Checklista testu: 0 z 66.
- **Artefakt wydania nie istnieje.** `release/` ma tylko `ArrowTrickster_v1.0.pak`; zainstalowany pak to build deweloperski (`release = false`).
- **Rdzeń mechaniki (kubek DoT-ów) opiera się na niepotwierdzonym zachowaniu silnika** (`DebuffRoll.lua:355`). Negatywny wynik wymaga zmian w kodzie, więc nie da się dziś uczciwie postawić „CONDITIONALLY READY”: nie wiadomo, czy warunki ograniczą się do weryfikacji.
- **Dokumentacja użytkownika zawiera znany fałsz** (tooltip Tempa) i niezweryfikowane deklaracje (Honor, multiclass).

Jednocześnie statycznie projekt jest czysty: `gen_registry --check` 0, `check_mod` PASS, offline 1282/0 i 1187/0. Nie znalazłem żadnego błędu blokującego w kodzie, który dałoby się wykazać bez gry. Po zaliczeniu P0.3–P0.5 bez krytycznych uwag i wykonaniu P1.1 i P1.2 status zmienia się na **CONDITIONALLY READY**. Po P0.1, P0.2 i P0.6 zmienia się na **RELEASE READY**.
