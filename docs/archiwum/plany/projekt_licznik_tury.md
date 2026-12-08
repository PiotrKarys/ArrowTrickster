# Pakiet 1: licznik tury (projekt, wersja 2, 2026-11-29 wieczór)

Status: **wdrożony i przetestowany (P1-A, P1-B 2026-11-30), pakiet zamknięty.** Szczegóły: pkt 13–14, `decyzje_i_zmiany.md`. Wersja 1 (z 2026-11-29) zastąpiona; zmiany: pkt 12.
Zakres: licznik tury, Szybkie sztuczki bez rang (dopłata 1/2/4/8), Showman, drabinka zwrotów. Źródło: koncept v6 pkt 3, 5, 6, 7.
Poza pakietem (licznik ma na nie miejsce): Rozpęd (16), Wielki finał (20), Wielki pokaz (18), Szybka ręka III, zniżka w ciemności.

Oznaczenia źródeł: **[V]** vanilla (plik:linia w `UnpackedData`), **[M]** dane lub kod moda, **[L]** zmierzone w logu z gry, **nie wiem** = brak dowodu, wtedy jest test.

## 1. Podział Data / Lua
- **Dane:** koszt widoczny i blokada (warianty kosztu), premia do trafienia (`Boosts` statusu), aura sojuszników, zwroty akcji (statusy z `OnApplyFunctors`), haki zdarzeń (`OnAttack`, `OnCast`). Wszystko widać w tooltipie i dzienniku walki.
- **Lua:** liczy i przestawia **statusy-znaczniki** (próg dopłaty, „premia uzbrojona”, poziom Show, zwrot drabinki). Nie zmienia kosztów i nie liczy premii. Odstępstwo od decyzji 1 przy progu dopłaty zatwierdził autor (pkt 9, decyzja 4).
- **Bez fallbacku bez SE** (CLAUDE.md): bez Lua Szybkie sztuczki i Showman nie działają. Tak ma być, nie obchodzimy tego danymi.

## 2. Kolejność zdarzeń (to, co wiemy, i to, czego nie wiemy)
| Zdarzenie | Względem rzutu na trafienie tego samego skilla | Dowód |
|---|---|---|
| `UsingSpell` | **przed** rzutem, ok. 0,93 s wcześniej | [L] `AT_ScriptLog.txt` z 2026-11-28, wiersze 324–328: `UsingSpell AT_Probe_Ctrl #1 (+0 ms)`, `StatusApplied AT_PROBE_HIT … +934 ms` |
| `UsingSpell` przy wariancie Szybkich sztuczek | podaje nazwę spella bazowego (np. `AT_Lacerating_Bleed`) | [L] `AT_WatchLog.json`, wpis `id 2` (`quickTricks: true`); wpis otwiera `UsingSpell` ([M] `Tests/Watch.lua:186`) |
| `UsingSpell` a pobranie kosztu | **nie wiem** (komentarz [M] `Tests/Watch.lua:192` zakłada, że może przyjść po pobraniu) | test T1.3 |
| hak `OnAttack` (znaczniki zdarzeń) | **po** rzucie (warunki `IsMiss()`/`IsCritical()` znają wynik) | [M] `AT_Split_Carry1` (Passive.txt), działa od 2026-11-28 |
| `CastedSpell` | **nie wiem**: w żadnym logu nie ma jego znacznika czasu względem rzutu; Watch czeka 2,5 s po nim ([M] `Tests/Watch.lua:18`) | test T1.2 (build 1 loguje czasy) |
| hak `OnCast` przełącznika | tylko gdy przełącznik włączony | [L] `AT_WatchLog.json` wpis `id 1` (bez `AT_QUICK_USED`) i `id 2` (z nim) |

**Wniosek dla projektu (B1):** premia Showmana nie zależy od `CastedSpell`. O premii decyduje Lua przy `UsingSpell` (zmierzone: przed rzutem), a znacznik „premia uzbrojona” trwa do następnego `UsingSpell`. Dzięki temu skill nie traci własnej premii niezależnie od tego, kiedy przychodzi `CastedSpell`, a wszystkie rzuty jednego użycia (cele Salwy, skoki Splittinga) widzą ten sam stan. `CastedSpell` służy tylko do zwrotu drabinki za 4. skill (po pobraniu kosztu).

## 3. Licznik tury (`Mechanics/TurnCounter.lua`, `-- OWNS: TurnCounter`)
Jedno źródło prawdy o tym, co postać zrobiła w bieżącej turze i bieżącym ciągu Show. Showman, Szybkie sztuczki i drabinka czytają z niego i subskrybują jego zdarzenia.

