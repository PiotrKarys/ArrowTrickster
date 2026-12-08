# Backlog i otwarte tematy (docs/opencode/03_BACKLOG.md)

Źródła: `Arrow_Trickster_koncept_v6.md` sekcja 13 (otwarte tematy), `docs/PRZEKAZANIE_2026-12-05.md`, `docs/HANDOFF_2026-12-03.md`, `docs/AUDYT_DO_ZROBIENIA.md`.

## Czeka na build i test w grze (2026-12-05, niezbudowane)

| # | Zadanie | Szczegóły | Priorytet |
|---|---------|-----------|-----------|
| 1 | `build.ps1` + `check_mod` + testy offline | ostatni build niezbudowany | Wysoki |
| 2 | Instalacja przy wyłączonej grze, `!at_bridge on`, `at_test static` | most do gry | Wysoki |
| 3 | `at_test state`, `live`, `combo --safe` | tylko po zgody autora | Wysoki |
| 4 | `Mechanics/Audience.lua`: Publiczność liczy debuff przed śmiercią (`M.HeldAtDeath`) | sprawdzić `live L5` | Średni |
| 5 | Manekiny zamrożone (`C.DUMMY_FREEZE`), `C.QUICK_X` (licznik 3 s) | testy | Średni |
| 6 | Przebicie ±1,0 m; bez `C.DETO_STRIKE.D1500` | testy Live | Średni |
| 7 | Wpis wyników w `decyzje_i_zmiany.md` + raport autorowi | po testach | Średni |

## Otwarte decyzje autora (blokujące implementację)

| # | Pytanie | Stan |
|---|---------|------|
| 1 | Czy atak okazyjny w turze wroga ma dawać +1 Trick z Tempa jak zwykły atak? | Otwarte (PRZEKAZANIE 12-05) |

## Otwarte tematy balansowe (koncepcja v6, pkt 13)

| # | Temat | Uwaga |
|---|-------|-------|
| 1 | Obrażenia bazowe wszystkich skilli, zwłaszcza Detonatora bez debuffów | do ustalenia po playteście |
| 2 | Typ obrażeń każdego skilla (w tym Detonatora) | do ustalenia |
| 3 | Wartości debuffów po playteście | do rewizji |
| 4 | Kary broni (kusza −1, melee −2, sztylet 0) i kaganiec −1 na poz. 1–4 | po playteście |
| 5 | Rewizja balansu v5 (klasa za mocna) — już przeprowadzona, weryfikacja po playteście | v6 ustalone |
| 6 | Sumowanie premii do trafienia: Show, Szybka ręka II, ułatwienie z Ace | sprawdzić przy liczbach |
| 7 | Nazwa pasywki „Moc" | otwarte |
| 8 | Synergia z DA (bez statusów z vanilli) i dublowanie skilli z zestawem DA | do oceny |
| 9 | Multiclass: balans dipów, dip Sentinela na poz. 1 | drugi plan |
| 10 | Podklasy: odłożone. Pomysły: Contagion, skaler | nie w tym etapie |

## Znane błędy i ryzyka

| # | Ryzyko | Szczegóły |
|---|--------|-----------|
| 1 | Próba R5 kontenera (bez `IsAttack`) nie przetestowana w grze | VERIFY |
| 2 | `AT_Probe_*` tylko do prób technicznych, nigdy w progresji | usuwane po próbie |
| 3 | Testy live/combo nieuruchomione w grze | wymagają mostu i zgody autora |
| 4 | `!at_watch` — manekin tylko w grze | ST.DUMMY.SPAWN FAIL w offline |

## Ryzyka i błędy z 2026-11-25 (warstwa 1)

