# Plan naprawczy po teście w grze 2026-12-04 (poz. 1–20)

Źródło: `docs/TEST_2026-12-04_UWAGI.md`. Zasada: jedna paczka poprawek, testy w grze zbiorczo. Wyjątek: W3 to próba techniczna (pomiar w grze), bo od niej zależy połowa pozostałych objawów.

## Etap 0. Decyzje autora (przed kodem)

**Odpowiedzi autora 2026-12-05** (`decyzje_i_zmiany.md`): animacje wszystkich skilli wracają do starej klasy (bez próby A/B, jeden build); Mignięcie sprawdza cień po zatrzymaniu, przed atakiem (jak w old); Wyparowanie 1 Trik; W2 = wariant (a) (decyzja Claude); Zguba liczy się do Prestiżu; lecące strzały później. Runda 2: Wyparowanie raz na walkę (bez zmian zasady); Prestiż = teleport w zasięg ciosu + cios, skill nie przesuwa postaci; Ukłon wygrywa z Szybkimi sztuczkami; Tempo = status na turę; Szybkie sztuczki = status z dopłatą; U20 zamknięte (sztuczka z rasy wysokiego elfa); Seria bez zmian; Ostatni trik tylko 1. skill. **Wszystkie decyzje zebrane: Etap 1 = przywrócenie animacji z old, jeden build na całą paczkę.**

| # | Pytanie | Warianty |
|---|---|---|
| D-W4 | Co Mignięcie robi z cieniem? | (a) znacznik cienia przeliczany po teleporcie wg nowego miejsca; (b) Mignięcie daje „w cieniu” do końca tury |
| D-W7 | Prestiż kończy się w zwarciu i prowokuje atak okazyjny | (a) zostaje (ryzyko), (b) status „Odejście” na turę (bez ataków okazyjnych), (c) teleport z powrotem po ciosie |
| D-W13 | Wyparowanie: koszt 1 Trik czy 0? Aktywacja przy **każdym** ataku wroga? | potwierdzić zasadę z rejestru / opisu |
| D-W2 | Rzut k20 debuffa w dzienniku walki | (a) wpis z liczbami (status pomocniczy z opisem), (b) bez zmian |
| D-U20 | Komórka „Sztuczki” na pasku | najpierw diagnoza (etap 2), potem decyzja, czy ukrywać |
| D-Z4 | Zguba liczy się do gotowości Prestiżu? | tak / nie |
| D-V3 | Lecące strzały w Deszczu sztuczek | dodać efekt pocisku / bez zmian |

Z1 (Ukłon bez akcji) i Z2 (widoczne Tempo) autor już zgłosił jako zmiany: wdrażamy.

## Etap 1. Opóźnienia: powrót do oprawy ze starej klasy (W3, W7, W13, V4)
**Przyczyna potwierdzona porównaniem z `ArrowTrickster_old`.** Stara klasa miała to samo 6 s przy animacji w stylu Shadow Strike (koncept v6 old, Detonator build 8: „ok. 6 s opóźnienia”) i usunęła je poprawką F4 (old `decyzje_i_zmiany.md:2060`: szybki teleport z ruchem Kroku w mroku + osobny cios `Target_PiercingThrust`). Commit `083a25f` (obszar 6, „animacje A”) wprowadził z powrotem animacje Shadow Strike / Shadow Step / Arcane Shot. Lua Prestiżu i Mignięcia jest prawie taka sama jak w old (te same `STRIKE_FALLBACK_MS 3000`, `UseSpell` ciosu po 50 ms, `ABORT_MS 5000`), różnią się tylko dane oprawy.