**Wejście** (listenery tylko w `Core/Events.lua`; nowe zdarzenia Osiris do dopisania w tabeli `OSIRIS`):
- `TurnStarted`, `TurnEnded`, `CombatRoundStarted`, `LeftCombat` (już są, [M] `Core/Events.lua:16–29`);
- `UsingSpell` (już jest, `Core/Events.lua:22`), `CastedSpell` (`:23`), `StatusApplied` (`:24`);
- **nowe:** `StatusRemoved` (arność 4: obiekt, status, sprawca, id) [V] Gustav `Goals/Act1a_Camp.txt:1766`; `KilledBy` (arność 4: ofiara, właściciel ataku, atakujący, id) [V] Gustav `Goals/Act1_CRA_Escape_Mindflayer.txt:136`.

**Klasyfikacja spella** (rejestr `tools/at_registry.json`, generowany do `Core/Registry.lua`):
- `grupa_showmana`: warianty jednego skilla = jedna grupa (Lacerating: 7 nazw = `LACERATING`);
- **nowa flaga `neutralny_show`** (B7): `AT_Sleight` dostaje `grupa_showmana: null` i `neutralny_show: true`; później Umbral Step;
- `wewnetrzny` (skoki Splittinga, powrót Echa): ignorowane przez Show;
- zwykły atak: **nie** z `CastedSpell`. Reset Show bierze ten sam sygnał co Tempo (B6): `StatusApplied` znacznika `AT_TEMPO_ATTACKED` z haka `AT_Tempo_Track` ([M] Passive.txt, `OnAttack`, `DETECT = "status"` w [M] `Mechanics/Tempo.lua:39`). Bez drugiego detektora.

**Stan na postać** (ModVars `AT_State`, klucze `AT_Turn_<pole>_<uuid>`, wartości proste jak w Tempo):
- `key`: klucz tury = `walka#runda#postać`;
- `chain`: grupy **bieżącego ciągu** Show (A1), napis `"LACERATING,AIMED"`; `show`: długość ciągu;
- `quick`: liczba użyć Szybkich sztuczek w turze;
- `ladderSrc`: źródła drabinki użyte w turze (`crit,kill,show4`); `ladderStep`: liczba zwrotów w turze (0–3);
- `pending4`: 4. skill czeka na `CastedSpell` (zwrot po pobraniu kosztu).

**Leniwy reset tury (A3):** każde zdarzenie najpierw woła `Turn.Ensure(char)`. Jeśli klucz tury się zmienił, stan tury jest czyszczony, zanim zdarzenie zostanie policzone. Kolejność `TurnStarted` względem innych zdarzeń przestaje mieć znaczenie.
- **Wczesny start tury przez Echo:** powrót Echa odpala się, gdy na strzelcu wygasa `AT_ECHO_OWNER` (`TickType StartTurn`, `OnRemoveFunctors … UseSpell(AT_Echo_Return,…)`, [M] Status_BOOST.txt). Lua traktuje `StatusRemoved(AT_ECHO_OWNER)` na postaci jako sygnał „zaczęła się Twoja tura”: woła `Ensure` i ustawia „w turze”. Zabójstwo powrotem Echa trafia więc do drabinki **nowej** tury.
- Powrót Echa nie ma `SpellRoll` (zawsze trafia, [M] Spell_Shout.txt:52), więc **nie może dać krytyka**. Z A3 realnie liczy się tylko zabójstwo.

**Zdarzenia wewnętrzne:** `OnTurnStart(char)`, `OnSkillUse(char, spell, group)` (przy `UsingSpell`), `OnSkillDone(char, spell)` (przy `CastedSpell`), `OnShowReset(char, why)`, `OnTurnEnd(char)`.
**Strażnik duplikatu** jak Tempo (E11). **Przerwany rzut:** brak `CastedSpell` w ciągu 10 s po `UsingSpell` cofa licznik tego użycia (wzorzec `ABORT_MS`, [M] `Tests/Watch.lua:19`).
**Diagnostyka:** `!at_turn` (stan), `AT_TurnLog.json` (200 ostatnich zdarzeń **ze znacznikami czasu** `UsingSpell` / znaczników `OnAttack` / `CastedSpell`: dowód do pkt 2).

## 4. Szybkie sztuczki: dopłata 1/2/4/8

### 4.1 Struktura (B5: wersja główna = statusy progu)
- **Przełącznik** `AT_QuickTricks` zostaje. Jego `Boosts` przestaje nieść warianty. Dochodzi `ToggleOnFunctors` `ApplyStatus(SELF,AT_QUICK_ON,100,-1)` i `ToggleOffFunctors` `RemoveStatus(SELF,AT_QUICK_ON,100,-1)`.
  Wzorzec [V] `Metamagic_Twinned`: Shared `Stats/Generated/Data/Passive.txt:1175–1176`, status `TWINNED_ON` Shared `Status_BOOST.txt:660`. Wyłączanie po rzucie: `ToggleOffContext OnCastResolved` (już jest, jak [V] Passive.txt:1178).
