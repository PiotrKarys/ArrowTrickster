# Raport audytowy: Sztukmistrz łuku (ArrowTrickster)

Zakres: całe repozytorium (docs, Public/Stats, Progressions, Lists, Levelmaps, ActionResourceDefinitions, Localization EN/PL, Lua/Osiris, meta.lsx, Config.json, tools). Grafika, ikony, VFX i animacje pominięte zgodnie z poleceniem.

Metoda: statyczna analiza plików (parser Stats z dziedziczeniem `using`, krzyżowe sprawdzenie handli loca, list zaklęć, progresji i referencji z Lua) oraz uruchomienie istniejących testów offline moda. Wszystko, co wymaga gry (zachowanie silnika, SE w runtime), oznaczono jako "do sprawdzenia w grze". Stan po zmianach: `tools/check_mod.py` PASS (247 wpisów Stats, loca EN 319 / PL 319 / użyte 319), `tools/offline/run_tests.py` statyka PASS 689 / FAIL 0 / SKIP 7.

---

## 1. Dokumentacja a implementacja

### 1.1 Zgodne z dokumentacją (koncept v6)

Progresja 1-20 zgadza się z koncepcją, co do poziomu i nazwy wpisu:

| Poz. | Zawartość (Progressions.lsx + Lists) | Stan |
|---|---|---|
| 1 | Tempo, Tempo_Track, TricksPool, TricksShortRest, Tempo_Reset, Lacerating_I, Moc, TrickSpent_Track, Sentinel_I, zasób AT_Tricks 2 | zgodne |
| 2 | ShieldOfTricks, Volley_I, UmbralStep_I, pancerze średnie | zgodne |
| 3 | Sleight_I, QuickTricks, Showman | zgodne |
| 4 | feat + Echo_I, Ace, Ace_Miss | zgodne |
| 5 | pula +2, Aimed_I, Split_*, Ladder, lista czarów fd59932c | zgodne |
| 6 | Ranks_II, SentinelRank_II (zdejmuje rangę I) | zgodne |
| 7 | ShadowArcher, Evasion | zgodne |
| 8 | PiercingRank_II | zgodne |
| 9 | pula +2, VanishingArcher, lista 210246c2 (Teleporting) | zgodne |
| 10 | ExtraAction | zgodne |
| 11 | Ranks_III, lista 283c157c (Detonator) | zgodne |
| 12 | FabledHuntress | zgodne |
| 13 | SentinelRank_III | zgodne |
| 14 | Flow | zgodne |
| 15 | LongShow, DetonatorRank_II | zgodne |
| 16 | Momentum | zgodne |
| 17 | pula +2, LastTrick | zgodne |
| 18 | GrandShow | zgodne |
| 19 | DetonatorRank_III | zgodne |
| 20 | ExtraAction_20, lista 6f9e9817 (GrandFinale) | zgodne |

Koszty z dokumentacji potwierdzone w danych: Lacerating, Volley i Echo = akcja + 1 Trik; Aimed = akcja + 2 Triki + 3 m ruchu; Piercing i Teleporting = 2 Triki; Krok w mroku = akcja dodatkowa, potem 2 i 3 Triki (zasięg 18/21/24 m); Detonator = akcja, 0 Trików (zasięg 24/30 m); Szybka ręka = akcja dodatkowa, raz na walkę; Strażnik = 2 Triki, zasięg 18 m, progi 2/4 oraz 2/3/6/10/15.

Zasób AT_Tricks, statusy (wszystkie 12 debuffów + PRONE), pasywki i zaklęcia są zdefiniowane, a każdy wpis przechodzi sprawdzenie referencji (`check_mod.py`: brak brakujących UUID, handli i SpellId).

### 1.2 Rozbieżności dokumentacja / kod