| # | Ryzyko / błąd | Szczegóły | Stan |
|---|---------------|-----------|------|
| R8 | Zasób Tricks pokazywał "not found" w UI (gra PL) | Przyczyna: format `.loca` nie był przyjmowany przez grę. Rozwiązane: lokalizacja jako `english.xml`/`polish.xml` (wzór modów referencyjnych). | Rozwiązane 2026-11-25 |
| R9 | Łuk w ekwipunku startowym: longbow ×2 daje jeden longbow w plecaku, nie założony | Mechanizm nieznany; w danych nie widać przyczyny. Bez SE nie można wymusić założenia przedmiotu. Obejście: pasywka `OnCreate` z `SummonInInventory` (nie wdrożone, ryzykowne). Rekomendacja: na prototyp łuk w plecaku. | Otwarte |
| R10 | Ikona `AssetsLowRes/ClassIcons/AT_ArrowTrickster.DDS` bez wpisu w `GUI/metadata.lsf` | Zgodne ze wzorcami (też nie mają wpisów dla LowRes). Jeśli gra zgłosi — dopisać wpis. | Monitorowane |
| R11 | Kolejność zdarzeń: czy `OnCombatStarted` odpala przed pierwszym `OnTurn` | Jeśli atak z zaskoczenia ustawi znacznik po starcie walki, atak otwierający walkę zabierze Tempo w 1. turze. Do weryfikacji w grze. | Otwarte |
| R12 | `DealDamage(MainRangedWeapon, Piercing)` z własnym typem obrażeń | Plan B: `MainRangedWeaponDamageType`. Do potwierdzenia w grze. | Otwarte |
| R13 | Kontener Laceratinga: strzał bez wyboru wariantu wychodzi jako zwykły strzał (bez debuffa) | Wzorzec Ensnaring Strike (`using AT_Lacerating_Bleed`) wdrożony, ale nie potwierdzone w grze czy działa. Wymaga pełnego restartu gry po instalacji paku. | Otwarte |
| R14 | `AT_TricksPool` boost przy zmianie ekwipunku w turze może podnosić bieżącą wartość Tricks | Hipoteza z `BoostContext "OnCreate;OnEquip;OnLongRest;OnShortRest"`. Brak wzorca rozstrzygającego. | Otwarte |
| R15 | Ticki debuffów `StartTurn` — liczą się na początku tury nosiciela (celu), nie strzelca | Status 2-turowy da 2 ticki tylko gdy cel ma 2 tury przed wygaśnięciem. Do sprawdzenia w logu. | Otwarte |
| R16 | Atlas ikon: czy gra wczytuje TextureBank z folderu `[PAK]_ArrowTrickster` | Objaw błędu: puste/różowe kwadraty albo ikony vanilli w miejscach `AT_Icon_*` | Otwarte |
| R17 | BC7 w folderach kontrolera (144/72 px) | BM ma BC7 tylko w 2 z 20 plików; nie sprawdzone w grze na padzie | Otwarte |
| R18 | Pliki `AssetsLowRes` (192, 72) bez wpisów w metadanych | Czy gra ich używa przy niskiej rozdzielczości UI: niesprawdzone | Otwarte |
| R19 | Tricks Used/Missing: kolor zużytego/brakującego punktu nieustalony | Used = Missing (jak MW); rozróżnienie zależy od UI gry, nie tekstury | Otwarte |
| R20 | Splitting: kolejność zdarzeń — nośnik nałożony w `SpellSuccess` widoczny przy lądowaniu skoku, `context.Source` w skoku = strzelec | Plan B: warianty skoku per kombinacja (~88 wpisów) przygotowany ale nieużywany | Otwarte |
| R21 | Volley bez flagi `IsAttack` (jak vanilla) | Czy Trick Shot i Ace ją widzą; ile okienek Trick Shota na jeden rzut | Otwarte |
| R22 | Echo: `UseSpell` z `OnRemoveFunctors`, `MainRangedWeapon/2` w Shoucie bez broni w ręce | Test w grze; plan B w `_staging/I4/risks.md` | Otwarte |
| R23 | Tarcza: czy ponowne nałożenie (Overwrite) przywraca pełne temp HP; dwa źródła temp HP naraz | | Otwarte |
| R24 | `RestoreResource` z `max(1,CharismaModifier)` (Sleight), `ModifyUseCosts` a `DualWieldingUseCosts` (ręczne kusze) | | Otwarte |
| R25 | Długość `SpellSuccess` wariantów Splittinga: 4717 znaków (vanilla max 4077) | Rozwiązane: skrócone do 420 znaków, nośniki do pasywek OnAttack (D58) | Rozwiązane 2026-11-26 |
| R26 | Zapis backslash przed cudzysłowem w Stats (`Passive.txt:236`) | mógł zepsuć parsowanie kolejnych wpisów; naprawione, check_mod.py ma nową kontrolę FAIL | Rozwiązane 2026-11-26 |
| R27 | Save: postacie z poz. 2–8 mogą stracić skille 2b po wczytaniu (AddSpells nie dokłada za zdobyte poziomy) | respec u Withersa przed testem; bez SE nie da się obejść danymi | Otwarte |
| R28 | C/nośniki: pasywka OnAttack może się wykonać po obrażeniach; jeśli 1. cel zginie, skok może nie dostać debuffów | test: zabij 1. cel Splittingiem z Krwawą raną | Otwarte |
| R29 | Szybkie sztuczki: czy ikona świeci i czy przełącznik gaśnie po rzucie bez MetaMagic | wzorzec z przedmiotów vanilli | Otwarte |
| R30 | Echo: `MainRangedWeaponDamageType` w Shoucie może dać 0 | plan B: `1d6` Piercing | Otwarte |
| R31 | Balans: do 6 debuffów na cel w jednej turze, część na poziomie II | do rozważenia przed warstwą 3 | Otwarte |
| R32 | Tarcza: czy ponowne nałożenie (Overwrite) przywraca pełne temp HP; dwa źródła temp HP naraz | | Otwarte |
| R33 | `RestoreResource` z `max(1,CharismaModifier)` (Sleight), `ModifyUseCosts` a `DualWieldingUseCosts` (ręczne kusze) | | Otwarte |
| R34 | Trick Shot przy strzałach rozszczepienia Splittinga: do sprawdzenia | `AT_Split` ma `IsAttack`, skoki bez | Otwarte |
| R35 | Ace i strzały rozszczepienia: Ace działa w OnAttack z `IsAttack()`, więc strzały rozszczepienia mogą się nie liczyć do Ace | zamyka P2-02 (brak zwrotu Ace za skoki) | Otwarte |
| R36 | Save: zmiana nazwy zasobu `Tricks` → `AT_Tricks` (ten sam UUID) – brak wzorca w grze i modach referencyjnych | możliwe skutki: pula 0, brak paska, podwójna pula, brak puli do respecu; test: wczytaj istniejący save, długi odpoczynek, respec u Withersa; wycofanie: `backup/ArrowTrickster_pre_AT_Tricks.pak` | Otwarte |
| R37 | Kontenery Laceratinga i Salwy: dają się rzucić bez wyboru wariantu (test 17:58) | decyzja z 2026-11-26: tylko wybór wariantu (zastępuje decyzję z 25.11); czeka na weryfikację w grze | Otwarte |
| R38 | Skoki Splittinga bez wpisów w dzienniku walki | prawdopodobnie silnik nie loguje pocisków z `SpawnExtraProjectiles`; opcja Lua: własny wpis dziennika lub powiadomienie przy trafieniu skokiem | Otwarte |
| R39 | Przenoszenie debuffów Splittinga zawodne (raz nic, raz Toksyna na II) | migracja do Lua (po Tempo), analiza w `docs/raport_zamkniecia_2b.md` E17 | Otwarte |
| R40 | C/nośniki OnAttack: może się wykonać po obrażeniach; jeśli 1. cel zginie od trafienia, skok może nie dostać debuffów | test: zabij 1. cel Splittingiem z Krwawą raną | Otwarte |
| R41 | Echo: powrót, brak logów w runnerze `!at_test` | | Otwarte |
| R42 | Tarcza: czy ponowne nałożenie (Overwrite) przywraca pełne temp HP; dwa źródła temp HP naraz | | Otwarte |
| R43 | Zgnilizna: zgłoszone 0 kłutych i 0 Mocy przy 4 obrażeniach od trucizny | prawdopodobnie pudło, kod identyczny z Krwawą mgłą | Otwarte |
| R44 | Moc na poziomie 13 | | Otwarte |
| R45 | AutoEquip: czy przedmiot z `SelectEquipment` jest zakładany na postać | brak wzorca dla broni dystansowej; slot zajęty = flaga ustawiona, nic nie zmieniam | Otwarte |
| R46 | `Osi.UseSpell` nie pobiera Tricków ani akcji (w walce) i nie przestrzega Cooldown | kandydat do N/A; do decyzji autora | Otwarte |
| R47 | Trick Shot nie działa (okienko nie pojawiło się) po zmianie nazwy zasobu `Tricks` → `AT_Tricks` (Cost `AT_Tricks:1`) | hypothese: panel reakcji, koszt, stan interruptu w save; nowa komenda `!at_diag trickshot` | Otwarte |
| R48 | Czy `UsingSpellOnTarget` odpala dla pocisków z `SpawnExtraProjectiles` (skoki) | nie (potwierdzone 21:59); As w rękawie na skokach przez `AT_Probe_Watch` | Otwarte |
| R49 | KP nieczytelne (`Stats.ArmorClass`); `EndTurn` bez nowej tury w 90 s | błędy runnera, VERIFY | Otwarte |
| R50 | Save: AT_TrickShot jako pusty DEPRECATED wpis po save'ach ze starym interruptem | `!at_sync apply` usuwa nadmiar | Otwarte |
| R51 | Build próbny `AT_PROBE.txt` (skoki Splittinga) do usunięcia po próbie | `check_mod` pilnuje żeby próba nie trafiła do list ani progresji | Otwarte |
| R52 | Rangi Trick Shota II/III zablokowane, poziomy do ustalenia przez autora | tabela RANKS, tylko I (k6, poz. 2) | Otwarte |
| R25 | Tempo potwierdzone w grze (AT_TempoLog.json, build 13:30) | reguła działa: 1.tura +1, po turze z 0 +2, po 1+ +1, po zwykłym ataku +0; wykrycie ataku przez hook w danych i Osiris (CastedSpell/UsingSpell, Projectile_MainHandAttack) zgodne 2/2; kandydat DETECT="osiris" | Rozwiązane/WERYFIKOWANE 2026-11-27 |
| R26 | Migracja 2 k20 Laceratinga (build 1): P8 „bez rzutu z napisem" dla celu zabitego tym samym strzałem – odpowiedź autora niejednoznaczna; w kodzie brak rzutu i brak napisu | do wyjaśnienia przed dalszymi krokami k20 | Otwarte |
| R27 | Puste wpisy DEPRECATED (AT_TrickShot, AT_TrickShot_I, AT_TrickShot_Hit) do skasowania po potwierdzeniu autora | pytanie do autora po potwierdzeniu, że save jest czysty (!at_sync apply, pusty nadmiar) | Otwarte |
| R28 | `AT_TRICKSHOT_ON` (czas −1, IgnoreResting): jeśli przełącznik był włączony w save, status jest na postaci a stat już nie istnieje | oczekiwane: silnik porzuca status bez statu, niepotwierdzone | Otwarte |
| R53 | Zestawienie balansu `docs/sesja_2026-11-27_zestawienie.md` (dodane przez autora z czatu) do wprowadzenia w następnej sesji | Konzept v5 bez zmian; dane, Lua i build bez zmian | Otwarte |
| R54 | Koncept v6 (29.11): tylko dokumentacja, dane i Lua bez zmian (wdrożenie etap 2: Moc, AT_MocHalf, Salwa, Echo, Aimed, Splitting) | | Otwarte |
| R55 | Pakiet 1 – otwarte VERIFY: T1.1 `IF(HasStatus)`+`UnlockSpellVariant` w `Boosts` statusu (brak wzorca 1:1); T1.2 czasy zdarzeń przy prawdziwych skillach; T1.3 `OnCast` a pobranie kosztu; `StatusRemoved` dla wygaśnięcia `AT_ECHO_OWNER`; `Osi.CombatGetGuidFor` (jak Tempo); ponowne `ApplyStatus` `Overwrite` odświeża `Boosts`: nie wiem | przed pakietem 2 | Otwarte |
| R56 | Pakiet 1 – stały wskaźnik Tempa/Show do decyzji autora (dziś Show tylko w trakcie własnej tury) | | Otwarte |
| R57 | Pakiet 2 – VERIFY niesprawdzone osobno: mnożnik ruchu Aimed III tnie resztę ruchu w turze; `context.Source` wybuchu Echo III = strzelec dla Mocy; `RestoreResource` Szybkiej ręki II raz | autor ocenił „działa" bez pomiaru | Otwarte |
| R58 | Pakiet 2 – Szybka ręka III (powtórka jako nowy skill) sprawdzona w grze dopiero na buildzie 8f (zainstalowanym); na 8d FAIL | build 8f naprawił `freeRepeat` w `M.FIELDS` | Rozwiązane 2026-11-30 |
| R59 | Pakiet 2 – Lacerating III jeszcze nie strzelany w grze (brak `debuffroll[lacerating III]` na buildzie 8d) | | Otwarte |
| R60 | Pakiety 3 buildy 0–5 (napisy Show, Evasion, Cienisty łucznik, zniżka ciemności, Umbral Step, Teleporting Shot, Umbral Sentinel I/II) w `backup/ArrowTrickster_P3_build*.pak`, nie zainstalowane | czekają na dalsze decyzje autora po P3-A | Otwarte |
| R61 | Pakiet 3 – otwarte pytania do autora: D8 (jedno przerwanie Sentinela + dopłata z Lua vs osobne przerwanie na próg; automat na identyfikator), D9 (6.+ przechwycenie w rundzie), D10 (definicja rundy) | | Otwarte |
| R62 | Pakiet 4 – Glif usunięty, ale na istniejącym save'ie spell `AT_Glyph` zostaje z progresji | `!at_sync apply` (autor) go zdejmie | Otwarte |
| R63 | Pakiet 4 – Przebijający strzał: nadal duże opóźnienie i brak animacji strzału → efekt i ruch z DA, „nic nie opóźniamy" (decyzja autora) | do weryfikacji w grze | Otwarte |
| R64 | Pakiet 4 – Salwa i Rozdzierająca strzała rzucane bez wyboru wariantu strzelają zwykłym strzałem (przyczyna: stary pasek, diff danych od `c0666f0`: bloki kontenerów bez zmian, do wyjaśnienia w grze) | do wyjaśnienia w grze | Otwarte |
| R65 | Pakiet 4 – Strażnik: animacja strzału ma być przed animacją atakującego (G3, VERIFY w grze) | | Otwarte |
| R66 | Pakiet 4 – Znikający łucznik nie reaguje za każdym razem (brak reakcji przy „Walnięciu" z rzutem obronnym, reakcja przy ataku bez broni) (G4) | | Otwarte |
| R67 | Pakiet 4 – Salwa nadal nie da się rzucić w ziemię (po G5 powinna działać, do weryfikacji) | | Otwarte |
| R68 | Pakiet 4 – Zniżka w cieniu: status jest, ale Wymierzony strzał kosztuje 2 w cieniu i poza nim (po G6/G7b do weryfikacji) | | Otwarte |
| R69 | Pakiet 4 – Pytanie autora: Strażnik działa tylko na sojuszników? (tak, wg koncepcji „ochrona sojuszników", warunek `not Self(context.Target,context.Observer)`; zmiana = decyzja autora) | | Otwarte |
| R70 | Pakiety 3 i 4 zamknięte, ale VERIFY z buildów 2/7/8 niesprawdzone osobno (mnożnik ruchu Aimed III tnie resztę ruchu w turze; `context.Source` wybuchu Echo III = strzelec dla Mocy; `RestoreResource` Szybkiej ręki II raz) | autor ocenił „działa" bez pomiaru | Otwarte |
| R71 | Pakiet 5 – czeka na test w grze (`docs/TESTY_ZBIORCZE.md`, sekcja „P5 test zbiorczy") | wszystkie 12 buildów zainstalowane, gra wyłączona podczas pakietu | Otwarte |
| R72 | Koncept v6 – decyzje D10–D16 do概念 dopiero po akcepcie autora | | Otwarte |
| R73 | Pakiet BV2 (buildy 1–12) niezacommitowane | commit na polecenie autora (D3 planuje to jako stan końcowy starej klasy przed P0) | Otwarte |
| R74 | Detonator zasięg 12 m (decyzja autora po buildzie 10) | wprowadzone w danych, BEZ buildu; autor testuje build 10 w grze, `build.ps1` po zamknięciu gry | Otwarte |
| R75 | Piercing pełna zmiana ID (`AT_PiercingRank_II`→`AT_PiercingRank_I`, `AT_Piercing_II`→`AT_Piercing_I`, `AT_Piercing_III`→`AT_Piercing_II`) | stary save: `!at_sync` pokaże nadmiar starych ID → `!at_sync apply` | Otwarte |
| R76 | Panel awansu v2 – VERIFY: ukryta pasywka z `UnlockSpell` nie rysuje ikon w panelu (wniosek z buildu 10) | | Otwarte |
| R77 | Pula trików w panelu (tabelka jak HP) – czy panel rysuje ramkę, decyduje silnik | do sprawdzenia na poz. 5 i porównania z mnichem | Otwarte |
| R78 | Nowe repo `PiotrKarys/ArrowTrickster` – zmiana nazw folderów przez autora (Windows blokuje, dopóki sesje mają folder otwarty); usunięcie starego paka z `Mods\` i Mod Managera po zamknięciu gry | | Otwarte |
| R79 | P0 – klasa 1–20 napisana w całości (P1–P5 naraz), bez testu w grze | build 2026-12-02 zainstalowany, niezacommitowane | Otwarte |
| R80 | Test P0 w grze – `at_probe` dopisany do białej listy mostu (`Mechanics/Bridge.lua`), wejdzie w następnym buildzie | do tego czasu `!at_probe give` ręcznie w konsoli | Otwarte |
| R81 | Ekran awansu: skille widać jako pasywki, nie jako akcje („to się nie klei"). Przyczyna: ramkę „Akcje" rysuje tylko `AddSpells` albo widoczna pasywka z `UnlockSpell`; nośniki są ukryte, a `AddSpells` dla rang odpada (`Osi.RemoveSpell` nie trzyma). Warianty: widoczne nośniki rang I zamiast `AT_Info_*` albo wzorzec Nightbringera (jeden spell na skill, R2). Autor: duży problem, osobny czat, na razie odłożone. `AT_Info_*` zostają w buildzie. | | Otwarte |
| R82 | Ryzyko: pasywka zdjęta przez `PassivesRemoved` na następnym poziomie może mignąć w panelu awansu jako „usunięta" | do sprawdzenia w grze | Otwarte |
| R83 | Kontenery bez `IsLinkedSpellContainer` (U5) | ryzyko: VERIFY w grze | Otwarte |
| R84 | Teleport z zapasem pozycji przy `UsingSpell` (U7) | | Otwarte |
| R85 | Manekin: puste nazwy w dzienniku walki — rozwiązane nowym szablonem `AT_TestDummy` (`ad225e96-…`, „AT Test Dummy" / „Manekin AT", `C.TEMPLATES.DUMMY`) | do weryfikacji w grze | Otwarte |
| R86 | KP nil (`U.ArmorClass` nie czyta KP w grze) | do poprawy | Otwarte |
| R87 | Ikony niesprawdzone w grze (build.ps1 nieuruchamiany) | 52 ikony w atlasie + `AT_Icon_Tricks`, źródło `tools/icons/card_icons.py` | Otwarte |
| R88 | Nazwy „Show"/„Showman", „debuff" w EN, „Ranga I/II/III", „przełącznik", „dopłata" bez odpowiednika w grze | do decyzji autora | Otwarte |
| R89 | Nowe nazwy PL: statusy mają te same nazwy PL co statusy gry (Krwawienie, Zatrucie, Zguba) | uwaga | Otwarte |
| R90 | Pula 9 na poz. 20 = jak w old (2+2+2+2 + mod) | | Otwarte |
| R91 | Animacje zaakceptowane (wszystkie propozycje A z `docs/ANIMACJE_PROPOZYCJE.md`) | kod po decyzji o ekranie awansu (przy przebudowie spelli zrobić razem) | Otwarte |
| R92 | Prestiż: cios przez zapas 3 s po teleporcie w grze ręcznej autora (postać odsuwa się, atak okazyjny); wariant (a) wdrożony (teleport z Lua, `AT_DETO_NOAOO`, `STRIKE_DELAY_MS` 50 ms, `WeaponTypes None`), SteerTo nie pomógł | VERIFY w grze: cios bez zapasu, bez ataku okazyjnego | Otwarte |
| R93 | `L2.VOLLEY3.SHOTS/DOTS` FAIL w pełnym przebiegu (niestabilność terenu/ułożenia manekinów) | do zbadania osobno | Otwarte |
| R94 | `L2.ACE.*` pudło (wymuszone `AC(100)` nie działa dla tego skilla); As przy zabójstwie niezbadany | do zbadania osobno | Otwarte |
| R95 | Atak okazyjny w turze wroga: +1 Trick z Tempa (aktualnie tak) — pytanie do autora | VERIFY | Otwarte |
| R96 | `AT_Probe_Strike_*` + test `C.DETO_PROBE` do usunięcia po próbie w grze | | Otwarte |
| R97 | Prestiż prób `AT_Probe_Strike_*` + wpisy usunięte po buildzie (zapisy z nadanymi spellami próby znikną) | | Otwarte |

## Uwaga

Ten plik jest uzupełniany komendą `/kondensuj` z dziennika `decyzje_i_zmiany.md`. Po każdej sesji warto dodać nowe TODO i zamknąć zrealizowane.