- **4 statusy progu** `AT_QUICK_COST_1`, `_2`, `_4`, `_8`. Lua trzyma na postaci dokładnie jeden. Każdy ma w `Boosts`:
  `IF(HasStatus('AT_QUICK_ON',context.Source)):UnlockSpellVariant(<lista>,ModifyUseCosts(Add,AT_Tricks,<N>,0),ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint),ModifyIconGlow(),ModifyTooltipDescription())`.
  Wzorce: `UnlockSpellVariant` w `Boosts` statusu [V] GustavDev `Status_BOOST.txt:11892`; `IF(...)` przed `UnlockSpellVariant` [V] GustavX `Passive.txt:737` (tam z `HasPassive`); `IF(HasStatus('X', context.Source))` w `Boosts` [V] GustavDev `Passive.txt:4165`. **Połączenie `IF(HasStatus)` + `UnlockSpellVariant` nie ma wzorca 1:1**, sprawdza je krótki test (T1.1).
- **Zapas, gdy T1.1 nie przejdzie:** statusy progu bez `IF`; Lua nakłada próg tylko, gdy na postaci jest `AT_QUICK_ON` (`StatusApplied`/`StatusRemoved` `AT_QUICK_ON`), i zdejmuje go razem z nim. Te same dane, inna bramka.
- **Długości pól** (pomiar na obecnej liście 13 SpellId, 381 znaków; projekcja na 16 SpellId po pakietach 2–4: + Piercing, Teleporting, Glyph; Umbral Step to akcja bonusowa, a Detonator jest wyłączony z Szybkich sztuczek):

| Układ | 13 SpellId | 16 SpellId |
|---|---|---|
| 4 progi w jednym `Boosts` pasywki (wersja 1 projektu) | ok. 2 320 | ok. 2 670 (z progiem 0 Wielkiego finału ok. 3 340) |
| **status progu, jedno pole** | **ok. 575** | **ok. 660** |

  Statusy progu nie rosną z liczbą progów. Wielki finał (próg 0) i Rozpęd (inna tabela) to wtedy nowy status albo inna tabela w Lua, bez wydłużania pól.

### 4.2 Liczenie (B3)
- Hak `OnCast` przełącznika **zostaje**, ale nakłada znacznik zdarzenia zamiast blokady: `StatsFunctors` `ApplyStatus(SELF,AT_QUICK_EV,100,0)` (wzorzec znaczników zdarzeń z czasem 0: [M] `AT_Split_Carry1` → `AT_SPLIT_EV_HIT`; ukryte flagi jak [M] `AT_TEMPO_ATTACKED`).
- Lua liczy użycia z `StatusApplied(AT_QUICK_EV)`, a nie z `CastedSpell` i stanu przełącznika (przełącznik gaśnie przy `OnCastResolved`). Po użyciu: 1. → próg `_2`, 2. → `_4`, 3. → `_8`, kolejne zostają na `_8`. Start tury (`Ensure`): próg `_1`.
- `AT_QUICK_USED` (blokada „raz na turę”) przestaje być nakładany. Wpis zostaje pusty dla save'a (decyzja 3).
- Ryzyko: czy `OnCast` przychodzi po pobraniu kosztu bieżącego rzutu (inaczej bieżący rzut zapłaciłby już nowy próg). Test T1.3, a Watch mierzy koszt każdego rzutu sam.

### 4.3 Przełącznik: dostępność i opis (B4)
- **`EnabledConditions`:** zależne od progu. Przełącznik jest aktywny, gdy stać Cię na samą dopłatę (najtańszy przyspieszany skill, Splitting, kosztuje 0 Tricków):
  `(HasStatus('AT_QUICK_COST_1',context.Source) and HasActionResource('AT_Tricks',1,0,false,false,context.Source)) or (… _2 … 2 …) or (… _4 … 4 …) or (… _8 … 8 …)`.
  Wzorzec `HasActionResource(...)` = obecne pole [M] `AT_QuickTricks.EnabledConditions`. Długość ok. 450 znaków. `EnabledContext` już ma `OnStatusApplied;OnStatusRemoved` [M].
- **`TooltipUseCosts`:** pole stałe (dziś `AT_Tricks:1`). **Nie znam wzorca dynamicznego kosztu w tooltipie przełącznika** (nie wiem, czy w ogóle się da). Propozycja: usunąć `TooltipUseCosts`. Opis przełącznika mówi „dopłata rośnie w turze: 1, 2, 4, 8”. Bieżącą dopłatę pokazuje widoczny status progu na pasku statusów („Szybkie sztuczki: dopłata 2”). Sam koszt w tooltipie przyspieszonego skilla gra liczy z wariantu (`ModifyUseCosts`), więc tam jest prawdziwy.

## 5. Showman
**Reguły** (koncept v6 pkt 6 + A1): ciąg = kolejne **różne** skille (różne grupy) w Twojej turze. Skill z grupy, która **już jest w bieżącym ciągu**, to powtórka: Show = 0, lista grup ciągu czyszczona, a powtórka się nie liczy (decyzja 1). Wariant tego samego skilla (Krwawa rana → Toksyna) to powtórka. Reset także przez zwykły atak (B6) i koniec tury. Neutralne (`neutralny_show`) i wewnętrzne niczego nie zmieniają. Liczy się użycie, a nie trafienie.