Zestawienie (`tools/stats_src` vs old `Public/.../Stats/Generated/Data`, pola: animacja, efekty, dźwięki, trajektorie):
| Spell | Co wraca do old | Objaw z testu |
|---|---|---|
| `AT_Detonator_Strike` | animacja `Target_PiercingThrust` (2ba949b7…), dźwięki PiercingThrust; bez Prepare/Cast/HitEffect i dźwięków Shadow Monk | W7: cios nie startuje w 3 s (dtUse 6011), podejście do celu = atak okazyjny |
| `AT_UmbralStep` | animacja dd86aa43…, efekty c51584c2/8dcf9b62, dźwięki HoundOfIllOmen/ShadowWalk | W3/V4: 6 s, próg kosztu i Tricki późno |
| `AT_Piercing_Base` | animacja 3ff87abf… (DA Pierce), efekty cd8aef7b/a59737e7, dźwięki Glyph/MindBlast; bez HitEffect | W3: 6 s, cofanie Show w Rytmie |
| `AT_GrandFinale` | animacja 5e57443f… (Surge), efekty 49dd385f/2550e2bb, dźwięki Surge; bez TargetEffect i Prepare/Loop BladeSong | W3: lag finału |
| `AT_Vanish_Step` | animacja dd86aa43…, efekty 7121a488/71859b27, dźwięki MistyStep | W13: `brak CastedSpell po 5000 ms` |
| `AT_Sleight` | animacja 5e57443f…, efekty 49dd385f/2550e2bb, dźwięki Surge; bez HitEffect | (2,3 s) |
| `AT_Sentinel_Shot` | CastEffect a4ba1204, TargetEffect 2459f848, CastSound PinDown; bez PrepareEffect | — |
| `AT_Lacerating_*` (4 warianty), `AT_Split_Base` | usunąć dodane Prepare/CastEffect, CastSound i `Trajectories` (old ich nie miał) | — (decyzja autora: wszystko jak w old) |
| `AT_Detonator` | bez zmian (już = old) | lądowanie naprawi się razem z ciosem |
| `AT_TakeABow`, `AT_Volley_Embers` | brak w old: zostają (Embers dziedziczy po `AT_Volley_Base`) | — |

Kroki:
1. Przywrócić pola z tabeli w `tools/stats_src` (źródło prawdy: old `Public/ArrowTrickster_7c8468dd-…/Stats/Generated/Data/Spell_*.txt`), `gen_registry`, `check_mod`.
2. **Bezpiecznik w `TurnCounter.lua`** (zostaje, nawet gdy animacje naprawią czas): spóźniony `CastedSpell` nie cofa Show; cofanie dopiero przy `TurnEnded` albo przy kolejnym `UsingSpell` bez domknięcia.
3. W grze: `dtUse` w `AT_TurnLog.json` dla wszystkich skilli ≤ 2,5 s (w old: 1,2–1,6 s).

**Mignięcie, cień (W4):** dane pasywki `AT_ShadowArcher` (`OnMovedDistance;OnObscurityChanged`) są identyczne w old i new, teleport też (`GROUND:TeleportSource()`). Różnica w old to animacja i efekty. Plan: najpierw powrót oprawy z old i sprawdzenie w grze; dodatkowo w Lua po `CastedSpell` Mignięcia przeliczenie cienia w nowym miejscu (VERIFY: odczyt zasłonięcia w SE), żeby znacznik nie został z poprzedniej pozycji niezależnie od animacji.

**Rzut k20 w dzienniku (W2, wariant a):** `083a25f` usunął statusy `AT_DROLL_OK_07…20` / `AT_DROLL_FAIL_01…09` (były z `DisableCombatlog`, napis nad celem). Wraca podobny zestaw, ale odwrotnie: wpis w dzienniku walki (bez `DisableCombatlog`), bez napisu nad celem (`DisableOverhead`), nazwa z liczbą („Rzut triku 14: sukces”). Ryzyko z old (`decyzje_i_zmiany.md:1578`): wpis statusu w dzienniku pokazuje tylko nazwę, więc liczba musi być w nazwie.