| # | Dokument | Co mówi dokument | Co jest w kodzie | Zalecenie |
|---|---|---|---|---|
| D1 | docs (stan projektu, decyzje) | "Moc 4k4 od poz. 13 odłożona" | LevelMapValues ma AT_Moc 1k4 / 2k4 / 3k4 / 4k4 (poz. 13-20) i AT_MocHalf 1k4 (1-12) / 2k4 (13-20); wszystko wdrożone | zaktualizować dokumentację |
| D2 | koncept v6 | Detonator II/III "odłożone poza prototyp" | wdrożone (pakiet 5): DetonatorRank_II (poz. 15), DetonatorRank_III (poz. 19), statusy AT_DETO_D8_* / D10_* | zaktualizować dokumentację |
| D3 | koncept v6 | Strażnik reaguje na wroga "w zasięgu wzroku" | warunek przerwania: `not DistanceToEntityGreaterThan(18, ...)`, czyli 18 m, bez testu widoczności | doprecyzować dokument albo dodać warunek widoczności |
| D4 | koncept v6 | Odsłonięcie: "+1 do trafienia w cel" | `Boosts = AC(-1)` | matematycznie równoważne, ujednolicić opis |
| D5 | koncept v6 | Znikający łucznik: niewidzialność do następnego strzału | decyzja G9 (Vanish.lua): także koniec tury atakującego, który wywołał reakcję | dopisać G9 do konceptu (tooltip już zaktualizowany) |
| D6 | koncept v6 | rodzina Przebijający strzał | AT_Piercing_Base nigdzie nie jest przyznawany; pierwszy dostępny to II (poz. 8) | zgodne z decyzją, ale wpis jest martwy (patrz sekcja 4.1) |
| D7 | ProgressionDescriptions.lsx | opisy zdobywanych biegłości | brakuje wpisów dla Longbows, HandCrossbows, HeavyCrossbows, Longswords, Daggers (są: AT_Tricks, rzuty obronne, LightArmor, MediumArmor, Shortbows, LightCrossbows, Rapiers) | uzupełnić (dotyczy ekranu awansu) |
| D8 | docs | Sleight "tylko w walce" | brak `RequirementConditions` na AT_Sleight; egzekwowane jest tylko `Cooldown = OncePerCombat` | tooltip skorygowany do "raz na walkę"; jeśli wymóg walki ma obowiązywać, dodać warunek |
| D9 | tooltipy (stare) | AT_Piercing_II/III, AT_Detonator: "Power" | nazwa przedefiniowana na Atut sztukmistrza (AT_Moc) | poprawione |
| D10 | tooltipy (stare) | Aimed: "poziom + Zręczność + 2k8" | MainRangedWeapon już zawiera Zręczność, więc modyfikator jest liczony dwa razy (potwierdzone przez autora jako zamierzone) | tooltip mówi teraz "dodatkowy modyfikator ze Zręczności" |
| D11 | tooltipy (stare) | Strażnik, Znikający łucznik "trafia Cię atakiem" | przerwanie OnPreDamage: reaguje na każde obrażenia od wroga | poprawione |

Do sprawdzenia w grze (oznaczone VERIFY w kodzie): ModifyTargetRadius dla Detonatora II/III, DamageBonus Cha w AT_SHOW_GRAND, pakiet 5 (poz. 14-20) niedotestowany, biegłość w sztyletach na istniejących postaciach może wymagać respeku.

---

## 2. Porządek w plikach projektu

Kopia robocza: `ArrowTrickster_cleaned.zip`. Oryginał nie był zmieniany. Nie wykonywano żadnego commita ani pusha (zgodnie z CLAUDE.md).

### 2.1 Usunięte (69 plików, w tym przeniesione)

- `tmp/` (6 plików: 5 PNG + `tmp_show_loca.tsv`): śmieci robocze, objęte .gitignore.
- Cały `_staging/` (około 52 pliki): nieaktualne kopie `Mechanics/*.lua` i `Tests/Cases/*.lua` (weryfikacja: różnią się od wersji produkcyjnych albo są z nimi identyczne, np. Shield.lua, Tempo.lua), pliki DATA_PATCH / INTEGRACJA / LOCA_I_REJESTR, Research_k20_Tarcza, sonda AT_PROBE_DMG, PATCH.diff, warianty `check_mod_*.py`, `offline_test`, `apply_data.py`, `gen_droll_data.py`, `handles.json`, `out/*`.

### 2.2 Przeniesione / przemianowane (9 plików)