**Decyzja przy `UsingSpell` skilla X (Lua):**
1. X neutralny albo wewnętrzny: bez zmian.
2. X z grupy w ciągu: reset (Show 0, ciąg pusty), zdjęcie `AT_SHOW_ARMED`.
3. X nowy: jeśli Show ≥ 1, nakłada `AT_SHOW_ARMED`, inaczej zdejmuje. Potem Show + 1, grupa do ciągu, wskaźnik Show (pkt 5.2). Gdy Show staje się 4: `pending4` (drabinka po `CastedSpell`) i aura sojuszników.

**Premia (dane):** `AT_SHOW_ARMED` (ukryty) ma w `Boosts` jedną listę zamiast `IF` na każdą grupę:
`IF(<SpellId skilli Showmana i skoków Splittinga>):RollBonus(Attack, CharismaModifier)`.
Wzorce: `RollBonus(Attack, StrengthModifier)` [V] Honour `Passive.txt:515`; `CharismaModifier` jako wartość w `Boosts` [V] SharedDev `Status_BOOST.txt:1548`; `IF(SpellId(...))` w `Boosts` [V] SharedDev `Passive.txt:2381`. `RollBonus(Attack, CharismaModifier)` dokładnie w tej postaci: brak wzorca 1:1, test T2.4.
Długość: ok. 840 znaków dla 20 SpellId, a wersja z `IF` na grupę miała ok. 1 270 i rosła z każdą grupą.

**Skoki Splittinga (B2):** skoki mają inne SpellId (`AT_Split_Hop`, `_Hop3`, `_Hop4`, `_Hop5`) i nie dostają własnego `UsingSpell` (raport 21:59, [M] `Core/Events.lua:19` dla `UsingSpellOnTarget`; dla `UsingSpell` **nie wiem**, Lua i tak ignoruje spelle wewnętrzne). Są na liście `IF` w `AT_SHOW_ARMED`. Znacznik ustawiony przy `UsingSpell` strzału startowego trwa do następnego `UsingSpell` skilla, więc skoki mają **dokładnie tę premię, którą miał strzał startowy**: Splitting jako 1. skill ciągu → bez premii także na skokach, Splitting jako 2.+ → premia na wszystkich skokach. Osobny znacznik przenoszący nie jest potrzebny. Jeśli T1.2 pokaże `UsingSpell` dla skoków, Lua je pomija (flaga `wewnetrzny`).

**Po 4. skillu:** `AT_SHOW_FINALE` na Tobie do początku Twojej następnej tury, z aurą 6 m: `AuraRadius "6"`, `AuraStatuses "IF(Ally() and not Self()):ApplyStatus(AT_SHOW_ALLY)"`, a `AT_SHOW_ALLY` daje `RollBonus(Attack,1)`. Wzorzec aury [V] SharedDev `Status_BOOST.txt:37–38` (`IF(Ally() and not Tagged('INANIMATE'))`); `RollBonus(Attack, 1)` 13 wystąpień w vanilli. `not Self()` w `AuraStatuses`: **nie wiem**, czy działa; zapas: `AT_SHOW_ALLY` z warunkiem w `Boosts`.

### 5.2 Wskaźnik Show na pasku (C2)
- **Propozycja:** 4 widoczne statusy `AT_SHOW_1` … `AT_SHOW_4` (4 = „4 i więcej”), jedna ikona z vanilli, `using` z `AT_SHOW_1` (bez powtarzania pól). Koszt: 4 wpisy + 8 uchwytów loca (nazwa i opis EN/PL). Lua zawsze trzyma najwyżej jeden.
- Tańsza opcja: jeden status ze `StackType` pokazującym liczbę stosów. **Nie wiem**, czy BG3 pokazuje liczbę stosów na ikonie dla `BOOST`. Bez wzorca nie polecam.
- Ikona: `Action_Perform_Lute` [V] GustavDev `Status_BOOST.txt:10304` (motyw sceny); zapas `statIcons_Momentum` [V] Gustav `Status_BOOST.txt:1944`.