## Etap 2. Błędy logiki (Lua / dane)
Kolejność wg wagi dla gracza:
| # | Błąd | Przyczyna / miejsce | Naprawa |
|---|---|---|---|
| W8 | Kurtyna co turę | `Shield.lua:415`: przy `combat == nil` pomija „done” i zapisuje `st.curtain = nil` | znormalizowany guid walki z jednego źródła; brak guida = flaga „dana w tej walce” czyszczona przy `LeftCombat`; testy `L3.CURTAIN.*` jako dowód |
| Z3a | Szybkie sztuczki: kilka `AT_QUICK_COST_*` naraz, przełącznik zablokowany | stare progi nie schodzą (`QuickTricks.lua`, `Plan`) | przy każdej zmianie progu zdjąć wszystkie z `M.ALL` poza docelowym; sprzątanie przy `TurnStarted`/`LeftCombat`; test na zestaw 2+ statusów |
| W4 | Znacznik cienia nie schodzi po teleporcie | `Passive.txt:220` (tylko `OnMovedDistance`/`OnObscurityChanged`) | wg D-W4: po `CastedSpell` Mignięcia i na `TurnStarted` przeliczyć zasłonięcie (VERIFY API SE) albo zdjąć znacznik i dać pasywce założyć go ponownie |
| U21 | Rozdanie/Seria: klik kontenera bez wariantu = zwykły atak | kontener bez celu domyślnego | wzorzec vanilli kontenerów (Wild Shape, manewry), sprawdzić `ContainerSpells` / `SpellContainerID`; plik:linia z vanilli przed zmianą |
| W13 | Wyparowanie nie zawsze wchodzi, koszt 1 zamiast 0 | część prób bez `CastedSpell`; koszt wg D-W13 | sprawdzić warunki przerwania (`InterruptWhileInvisible`, cooldown, zasięg), koszt w danych zgodny z decyzją |
| W7a | Tury DoT przy Prestiżu: `osi=2 ent=1` | dwa odczyty, kod bierze mniejszy | ustalić prawdziwy (Osi `GetStatusTurns` vs komponent), VERIFY; brać właściwy |
| W10 | Deszcz: własny rzut 2./3. strzały krytykuje tylko przy 20 | `Volley.lua:96` `d20 >= 20` | próg krytyka z Baśniowej łowczyni (19) |
| W11 | Ostatni trik: `consumed 0` | `LastTrick.lua:52`: zdejmuje tylko na `SkillDone` z `M.Consumes(TC.Classify(spell))`; najpewniej filtr albo brak `SkillDone` przy 6 s | sprawdzić `Consumes`/`Classify` dla skilli z testu; po Etapie 1 powtórzyć; ręcznie: czy 2. skill w turze też ma ułatwienie |
| U20 | Komórka „Sztuczki” na pasku | nieznana | porównać pasek łotra bez AT; diagnoza, decyzja autora |

## Etap 3. Zmiany zasad i UI
| # | Zmiana | Zakres |
|---|---|---|
| Z1 | Ukłon: następny skill bez akcji i bez Tricków | `AT_BOW_FREE` (`Status_BOOST.txt:511`) + `Replace,ActionPoint,0`; współdziałanie z Szybkimi sztuczkami (dopłata); opisy Ukłonu/Bisa EN/PL; `check_mod`, test `at_bow` |
| Z2 | Tempo widoczne | status informacyjny `AT_TEMPO_TXT_1/2/3` na turę (wzorzec `AT_SHOW_TXT_*`), loca EN/PL, rejestr, UUID |
| Z3b | Powód szarego przełącznika Szybkich sztuczek | status/opis z bieżącą dopłatą („Dopłata N”), dopisek w opisie przełącznika |
| W2 | (jeśli D-W2 = a) rzut k20 w dzienniku | status pomocniczy z opisem liczb, bez nakładki |
| W7 | Prestiż: miejsce lądowania + cios | po Etapie 1 (animacja); wg D-W7 ochrona przed atakiem okazyjnym |
| Z4, V3 | wg decyzji | |