| Było | Jest |
|---|---|
| `Arrow_Trickster_koncept_v6.md` | `docs/koncept_v6.md` |
| `decyzje_i_zmiany.md` | `docs/decyzje_i_zmiany.md` |
| `uuid_registry.md` | `docs/uuid_registry.md` |
| `raport_warstwa1_playtest.md` | `docs/raport_warstwa1_playtest.md` |
| `docs/STAN_PROJEKTU.md` | `docs/stan_projektu.md` |
| `docs/IKONY_LISTA.md` | `docs/ikony_lista.md` |
| `docs/TESTY_ZBIORCZE.md` | `docs/testy_zbiorcze.md` |
| `_staging/Shield/variant_B/gen_shield_tiers.py` | `tools/shield_tiers_variant_b/gen_shield_tiers.py` |
| `_staging/Shield/variant_B/Status_BOOST_ShieldTiers.txt` | `tools/shield_tiers_variant_b/Status_BOOST_ShieldTiers.txt` |

Wariant B tarczy (backend "tiers") jest referowany z Shield.lua, więc został zachowany w `tools/`.

### 2.3 Zmienione (aktualizacja ścieżek i nazw)

- Ścieżki: `CLAUDE.md`, `tools/check_mod.py` (linia 375: `docs/uuid_registry.md`), `tools/png_to_skill_icons.py`, `docs/*.md` (koncept_v4_zmiany, projekt_licznik_tury, projekt_pakiet2-5, raport_zamkniecia_2b, stan_projektu), komentarze w Lua (Constants, DebuffRoll, Shield, Tests/Cases/Combo i Live_P34), komentarze w `AT_DEBUG.txt` i `Status_BOOST.txt`. Historyczne wzmianki o `_staging` w `decyzje_i_zmiany.md` i `raport_zamkniecia_2b.md` zostawiono jako dziennik historii.
- Stats i loca: opisy (zadanie 3) oraz numery wersji w `Spell_*.txt`, `Passive.txt`, `Interrupt.txt`, `Status_BOOST.txt`, `Status_INVISIBLE.txt`, `english.xml`, `polish.xml`.
- Nowy plik: `docs/zmiany_tooltipow.md` (zestawienie przed/po) i niniejszy raport.

### 2.4 Zostawione celowo

- `tools/.cache/*` (cache vanilli dla `check_mod.py` i generatora rejestru).
- Zduplikowane DDS w GUI (Used / Missing / Highlight, standard BG3, generowane, grafika poza zakresem).
- `AT_DEBUG.txt` i `AT_Debug_Unlock` w progresji poz. 1 (znany bloker wydania, testy z niego korzystają; patrz 4.2).
- Nazwy plików w `Stats/Generated/Data` (konwencja BG3), starsze narzędzia `integrate.py`, `prog_add.py`, `spellid_add.py`, `cut_feature.py`.
- Brak pustych katalogów.

Weryfikacja po zmianach: ścieżki wewnętrzne (meta.lsx, Progressions.lsx, pliki loca, Lua `Ext.Require`) nie były dotknięte poza komentarzami. `check_mod.py` PASS, testy offline bez regresji.

---

## 3. Tooltipy w stylu Vanilla BG3

### 3.1 Co zrobiono