## 6. Drabinka zwrotów (od poz. 5, tylko w Twojej turze)
- **Bramka:** `HasPassive('AT_Ladder')` (pkt 7) i „w turze” według licznika (z wczesnym startem przez Echo, pkt 3).
- **Źródła, każde raz na turę:**
  - **krytyk skilla AT:** nowy ukryty hak `AT_Ladder_Track` (`OnAttack`, lista SpellId skilli AT **bez** skoków Splittinga, `IF(IsCritical()):ApplyStatus(SELF,AT_LADDER_EV_CRIT,100,0)`); wzorzec [M] `AT_Split_Carry1`. Krytyk Salwy na kilku celach daje jedno źródło, bo źródło działa raz na turę;
  - **zabójstwo:** `KilledBy`, gdy właściciel ataku albo atakujący = AT (decyzja 3: każde zabójstwo przypisane AT, także od Mocy i skoku). Ryzyko: czy obrażenia ze statusów nakładanych z Lua (skoki) przypisują zabójstwo strzelcowi (T2.6);
  - **4. skill ciągu:** `pending4` przy `UsingSpell`, zwrot dopiero przy `CastedSpell` tego skilla, czyli po pobraniu jego kosztu. Inaczej zwrot akcji przed pobraniem kosztu by przepadł.
- **Szczeble:** 1. zwrot w turze = akcja, 2. = akcja bonusowa, 3. = Trick. Lua nakłada widoczny status z `OnApplyFunctors`:
  `AT_LADDER_ACTION` → `RestoreResource(ActionPoint,1,0)` [V] SharedDev `Spell_Target.txt:7792`; `AT_LADDER_BONUS` → `RestoreResource(BonusActionPoint,1,0)` (wzorzec [V] tylko w postaci `RestoreResource(BonusActionPoint, 100%, 0)`, 9 wystąpień; z liczbą 1: test T2.5); `AT_LADDER_TRICK` → `RestoreResource(AT_Tricks,1,0)` [M] (Lacerating, Spell_Projectile.txt:40). Status z `OnApplyFunctors` nakładany z Lua działa: [M] `AT_SPLIT_DMG` (test 2026-11-28).
- **A2:** szczebel „akcja”, gdy akcja nie jest wydana: `RestoreResource` nic nie dodaje ponad maksimum, szczebel przepada. Bez logiki przeskoku.

## 7. Pasywki-znaczniki, progresja, loca, UUID, ikony (C1)
- **`AT_Showman`** (poz. 3) i **`AT_Ladder`** (poz. 5): widoczne pasywki (nazwa, opis, ikona), bez logiki w danych. Lua sprawdza `HasPassive`. Drabinka przed poz. 5 nie działa.
- **Progresja:** `PassivesAdded` wierszy poz. 3 i 5 w `Progressions.lsx` (wiersze istnieją, nowych UUID nie ma). `ProgressionData.lua` generuje build. `QoL_ProgressionSync` dokłada pasywki na istniejącym save'ie (`!at_sync`).
- **Rejestr:** `passives` + `AT_Showman`, `AT_Ladder`; flaga `neutralny_show` (B7); `kosztuje_akcje` bez zmian.
- **Nowe wpisy (nazwy robocze):**

| Wpis | Typ | Widoczny | Loca (EN+PL, ten sam uchwyt) |
|---|---|---|---|
| `AT_Showman`, `AT_Ladder` | PassiveData | tak | 2 × (nazwa, opis) |
| `AT_Ladder_Track` | PassiveData (hak `OnAttack`) | nie | nazwa techniczna jak `AT_Tempo_Track` |
| `AT_QUICK_ON`, `AT_QUICK_EV` | StatusData | nie | nazwa techniczna |
| `AT_QUICK_COST_1/2/4/8` | StatusData | tak (pasek statusów) | 4 × (nazwa, opis) |
| `AT_SHOW_ARMED` | StatusData | nie | nazwa techniczna |
| `AT_SHOW_1` … `AT_SHOW_4` | StatusData | tak | 4 × (nazwa, opis) |
| `AT_SHOW_FINALE`, `AT_SHOW_ALLY` | StatusData | tak | 2 × (nazwa, opis) |
| `AT_LADDER_EV_CRIT` | StatusData | nie | nazwa techniczna |
| `AT_LADDER_ACTION/BONUS/TRICK` | StatusData | tak (dziennik walki) | 3 × (nazwa, opis) |

  Ukryte: `DisableOverhead;DisableCombatlog;DisablePortraitIndicator;IgnoreResting` (zasada ze STAN). Statusy zwrotu bez `DisableCombatlog`, żeby było je widać w dzienniku.
- **uuid_registry.md:** statusy i pasywki UUID nie mają. Nowych list, LevelMap i progresji nie ma, więc **0 nowych UUID**. Jeśli przy budowie powstanie lista albo stała UUID w `Core/Constants.lua`, trafi do rejestru.
- **Ikony z vanilli:** Showman `Action_Perform_Lute` [V] GustavDev `Status_BOOST.txt:10304`; drabinka i statusy zwrotu `Skill_Fighter_ActionSurge` [V] Shared `Spell_Shout.txt:8`; progi Szybkich sztuczek `Skill_Sorcerer_Passive_Metamagic_QuickenedSpell` ([M], już w `AT_QuickTricks`). Własne ikony PNG później.