## Etap 4. Testy i diagnostyka (bez wpływu na grę)
- V1: `P3P4P5Cases.lua:83-84` `eqField` → SKIP przy `nil`; `check_mod` sprawdza funktory `AT_STEP_USED_1`.
- V2: `VolleyCases.lua:305` dowolny stopień BLEEDING I–V.
- V5, `L4.PIERCE.HIT_ALL`, `L2.VOLLEY3.SHOTS`: liczyć faktycznie trafione manekiny, nie zakładać układu.
- V6 / U10 / `C.BOW_QUICK.CONSUMED`: czas włączenia przełącznika w teście (czekać na status progu przed rzutem).
- V7: Tarcza +6 zamiast +7: wykluczyć temp HP z innego źródła w teście.
- W5: linia `split: … przeniesione X` tylko przy udanym rzucie; wyjaśnić `no_event` (#9).
- W6: `at_watch` dolicza zwroty z tego samego rzutu (As).
- W12: powtórzyć `C2.FINALE.*` i `C2.SHOWMAN.*` po Etapie 1.

## Kolejność i buildy
1. **Etap 0** – decyzje autora: zebrane (2026-12-05).
2. **Jeden build = cała paczka** (Etapy 1–4 razem, Etap 1 pierwszy w kodzie; `gen_registry` → `check_mod` PASS → offline static → `build.ps1`).
3. **Test w grze zbiorczy**: `dtUse` wszystkich skilli w `AT_TurnLog`, celowana checklista (Kurtyna 3 tury, Szybkie sztuczki do progu 8 i z powrotem, Mignięcie 2× w turze w świetle i w cieniu, Prestiż, Wyparowanie (raz na walkę), Ukłon, Tempo, Rozdanie/Seria bez wariantu) + `at_test static/state/live/combo --safe` na poz. 10 i 20.

Dlaczego tak: W3 jest wspólną przyczyną kilku objawów i kilku FAIL-i w testach. Bez niego wyniki testów z Etapu 2–4 byłyby zaszumione, a niektóre poprawki (W7, W11, W12) mogą okazać się zbędne.

## Wdrożenie (2026-12-05, jeden build)
Zrobione: Etapy 1–4 w całości (szczegóły: `decyzje_i_zmiany.md`, wpis „2026-12-05: wdrożenie planu naprawczego”). `check_mod` PASS, offline static 1291/0, state 1196/0, `build.ps1` PASS, pak zainstalowany.

Bez zmiany w danych: **U21** (kontener bez wybranego wariantu odpala zwykły atak). Dane są takie same jak po poprzedniej poprawce. Wygląda to na zachowanie UI gry: klik na wroga bez wybranego wariantu = domyślny atak. Do decyzji autora.

### Checklista testu w grze (po kolei)
1. `!at_bridge on`, potem `at_turnlog`: **`dtUse` każdego skilla ≤ 2,5 s** (było ok. 6 s). Sprawdzić osobno Prestiż, Mignięcie, Przebicie, Wielki finał, Wyparowanie, Odwrócenie uwagi, Rozdanie, Serię.
2. **Prestiż:** teleport tuż przy celu, cios od razu, bez kroku po teleporcie. Gotowość przy 3 rodzinach z Krwawienia, Zatrucia, Rozżarzenia i Zguby.
3. **Mignięcie:** w świetle → w cień: po lądowaniu jest `AT_IN_SHADOW`. Z cienia → w światło: znacznik znika. 2× w turze: koszt 2 albo 1 w cieniu.
4. **Dziennik walki:** wpisy „Trik udany (N)” / „Trik nieudany (N)” przy rzucie k20 i „Tempo +N” na początku tury. **Wpis nie może być pusty** (VERIFY: w starej klasie raz był).
5. **Szybkie sztuczki:** przełącznik zawsze da się włączyć i wyłączyć; brak statusu na portrecie; dopłata 1 → 2 → 4 → 8 widoczna w podpowiedzi skilla; za mało Tricków = skille szare; nowa tura wraca do 1.
6. **Ukłon:** następny skill za 0 Tricków i bez akcji, także przy włączonych Szybkich sztuczkach (dopłata nie pobrana, próg nie rośnie).
7. **Kurtyna:** raz na walkę, także gdy walka nie ma identyfikatora. Nowa walka = znowu dostępna.
8. **Wyparowanie:** koszt reakcja + 1 Trik, raz na walkę.
9. **Ostatni trik:** ułatwienie tylko na 1. skill. W `AT_ScriptLog` linia „ulatwienie zdjete”.
10. **Salwa z Sokolim okiem:** krytyk 2./3. strzały od 19.
11. **Seria:** w logu `przeniesione RODZINA (x/y skokow)` albo `- (0/y skokow)`. Przy `no_event` linia z przyczyną zamknięcia i 1. celem.
12. Automaty `--safe` na poz. 10 i 20 (`live`, `combo`): spodziewane zniknięcie flaky V2, V5, V6, V7, `PIERCE.HIT_ALL`, `VOLLEY3.SHOTS`, W8.