- Przepisano 106 handli opisów (EN i PL, ten sam contentuid, wersja podniesiona o 1 lub wyrównana EN/PL; wersje w `Public/Stats` zsynchronizowane). Pełne zestawienie przed/po: `docs/zmiany_tooltipow.md`.
- Dodano tagi `LSTag` (wcześniej były tylko 3): ułatwienie/utrudnienie, rzut obronny, test ataku, akcja, akcja dodatkowa, reakcja, tymczasowe punkty wytrzymałości, trafienie krytyczne, Klasa Pancerza, prędkość ruchu, zasób AT_Tricks, oraz statusy, zaklęcia i pasywki moda (`Type="Status"`, `Type="Spell"`, `Type="Passive"`). Format kluczy zweryfikowany w [dokumentacji tagów LSTag na mod.io](https://mod.io/g/baldursgate3/r/lstags-wip) oraz w [konwencjach pisania tooltipów](https://github.com/doombubbles/bg3-mods/blob/main/docs/BG3_STATS_AND_TOOLTIP_WRITING_CONVENTIONS.md).
- Terminologia PL: zdolność (zamiast "skill/skille"), triki/trik/trików (zamiast "Tricki"), negatywny efekt (zamiast "debuff"), test ataku, rzut obronny, ułatwienie/utrudnienie, akcja/akcja dodatkowa/reakcja, Klasa Pancerza, obrażenia kłute/cięte; Atut sztukmistrza zamiast "Moc/Power".
- Statusy: styl "Otrzymuje 1k4 obrażeń od cięcia na początku każdej tury" i "Kara 1k4 do testów ataku i rzutów obronnych".
- `TooltipUpcastDescription` w repozytorium nie występuje (klasa nie ma ulepszania czarów slotami), więc brak pól do zmiany. `TooltipDamageList`, `TooltipAttackSave` i `TooltipStatusApply` zostały sprawdzone względem formuł i nie wymagały zmian.

### 3.2 Błędy opisów względem kodu (poprawione w tekście)

| Wpis | Błąd w starym opisie | Stan w kodzie / poprawka |
|---|---|---|
| AT_Piercing_II/III, AT_PiercingRank_II | "Power", "kość broni" | kość broni to `max(1, MainRangedWeapon - modyfikator Zręczności)` obrażeń kłutych; rzut obronny na Siłę, ST 8 + biegłość + modyfikator Charyzmy; udany rzut = pełne obrażenia bez efektów; Atut sztukmistrza dodany |
| AT_Detonator | "Power" | Atut sztukmistrza |
| AT_VANISHED | brak Ułatwienia i braku ataków okazji; brak końca na koniec tury atakującego | Boosts: `Advantage(AttackRoll)`, `IgnoreLeaveAttackRange`; koniec zgodnie z G9 |
| AT_VanishingArcher, AT_Interrupt_Vanish | "trafia Cię atakiem" | przerwanie `OnPreDamage`: każde obrażenia od wroga (reakcja + 1 Trik) |
| AT_Aimed I-III | niejasny modyfikator, brak kary -1, brak blokady | kara -1 do testu ataku (pasywka AT_Aimed_I), I/II unieruchamiają (blokada Kroku w mroku i Detonatora), III zmniejsza prędkość o połowę |
| AT_ShadowArcher, AT_IN_SHADOW | "wszystkie zdolności kosztują 1 Trik mniej" | tylko Aimed I-III, Piercing II/III i Teleporting kosztują 1; dodatkowo dopłaty Szybkich sztuczek i koszt Kroku w mroku maleją o 1 |
| AT_Moc | brak informacji o połowie kości | połowa kości przy Salwie I, odbiciach Rozszczepionego strzału i wybuchu Echa III; Powalenie liczy się jako negatywny efekt |
| AT_Sleight, AT_GrandFinale | "tylko w walce" | egzekwowane jest tylko "raz na walkę" (D8) |
| AT_Detonator (params) | DescriptionParams pokazują tylko rangę I | tekst zawiera wartości rang II/III stałe w opisie; patrz uwaga niżej |
| Strażnik I-III | rozwlekłe, powtórzone | ujednolicone, z kosztami (2; 2/4; 2/3/6/10/15) |
| PL w ok. 10 miejscach | "Tricki", "skill/skille" | "triki", "zdolność" |

Nie zmieniano: AT_PRONE (dziedziczy tekst vanilla), AT_Evasion, AT_ExtraAction, AT_ExtraAction_20, DEBUG (tylko wersja deweloperska).

### 3.3 Rozbieżności zgłoszone, nie poprawiane w kodzie

- AT_SHIELD_TEMPHP (status martwy, fallback "tiers"): opis i `Boosts` używają `max(1, Zręczność)`, a reguła tarczy to `max(1, Zręczność + Charyzma)`. Opis zgodny ze statusem, ale status niezgodny z regułą; nieużywany w ścieżce domyślnej.
- Statusy nie mają `DescriptionParams`; liczby (1k4, 2k4, 3 m, 6 m) są wpisane w tekst. Są zgodne z `Boosts`/funktorami, ale zmiana wartości wymaga ręcznej edycji loca. Zalecenie: dodać `DescriptionParams` (np. `DealDamage(1d4,Slashing)`, `Distance(3)`).
- Detonator: `DescriptionParams = DealDamage(2d6,Force);2` pokazują tylko rangę I; rangi II/III są opisane tekstem.
- ST rzutu Przebijającego strzału liczony w SpellRoll (8 + biegłość + Cha). Okienko vanilla może pokazać własną wartość ST; w opisie podano formułę wprost. Do sprawdzenia w grze.

---

## 4. Raport audytowy

### 4.1 Martwe punkty i osierocone wpisy

| Wpis | Problem | Zalecenie |
|---|---|---|
| AT_SPLIT_CARRY_BLEED / POISON / BURN / BANE / EXPOSE | statusy oznaczone jako przestarzałe, bez referencji | usunąć wraz z handlami loca |
| AT_QUICK_USED | używany tylko przez `check_mod.py` | usunąć albo wpiąć |
| AT_SHIELD_TEMPHP | martwy w ścieżce domyślnej (fallback "tiers"), niezgodny z regułą tarczy | usunąć lub zsynchronizować |
| AT_Piercing_Base | nigdy nie przyznawany w progresji | usunąć albo wpiąć |
| Ukryte puste pasywki w progresji: AT_Tempo_Reset (poz. 1), AT_Split_I / Split_Track / Split_Carry2 (poz. 5); żywa jest tylko Split_Carry1 | puste wpisy przyznawane, każdy obciąża listę pasywek postaci | scalić lub usunąć puste |
| Podwójny wiersz poz. 1 (multiclass + główny) z tymi samymi pasywkami | zgodne z założeniem multiclass, ale lista powielona | zostawić, ale zweryfikować pulę zasobów w obu wierszach (zrobione, występuje w obu) |
| AT_Debug_* + AT_Debug_Unlock w progresji poz. 1 | pasywka debug w buildzie dla graczy | usunąć przed wydaniem (bloker E12) |
| Handle loca | 319 użytych z 319 zdefiniowanych, brak sierot po stronie loca | bez zmian |

### 4.2 Błędy i ryzykowne miejsca

- Brak literówek w funktorach wykrytych przez `check_mod.py` (IF/ApplyStatus/DealDamage) i testy offline. Ostrzeżenia zostają legacy WARN (lista "moj debuff" w 32 kopiach po 12 statusów; binarny UUID DUMMY).
- Limit długości wartości danych: `Splitting` kiedyś 4718 znaków zawiesiło grę (CLAUDE.md). Statusy Szybkich sztuczek (QUICK_COST_0/1/2/4/8, SHADOW_*, IN_SHADOW) powtarzają listy po 41 SpellId i leżą blisko limitu około 4000 znaków. Każda kolejna zdolność na liście grozi przekroczeniem limitu.
- AT_Sentinel: `HasStringInSpellRoll('Attack')` i `DistanceToEntityGreaterThan(18, ...)`: brak testu widoczności (D3); Strażnik wyklucza Polymorph i Incapacitated, Znikający łucznik wyklucza SG_Polymorph poza Disguise. Do sprawdzenia w grze.
- Wieloklasowość: Tarcza liczy limit z `ClassLevel(AT_ArrowTrickster)` (poprawne). Pula trików jest w obu wierszach poz. 1 (poprawne). Progi rang i listy zaklęć zależą od poziomu klasy, co należy sprawdzić w grze przy multiclassie.
- Reset postaci (Withers): `QoL_ProgressionSync` dopisuje brakujące wpisy AT_ (`!at_sync apply` usuwa nadmiarowe); AT_VANISHED ma `SG_RemoveOnRespec`. Do sprawdzenia w grze: czy statusy trwałe z przełączników (AT_SENTINEL_STANCE, AT_QUICK_ON) i zasób AT_Tricks są poprawnie czyszczone po respeku.
- Konflikty z innymi modami: meta.lsx nie deklaruje zależności od UnlockLevelCurve, a poz. 13-20 od niej zależą (inne mody poziomów 13+ mogą nadpisać krzywą); w analizie statycznej wszystkie wpisy mają prefiks AT_ i nie wykryto nadpisań wpisów vanilli.
- AT_Aimed: podwójny modyfikator Zręczności jest zamierzony (potwierdzone przez autora); skutki dla balansu w 4.4.

### 4.3 Optymalizacja i szybkość

1. `Events.lua` rejestruje około 16 nasłuchiwaczy Osiris przy starcie. `StatusApplied` ma 12 handlerów (DebuffRoll, Detonator, GrandFinale, Ladder, LongShow, Piercing, QuickTricks, Sentinel, Shield, Splitting, TurnCounter, Vanish) uruchamianych dla każdego statusu na każdej istocie. Dodać wczesne wyjście: nazwa statusu bez prefiksu `AT_` albo postać bez klasy AT_ArrowTrickster kończy funkcję w pierwszej linii (oszczędność największa w dużych walkach).
2. Kolejne zbiory handlerów: `LeftCombat` 8, `LevelGameplayStarted` 8, `TurnEnded` 5, `TurnStarted` 4. Skonsolidować do jednego dyspozytora na zdarzenie z tablicą handlerów per mechanika (jedno przejście, wspólne `U.IsAT(char)`).
3. `Bridge` odpytuje co 500 ms (`Events.Every(500)`): zastąpić zdarzeniami (StatusApplied/Removed, TurnStarted) albo wydłużyć do 1000-1500 ms i wyłączyć poza walką.
4. Testy (`TestRunner`, `Cases/*`, `Watch`, `Spawn`, około 3500 linii) ładowane w produkcji przez `BootstrapServer`: wyłączyć w buildzie dla graczy (flaga w Config.json albo osobny `BootstrapServer` w buildzie dev).
5. Listy 41 SpellId powtórzone w statusach Szybkich sztuczek i cieniowych wariantach, w AT_Ace/AT_Ace_Miss (42 SpellId przy każdym `OnAttack`) i AT_Ladder_Track: wygenerować jedną listę z `at_registry.json` i użyć wspólnego warunku (np. własny tag w SpellData `Requirements`/`SpellContainerID` zamiast długiego `SpellId(...) or ...`); zmniejsza ryzyko limitu 4000 znaków.
6. Lista 12 statusów "MY_DEBUFF" skopiowana 32 razy (WARN legacy): jedna zmienna w generatorze albo własny `StatusGroup` w Stats.
7. AT_ShadowArcher sprawdza zasłonięcie przy każdym `OnMovedDistance`: ograniczyć do ruchów w walce i do zmiany stanu (cache poprzedniego stanu).
8. AT_TricksPool przeliczana przy `OnCreate`, `OnEquip` i odpoczynkach: wystarczy przy zmianie cech (level up, respec).
9. Shield subskrybuje `ActionResources` na każdej postaci: ograniczyć do postaci z AT_ShieldOfTricks.
10. TurnCounter (704 linii) jest wspólnym licznikiem dla wielu mechanik: warto przenieść do niego liczniki z Showman/Ladder, żeby uniknąć powtórnego liczenia tych samych zdarzeń (reguła OWNS: jedna mechanika w jednym miejscu).

### 4.4 Luki (bez grafiki i ikon)

**Dźwięki**
- `CastSound`/`TargetSound`: częściowo (Sentinel_Shot, Detonator_Strike); brak dla Lacerating*, Volley*, Aimed*, Echo*, Piercing*, Teleporting, UmbralStep*, Sleight*, GrandFinale, Vanish_Step.
- `VocalComponent`: nigdzie nie występuje (brak okrzyków/wokalizacji).

**Flagi AI (`AIFlags`, `Intent`)**
- `AIFlags` występuje 4 razy (Sleight, GrandFinale, Teleporting, Vanish_Step). Brak na Lacerating*, Volley*, Aimed*, Echo*, Piercing*, Detonator, UmbralStep*, Splitting. Przeciwnicy/towarzysze kontrolowani przez AI nie użyją tych zdolności albo użyją ich nieprzewidywalnie. Zalecane: `AIFlags = CanNotUse...` bądź `Intent` per zaklęcie (np. `Damage`, `Debuff`, `Utility`, `Teleport`), `PrepareEffect`/`CastTextEvent` uzupełnić tam, gdzie brakuje.

**Opisy poziomów w progresji**
- `ProgressionDescriptions.lsx`: brak wpisów dla Longbows, HandCrossbows, HeavyCrossbows, Longswords, Daggers (D7); brak opisów dla pasywek, które nie mają osobnego wiersza w UI awansu.
- Brak `TooltipUpcastDescription` (nie wymagane, brak slotów).

**Brakujące interakcje**
- Uciszenie: `IgnoreSilence` ma tylko kilka zdolności (m.in. Strzał strażnika, Znikający łucznik, Debug). Pozostałe nie mają flagi, więc zachowanie przy Ciszy zależy od domyślnych reguł gry (do sprawdzenia w grze). Ustalić, czy łucznik ma być odporny (wtedy `IgnoreSilence` na wszystkich zdolnościach strzeleckich) czy podatny.
- Kontrzaklęcie: Strażnik używa `Counterspell()` tylko na atakach (`HasStringInSpellRoll('Attack')`); nie ma interakcji z kontrzaklęciem ani rozproszeniem skierowanymi na samą postać.
- Koncentracja: brak zdolności zrywających lub utrzymujących koncentrację; Wymierzony strzał/Detonator nie ma testu koncentracji celu.
- Dzika forma/Polymorph: tylko Vanish wyklucza SG_Polymorph, Strażnik wyklucza Polymorph/Incapacitated; pozostałe zdolności (Teleporting, Krok w mroku, Detonator) nie mają warunku formy.

**Meta i produkcja**
- `meta.lsx`: brak Tags/Type/TargetModes; opis tylko EN; pusty węzeł `Scripts`; `Version64` = 36028797018963968 (1.0.0.0); zależności GustavDev + GustavX; autor "Piotrek"; brak zależności UnlockLevelCurve, mimo że poz. 13-20 się na niej opierają. Config.json: `RequiredVersion 33`, `FeatureFlags ["Lua"]`.

**Balans**
- Wymierzony strzał III: broń + poziom + dodatkowa Zręczność + 4k8, plus Atut sztukmistrza; warto przeliczyć na wysokich poziomach względem Detonatora.
- Atut sztukmistrza 4k4 od poz. 13 w każdym trafieniu zdolnością, plus Detonator 2k10 x 4 + Atut.
- Szybkie sztuczki: dopłata rośnie do 8 Triku; od poz. 16 sekwencja 1/1/2/4/8 (Rozpęd). Sprawdzić względem puli Trików na poz. 17+.
- Strażnik III: koszt przechwyceń 2/3/6/10/15 Triku w rundzie, bez limitu na walkę; sprawdzić, czy nie zdominuje walk przeciw wielu pojedynczym atakom.
- Baśniowa łowczyni: trafienie krytyczne na 19-20 przy wszystkich atakach klasy (razem z innymi źródłami krytyków mnoży się szybko).
- Tarcza ze sztuczek: do 3 x poziom klasy tymczasowych punktów wytrzymałości na walkę.
- Wiele zdolności zależy od rzutu triku k20 z ułatwieniem przy 7+ (około 91% sukcesu): efekty prawie zawsze wchodzą; jeśli ma być tu ryzyko, próg należy podnieść.

---

## 5. Co dalej (kolejność zalecana)

1. Zdecydować: Sleight/Grand Finale wymaga walki czy nie (D8) oraz czy łucznik ignoruje Uciszenie.
2. Usunąć martwe wpisy z 4.1 wraz z handlami loca (zachowując zasadę dwujęzyczności).
3. Wczesne wyjścia w handlerach `StatusApplied` i wyłączenie testów w buildzie dla graczy (4.3, punkty 1 i 4).
4. Uzupełnić `AIFlags`, dźwięki i `ProgressionDescriptions` (4.4).
5. Test w grze: Detonator II/III (zasięg), Show Grand, pakiet 5, respec, multiclass.