## 8. Komendy do testów (C3)
- `!at_show <0-4>`: ustawia Show (ciąg wypełniony grupami-atrapami, które nie kolidują z prawdziwymi skillami), uzbraja `AT_SHOW_ARMED` przy wartości ≥ 1 i ustawia wskaźnik. Wykonalne (sam stan Lua i statusy).
- `!at_quick <1|2|4|8>`: ustawia próg dopłaty; bez argumentu wypisuje próg i liczbę użyć w turze. Wykonalne.
- `!at_ladder <crit|kill|show4>`: symuluje **źródło** drabinki (logika szczebli, raz na turę, bramka poz. 5). Wykonalne.
- **Wymuszenie prawdziwego krytyka rzutu: nie wiem jak** (nie znam API SE ani funktora, który ustawia wynik rzutu na trafienie). Zastępstwo: `!at_ladder crit` testuje logikę, a wykrycie krytyka sprawdzamy w grze naturalnym krytykiem (ewentualnie Fabled Huntress / łuk DA dla progu 18–19) albo z `!at_watch on` przy dłuższej walce.
- `!at_turn`: stan licznika (klucz tury, ciąg, Show, próg, drabinka).

## 9. Decyzje autora
2026-11-29 (po wersji 1):
1. **Powtórka skilla:** Show = 0, powtórka się nie liczy, nowy ciąg zaczyna następny inny skill (on jest 1.).
2. **Premia z Cha:** każdy kolejny inny skill od 2. (także 5. i dalsze) ma +mod Cha do trafienia.
3. **Zabójstwo do drabinki:** każde zabójstwo przypisane AT w jego turze (skill, Moc, skok Splittinga, później Detonator).
4. **Szybkie sztuczki:** Lua wybiera próg dopłaty (znacznik), koszt i blokada w danych.

2026-11-29 wieczór:
- **A1.** „Inny skill” = inny niż skille bieżącego ciągu. Reset czyści listę grup ciągu. Stan trzyma „grupy w ciągu”, a nie „w turze”. Wariant tego samego skilla = powtórka = reset.
- **A2.** Drabinka: szczebel „akcja”, gdy akcja nie jest wydana, przepada (bez przeskoku).
- **A3.** Krytyk i zabójstwo powrotu Echa na starcie mojej tury liczą się do drabinki tej tury. Reset licznika przed powrotem Echa (pkt 3: leniwy reset + wczesny start przez `AT_ECHO_OWNER`). Uwaga: powrót Echa nie ma rzutu, więc krytyka nie da.
- **A4.** Kolejność: build 1 → build 2 → **krótki test w grze** → buildy 3–4 → test zbiorczy. Wyjątek od trybu pakietowego, zatwierdzony.

## 10. Kolejność buildów
1. **Licznik tury** (bez efektu w grze): `TurnCounter.lua`, `StatusRemoved` i `KilledBy` w `Events.lua`, flaga `neutralny_show`, `!at_turn`, `AT_TurnLog.json` z czasami zdarzeń. Testy `state` (czyste funkcje: `Ensure`, decyzja Show, progi, szczeble) i `static`.
2. **Szybkie sztuczki 1/2/4/8:** `AT_QUICK_ON`, `AT_QUICK_EV`, `AT_QUICK_COST_*`, przełącznik (`ToggleOn/OffFunctors`, `EnabledConditions`, opis), `!at_quick`, oczekiwany koszt w Watch wg progu.
3. → **Krótki test w grze** (`docs/TESTY_ZBIORCZE.md`, sekcja P1-A): T1.1 `IF(HasStatus)` + `UnlockSpellVariant`, T1.2 czasy zdarzeń, T1.3 koszt bieżącego rzutu.
4. **Showman:** `AT_Showman` w progresji, `AT_SHOW_ARMED`, `AT_SHOW_1..4`, aura, `!at_show`.
5. **Drabinka:** `AT_Ladder` w progresji, `AT_Ladder_Track`, `AT_LADDER_*`, `!at_ladder`.
6. → **Test zbiorczy** pakietu 1 + test liczb etapu 2 (sekcja P1-B).

Każdy build: `check_mod` PASS (nowe kontrole: lista `AT_SHOW_ARMED` = rejestr, lista `AT_QUICK_COST_*` = `kosztuje_akcje`, długość pól < 4000), `gen_registry --verify`, testy `state`/`static`, wpis w logu.

## 11. Ryzyka (VERIFY)
1. **T1.1:** `IF(HasStatus('AT_QUICK_ON',context.Source)):UnlockSpellVariant(...)` w `Boosts` statusu. Zapas: bramka w Lua (pkt 4.1).
2. **T1.2:** czy `UsingSpell` przychodzi przed rzutem także przy prawdziwych skillach i szybkim klikaniu (zmierzone tylko na spellu próbnym, 0,93 s). Jeśli nie: premia trafia do złego rzutu.
3. **T1.3:** czy `OnCast` (znacznik `AT_QUICK_EV`) przychodzi po pobraniu kosztu bieżącego rzutu.
4. **Kolejność startu tury (A3):** wygaśnięcie `AT_ECHO_OWNER` (`StartTurn`) względem Osiris `TurnStarted`: **nie wiem**. Projekt nie zależy od tej kolejności (leniwy reset), ale zależy od tego, że `StatusRemoved` przychodzi dla wygaśnięcia czasu. Przypadek testowy: state (zdarzenie przed `TurnStarted` → reset raz, zdarzenie policzone w nowej turze) + T2.7 w grze.
5. **Klucz rundy po wczytaniu save'a** jest nieznany (`?`) do najbliższego `CombatRoundStarted` (jak w Tempo). W tej jednej rundzie reset opiera się na zmianie klucza z rundy zapisanej przed wczytaniem.
6. **`KilledBy`** przy obrażeniach ze statusów nakładanych z Lua (skoki Splittinga) i przy Mocy: kto jest zabójcą (T2.6).
7. **`RollBonus(Attack, CharismaModifier)`** (Cha zamiast Str w znanym wzorcu) i **`RestoreResource(BonusActionPoint,1,0)`** (vanilla tylko 100%).
8. **`not Self()` w `AuraStatuses`**: nie wiem; zapas w pkt 5.
9. **Przerwany rzut** (`UsingSpell` bez `CastedSpell`): cofnięcie po 10 s. Ryzyko: długa animacja > 10 s (Splitting z 5 skokami) → fałszywe cofnięcie. Do ustawienia w teście (próg z `AT_TurnLog.json`).
10. **Atak okazyjny** (zwykły atak poza turą) nakłada `AT_TEMPO_ATTACKED`: Show i tak jest zerowany na końcu tury, więc bez skutku. Tempo działa jak dotąd.

## 12. Zmiany względem wersji 1
- B1: premia Showmana decydowana przy `UsingSpell` (zmierzone: przed rzutem), znacznik „uzbrojona” zamiast znaczników grup; `CastedSpell` tylko do zwrotu drabinki za 4. skill. Tabela kolejności zdarzeń z dowodami (pkt 2).
- B2: skoki Splittinga na liście premii; dziedziczą stan strzału startowego bez osobnego znacznika.
- B3: hak `OnCast` przełącznika zostaje jako znacznik `AT_QUICK_EV`; Lua liczy z niego.
- B4: `EnabledConditions` wg progu; `TooltipUseCosts` bez wzorca dynamicznego → usunięty, bieżąca dopłata na pasku statusów.
- B5: statusy progu jako wersja główna (ok. 575–660 znaków na pole), pomiar długości, powiązanie z przełącznikiem przez `AT_QUICK_ON` (wzorzec `TWINNED_ON`).
- B6: reset przez `AT_TEMPO_ATTACKED`, bez drugiego detektora.
- B7: `AT_Sleight` → `grupa_showmana: null`, `neutralny_show: true`.
- C1–C3: pasywki-znaczniki, progresja, loca, UUID, ikony, komendy testowe. C4: sekcje P1-A i P1-B w `docs/TESTY_ZBIORCZE.md`.
- A1–A4: pkt 9; leniwy reset i wczesny start tury przez Echo (pkt 3); drabinka za 4. skill po `CastedSpell`.

## 13. Wdrożenie buildów 1–2 (2026-11-29 23:43) i odstępstwa od projektu
- **Build 1:** `Mechanics/TurnCounter.lua` (`OWNS: TurnCounter`), `StatusRemoved` i `KilledBy` w `Core/Events.lua`, `neutralny_show` (`AT_Sleight`), `!at_turn [reset|log|abort <ms>]`, `AT_TurnLog.json` (200 zdarzeń, `dtUse` = ms od `UsingSpell`, `dtCast` = `UsingSpell` → `CastedSpell`, triki przy zdarzeniu). Bez efektu w grze. Zabójstwa tylko w dzienniku (drabinka w buildzie 4).
- **Build 2:** `Mechanics/QuickTricks.lua` (`OWNS: QuickTricks`), `AT_QUICK_ON`, `AT_QUICK_EV`, `AT_QUICK_COST_1/2/4/8` (pole `Boosts` 575 znaków), przełącznik (`ToggleOn/OffFunctors`, `EnabledConditions` 456 znaków, bez `TooltipUseCosts`, opis v2), `!at_quick`, Watch liczy koszt wg progu z chwili `UsingSpell`.
- **Odstępstwa (do oceny autora):**
  1. **Dwa tryby zapasowe w Lua, bez zmiany danych** (`!at_quick gate|swap`, do końca sesji Lua): `gate refresh` (domyślny) nakłada próg ponownie po włączeniu i wyłączeniu przełącznika, żeby `IF(HasStatus('AT_QUICK_ON'))` policzył się od nowa, gdyby gra liczyła go tylko przy nałożeniu statusu; `gate data` = wersja główna z projektu (test T1.1). `swap defer` (domyślny) zmienia próg dopiero po końcu rzutu (zdjęcie `AT_QUICK_ON` / `CastedSpell` / 4 s), więc bieżący rzut płaci stary próg niezależnie od T1.3; `swap now` = projekt pkt 4.2. Po P1-A zostawiam tylko tryby potrzebne.
  2. **Poza walką dopłata się nie zmienia** (zawsze 1): poza walką nie ma tur, więc licznik nie miałby kiedy wrócić do 1. Decyzja techniczna, do potwierdzenia.
  3. **Jeden wspólny opis** czterech statusów progu (4 nazwy + 1 opis zamiast 4 × 2 uchwytów). `AT_QUICK_ON` i `AT_QUICK_EV` mają nazwę przełącznika (bez nowych uchwytów).
  4. **Duplikat początku tury w nieznanej rundzie** (po wczytaniu save'a, do `CombatRoundStarted`): okno czasu `DUP_WINDOW_MS` 3 s zamiast porównania klucza rundy (`?` = `?`), żeby wczesny start przez Echo + `TurnStarted` liczyły się raz, a zgubiony `TurnEnded` nie blokował resetu.
  5. **Przerwany rzut cofa tylko pola Show** (ciąg, Show, premia, `pending4`) i tylko, gdy to wciąż ostatnie użycie w tej samej turze; Szybkie sztuczki liczą się z `AT_QUICK_EV` (OnCast), więc przerwany rzut ich nie nabija. Każde cofnięcie i każdy brak `CastedSpell` = WARN.
- **Kontrole nowe w `check_mod`:** wartość `data` ≥ 4000 znaków = FAIL (dotąd WARN dla linii); `OWNS QuickTricks` (FAIL, gdy w danych wróci blokada `AT_QUICK_USED`, warianty w przełączniku albo inny funktor OnCast); progi: `IF(HasStatus('AT_QUICK_ON'))`, `+N` w każdym, lista SpellId = `AT_QuickTricks.Conditions` = rejestr, `EnabledConditions` z każdym progiem, flagi widoczności, progi w Lua = `1,2,4,8`. `gen_registry --verify`: listy `QUICK_COST_1/2/4/8` + `QUICK_CONDITIONS`.
- **UUID:** 0 nowych (statusy nie mają UUID; nowe uchwyty loca: 5).

## 14. Buildy 3–4 (2026-11-30, zgoda autora po P1-A; odstępstwa z pkt 13 przyjęte)
- **Po P1-A:** `gate refresh` na stałe (T1.1: `IF(HasStatus)` przy `UnlockSpellVariant` liczy się tylko przy nałożeniu statusu), `swap defer` zostaje (T1.3: koszt pobrany przed `OnCast`, więc `now` też byłby bezpieczny). `ABORT_MS` 5000 (skille AT maks. 1568 ms).
- **Build 3, Showman:** `AT_Showman` (poz. 3, progresja), `Mechanics/Showman.lua` (`OWNS: Showman`): `AT_SHOW_ARMED` (536 znaków, lista = skille z rzutem + skoki, 17 SpellId), `AT_SHOW_1..4` (wspólny opis), `AT_SHOW_FINALE` (aura 6 m, `IF(Ally() and not Self())`: wzorzec GustavDev Status_BOOST.txt:3391, ryzyko 8 zamknięte w danych), `AT_SHOW_ALLY`, `!at_show`. Dlaczego premia z `IF` ma działać mimo T1.1: `RollBonus` to boost rzutu, a `IF(SpellId)` / `IF(IsWeaponAttack())` w statusie liczy się przy rzucie (wzorce: Blood Mage Status_BOOST.txt:206, Nightbringer :136, SharedDev :3247).
- **Build 4, drabinka:** `AT_Ladder`, `AT_Ladder_Track` (poz. 5), `Mechanics/Ladder.lua` (`OWNS: Ladder`): `AT_LADDER_EV_CRIT`, `AT_LADDER_ACTION/BONUS/TRICK` (6 s, napis i dziennik, bez ikony na portrecie), `TurnCounter.LadderUse`, `!at_ladder`. Zwrot za 4. skill przy `CastedSpell` w parze z `UsingSpell`.
- **Nazwy robocze (do decyzji):** „Show 1…4+”, „Finał Show”, „Show: brawa”, „Drabinka zwrotów” / „Refund Ladder”, „Zwrot: akcja / akcja dodatkowa / trik”. Premia z Cha przy ujemnym modyfikatorze byłaby karą (`CharismaModifier` bez `max(0, …)`; koncept: „+pełny mod Cha”).
- **Kontrole `check_mod`:** `OWNS Showman` / `OWNS Ladder` (logika w pasywkach-znacznikach = FAIL), lista premii = lista bazowa Ace, hak krytyka = lista bazowa bez skoków, aura, `TickType`, funktory zwrotów, flagi. `gen_registry --verify`: `SHOW_ARMED`, `LADDER`. UUID: 0 nowych; uchwyty loca: +17.

