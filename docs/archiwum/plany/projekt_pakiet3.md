# Pakiet 3: cień i obrona (projekt, wersja 2, 2026-11-30)

Status: **projekt wersja 3 (decyzje D1–D10, napisy Show, S3, S11 z 2026-11-30). Zgoda na kod 2026-11-30: buildy 0–5 zrobione (2026-11-30), teraz próba P3-A.** S3: fallback 18 m (brak warunku widoczności w statach gry).
Źródło: koncept v6 pkt 3, 5, 6, 8, 11, 12, 15 (decyzje z 2026-11-30 wpisane też do konceptu). Poprzedni pakiet: `docs/projekt_pakiet2.md` (zamknięty 2026-11-30).
Oznaczenia: **[V]** vanilla (`UnpackedData`, plik:linia), **[R]** BG3Reference, **[M]** nasz mod, **nie wiem** = VERIFY i test w grze.

## 1. Zakres
| Element | Poz. | Typ | Gdzie logika |
|---|---|---|---|
| Umbral Step I / II / III | 2 / 6 / 11 | skill, akcja bonusowa (II, III: kolejne użycia za Tricki), bez kosztu ruchu | dane (koszt, zasięg), Lua (licznik użyć w turze) |
| Umbral Sentinel I / II / III | 1 / 6 / **13** | skill-przełącznik postawy + przerwanie (tylko Tricki, bez reakcji, domyślnie pyta) | dane (postawa, przerwanie, koszt, strzał-oprawa), Lua (debuffy, Tempo, licznik) |
| Cienisty łucznik | 7 | pasywka | dane (widzenie), zniżka: próba w danych, zapas Lua |
| Evasion | 7 | pasywka | dane (1:1 z vanilli) |
| Znikający łucznik | 9 | pasywka + przerwanie (reakcja + 1 Trick) | dane (przerwanie, spell-oprawa, niewidzialność), Lua (teleport 3 m) |
| Teleporting Shot | 9 | skill, akcja + 2 Tricki, raz na turę, bez rang, tylko wróg/sojusznik | dane (1:1 z DA) |
| Napisy Show (propozycja) | 3 | oprawa Showmana | Lua (`Showman.lua`) + statusy-napisy |

Poza pakietem: Glyph (poz. 7), Piercing, Detonator, Fabled Huntress (pakiet 4). Sentinel III na 13 wchodzi (Karlach AT 13), reszta poz. 13–20 nie.

## 2. Umbral Step (koncept pkt 5)
Wzorzec [R] DA `Spell_Target.txt:57` `Target_DRC_ShadowStep`: `GROUND:TeleportSource()`, `TargetConditions CanStand('')`, flagi `HasHighGroundRangeExtension;RangeIgnoreVerticalThreshold;Invisible;IgnoreVisionBlock;Stealth`, `LineOfSightFlags AddSourceHeight`.
- **Koszt:** `BonusActionPoint:1`, **bez** `Movement:Distance*0.2` z DA (D3).
- **Ruch i efekty:** `SpellAnimation`, `PrepareEffect`, `CastEffect`, `PositionEffect`, dźwięki 1:1 z DA `:66–79`. (Animacja DA jest identyczna z vanillowym Misty Step: [V] Shared `Spell_Target.txt:5643`, ten sam zestaw `dd86aa43…`.)
- **Spelle rang (mechanizm z P2):** `AT_UmbralStep` (I, 18 m, `UnlockSpell` w `AT_UmbralStep_I`, zdejmowana na 6), `AT_UmbralStep_II` (21 m, `AT_Ranks_II`), `AT_UmbralStep_III` (24 m, `AT_Ranks_III`), `using` niższej rangi, nazwy „… II/III”.
- **Licznik użyć w turze (Lua, `TurnCounter`):** po 1. użyciu status `AT_STEP_USED_1` (do końca tury), po 2. `AT_STEP_USED_2`, po 3. `AT_STEP_USED_3`.
  - Ranga I: `RequirementConditions not HasStatus('AT_STEP_USED_1')` (drugiego użycia nie ma, nawet gdy drabinka odda akcję bonusową).
  - Ranga II: `AT_STEP_USED_1` daje `UnlockSpellVariant(SpellId('AT_UmbralStep_II'), ModifyUseCosts(Replace,BonusActionPoint,0,0,BonusActionPoint), ModifyUseCosts(Add,AT_Tricks,2,0))` (wzorzec [M] statusy progu Szybkich sztuczek, działa od P1-A). 3. użycie blokuje `AT_STEP_USED_2`.
  - Ranga III: `AT_STEP_USED_2` daje wariant z dopłatą 3; 4. użycie blokuje `AT_STEP_USED_3`.
- **Blokada Aimeda I/II:** `not HasStatus('AT_AIMED_ROOTED')` ([M] `Status_BOOST.txt:192`). Aimed III nie blokuje.
- **Showman:** neutralny (`neutralny_show`). Drabinka, Szybkie sztuczki, Ace: nie dotyczy. Tarcza: Tricki z II/III się liczą.
- Ikona: vanilla `Spell_Conjuration_MistyStep` (D7; nazwa ikony sprawdzana w danych przy buildzie).

## 3. Umbral Sentinel (koncept pkt 5, hak `Tempo.CancelNext`)
Wzorzec [R] DA: `Shout_DRC_Overwatch` (`Spell_Shout.txt:62`) → `DRC_OVERWATCHING` z `UnlockInterrupt` (`Status_BOOST.txt:278`) → `Interrupt_DRC_Overwatch` (`Interrupt.txt:10`: `OnPostRoll`, `Nearby;Far`, `IsAttack()`, `Counterspell();UseSpell(OBSERVER_SOURCE,…)`).
- **Postawa (D2): skill-przełącznik do końca walki.** `AT_Sentinel` (Shout, bez kosztu, `Requirements Combat`, bez `IsConcentration`) nakłada `AT_SENTINEL_STANCE` (`UnlockInterrupt`, `RemoveEvents OnCombatEnded`). Drugi rzut w tej samej walce zdejmuje postawę (`IF(HasStatus('AT_SENTINEL_STANCE')):RemoveStatus(…)` albo Lua; wybór przy buildzie, wzorzec do znalezienia).
- **Okienko albo automat (D2, sprawdzone):** gra daje ten wybór także dla przerwania **bez reakcji i z kosztem w zasobie klasy**: wzorzec [V] GustavDev `Interrupt.txt:171` `Interrupt_MAG_ParalyzingCritical` (`Cost "Interrupt_MAG_ParalyzingCritical:1"`, bez `ReactionActionPoint`, `InterruptDefaultValue "Ask;Enabled"`). U nas `InterruptDefaultValue "Ask;Enabled"` = domyślnie pyta, gracz przestawia w panelu reakcji. Koszt w zasobie klasy w przerwaniu: też [R] MindWeaver `Interrupt.txt:94`. **Uwaga:** ustawienie pytaj/automat gra trzyma **na identyfikator przerwania** (nie wiem na pewno, VERIFY S8) → patrz D8.
- **Przerwanie `AT_Interrupt_Sentinel`:** warunki DA (wróg atakuje sojusznika, ta sama walka, bez przedmiotów), **bez `IsAbleToReact`** (koncept: bez reakcji; ParalyzingCritical go ma mimo braku kosztu reakcji, więc S2), `Cost "AT_Tricks:2"`. `Properties`: `Counterspell();UseSpell(OBSERVER_SOURCE,AT_Sentinel_Shot,true,true,true);ApplyStatus(OBSERVER_OBSERVER,AT_SENTINEL_FIRED,100,0)` (składnia `OBSERVER_OBSERVER` w vanilli: 21 użyć).
- **Oprawa: strzał bez obrażeń.** `AT_Sentinel_Shot` (Target, zasięg 30 jak DA `Target_DRC_Overwatch_Atk` `Spell_Target.txt:275`, **bez `SpellProperties` z obrażeniami**, `SpellAnimation` i `Sheathing Ranged` 1:1 z [V] Shared `Projectile_MainHandAttack`; `HitAnimationType` puste, żeby cel nie odgrywał trafienia). Strzała w locie nie będzie widoczna (to Target, nie Projectile); jeśli to przeszkadza, Projectile bez obrażeń = osobny krok.
- **Strzał-oprawa nie jest zwykłym atakiem (sprawdzone w kodzie):** zwykły atak wykrywa lista `SpellId` z rejestru `zwykle_ataki` (`Projectile_/Target_MainHandAttack`, `…OffhandAttack`): [M] `Passive.txt:15` `AT_Tempo_Track` (dane, Tempo i reset Show przez `AT_TEMPO_ATTACKED`) i `Tempo.lua` `onSpell` (`R.lists.TEMPO`). `AT_Sentinel_Shot` w rejestrze z flagą `wewnetrzny` → `TurnCounter.Classify` = `internal` (nie buduje i nie zeruje Show). **Testy (nowe):** `S.SENTINEL.NOT_BASIC` (static: spell nie ma go w `R.basicAttacks` ani `R.lists.TEMPO`, `Classify(...).kind == "internal"`), `ST.SENTINEL.SHOT_NO_RESET` (state: `TurnCounter.OnUse` z `AT_Sentinel_Shot` w trakcie ciągu Show 2 → Show bez zmian; `Tempo` `onSpell` nie ustawia `atkOsi`), `check_mod`: `AT_Sentinel_Shot` nie występuje w `AT_Tempo_Track.Conditions`.
- **Lua (`Mechanics/Sentinel.lua`, `OWNS: Sentinel`):** na `AT_SENTINEL_FIRED`: zdjęcie moich debuffów z atakującego (rejestr `moje_debuffy`), `Tempo.CancelNext` (I/II), licznik użyć (walka / runda), log `[AT] sentinel`.
- **Rangi:**
  - I: raz na walkę, koszt 2; po użyciu `AT_SENTINEL_USED_1` (do końca walki) wyłącza przerwanie (`EnableCondition`).
  - II (poz. 6): drugie użycie w walce za 4; po nim `AT_SENTINEL_USED_2` wyłącza całkiem.
  - III (poz. 13, D1): bez limitu, nie kasuje Tempa, koszt kolejnego przechwycenia w tej samej rundzie 2 → 3 → 6 → 10 → 15, nowa runda od 2 (definicja rundy: D10, dalsze użycia: D9).
  - Koszt rosnący a jeden identyfikator przerwania: D8.
- **Łańcuch rang (III na 13, a `AT_Ranks_III` na 11):** spell `AT_Sentinel` przez `UnlockSpell` w `AT_Sentinel_I` (poz. 1, zdejmowana na 6); `AT_Sentinel_II` przez pasywkę `AT_SentinelRank_II` (poz. 6, zdejmowana na 13); `AT_Sentinel_III` przez `AT_SentinelRank_III` (poz. 13). Nazwy pasywek bez kolizji ze spellami (lekcja z P2).
- Ikona: vanilla (np. `PassiveFeature_Sentinel`; sprawdzana w danych przy buildzie).

## 4. Cienisty łucznik (koncept pkt 6)
- **Widzenie:** `AT_ShadowArcher`, `Boosts` z [R] Duskblade `Passive.txt:600`: `DarkvisionRangeMin(18);StatusImmunity(BLINDED_DARKNESS);IgnoreSurfaceCover(SurfaceDarknessCloud)`, bez `ActiveCharacterLight`.
- **Wykrycie zasłonięcia:** [V] SharedDev `Passive.txt:2244` / `:2320`: `StatsFunctorContext OnMovedDistance;OnObscurityChanged`, `HasObscuredState(ObscuredState.LightlyObscured)` / `HeavilyObscured` → status `AT_IN_SHADOW` (bez napisu i dziennika), zdejmowany przy wyjściu z cienia.
- **Zniżka (D4): jedna próba w danych na samym Aimedzie.** `AT_IN_SHADOW`: `UnlockSpellVariant(SpellId('AT_Aimed')…, ModifyUseCosts(Add,AT_Tricks,-1,0))` (dla rang II/III osobne `SpellId`). Sprawdzam tooltip (2 → 1) i faktyczne pobranie. Brak wzorca ujemnej dopłaty (S5).
  - **Działa:** rozszerzenie na pozostałe skille o koszcie ≥2 i na progi Szybkich sztuczek (koszt końcowy ≥2 → −1, min. 1, bez kosztu 0, bez skoków Splittinga) w osobnym buildzie.
  - **Nie działa: od razu zwrot z Lua** (`OWNS: ShadowDiscount`): po rzucie, gdy koszt końcowy ≥2 i strzelec miał `AT_IN_SHADOW`, `RestoreResource` 1 Tricka. **Ograniczenie (zapisane w koncepcie):** tooltip pokazuje pełny koszt, a gra blokuje rzut przy pełnym koszcie (np. 1 Trick w ciemności nie wystarczy na Aimeda za 2).

## 5. Evasion
`AT_Evasion`: `Boosts AreaDamageEvade()`, ikona `PassiveFeature_Evasion`, wzorzec [V] SharedDev `Passive.txt:568`. Własne uchwyty z oficjalnym brzmieniem EN/PL. Z vanillowym Evasion (multiclass) się nie sumuje, bez szkody.

## 6. Znikający łucznik (koncept pkt 6, D5)
Kolejność: **najpierw niewidzialność, potem teleport 3 m od atakującego** (wróg nie widzi miejsca lądowania).
- **Przerwanie `AT_Interrupt_Vanish`:** wzorzec [V] Shared `Interrupt.txt:260` Hellish Rebuke (`OnCastHit`, `Self`, `IsHit()`, `HasFunctor(StatsFunctorType.DealDamage)`, `Enemy(context.Source,context.Observer)`); `Cost ReactionActionPoint:1;AT_Tricks:1` ([R] MindWeaver `SpectralVanish`). `InterruptDefaultValue "Ask;Enabled"`. Gra nie ma kontekstu przerwania po obrażeniach ([V] `ValueLists.txt:1730`: najpóźniej `OnCastHit`/`OnPreDamage`), więc reakcja odpala przy trafieniu, a obrażenia wchodzą chwilę później.
  - `Properties`: `ApplyStatus(OBSERVER_SOURCE,AT_VANISH_FROM,100,0)` (znacznik atakującego dla Lua) i `UseSpell(OBSERVER_OBSERVER,AT_Vanish_Step,true,true,true)`.
- **Ruch (sprawdzone, bez zgadywania API):** BG3SE nie ma u nas sprawdzonego sposobu na odegranie animacji spella z Lua. Osiris ma `PlayAnimation(postać, zasób_animacji, zdarzenie)` ([V] Gustav `Act1b_CRE_ChainOfCommand.txt:1321`), ale bierze **zasób animacji**, a nie zestaw `SpellAnimation` ze spella; UUID zasobu ruchu Misty Step nie znam → **tej drogi nie używam**. Zamiast tego ruch daje sam spell: `AT_Vanish_Step` (Shout na siebie, `SpellAnimation`/efekty/dźwięki 1:1 z [V] `Target_MistyStep`, flaga `Invisible`), rzucany przez przerwanie (`UseSpell`, jak DA rzuca swój strzał). Jego `SpellProperties`: `ApplyStatus(SELF,AT_VANISHED,100,-1)` = niewidzialność w chwili rzutu.
- **Teleport (Lua, `Mechanics/Vanish.lua`, `OWNS: Vanish`):** na nałożenie `AT_VANISHED` (po niewidzialności, czyli w zadanej kolejności): punkt 3 m od atakującego (`AT_VANISH_FROM`) na linii atakujący → postać, `Osi.TeleportToPosition` (VERIFY S6: miejsce, na którym da się stanąć; przy porażce próba w bok, potem bez teleportu z logiem).
- **Niewidzialność `AT_VANISHED`:** kopia [V] Shared `Status_INVISIBLE.txt:29` `INVISIBILITY` (`StatusType INVISIBLE`, te same `Boosts`), **bez zdejmowania od obrażeń** (inaczej zdejmą ją obrażenia tego samego trafienia, które wywołało reakcję; zgodne z D5: kończy się przy następnym strzale lub skillu): `RemoveEvents OnSpellCast` + warunek `not HasSpellFlag(SpellFlags.Invisible)` (Umbral Step i sam `AT_Vanish_Step` jej nie zdejmą). Detonator (pakiet 4): wyjątek dopisany wtedy.
- Showman: nie buduje (poza turą; `AT_Vanish_Step` jako `wewnetrzny`). Tarcza: wydany Trick się liczy. Ikona: vanilla Invisibility.

## 7. Teleporting Shot (koncept pkt 5, D6)
[R] DA `Spell_Teleportation.txt:1` `Teleportation_DRC_Door`: przenosi **wskazaną postać** (`TeleportSelf No`, `OriginTargetConditions not Self() and Character() and not Grounded()`) w punkt do 15 m od niej.
- `AT_Teleporting`: `UseCosts ActionPoint:1;AT_Tricks:2`, `Cooldown OncePerTurn` (DA: raz na walkę), `OriginTargetConditions` z DA (`not Self()` zostaje: **tylko wróg albo sojusznik**, D6), bez obrażeń. Ruch, efekty, dźwięki 1:1 z DA `:16–31`.
- Rejestr: skill AT (Showman buduje, Szybkie sztuczki tak, Ace nie: brak rzutu ataku). Wróg bez rzutu obronnego (jak DA). Ikona: vanilla (np. Dimension Door).

## 8. Napisy Show nad głową (propozycja, Showman działa od P1/3)
Dziś `AT_SHOW_1..4` (wskaźnik na portrecie) mają `DisableOverhead` ([M] `Status_BOOST.txt:777–797`), więc nad głową nic nie widać.
- **Wzorzec:** napis rzutu z `DebuffRoll` ([M] `DebuffRoll.lua:260–279`): osobny status z nazwą (`AT_DROLL_OK_nn`), `Osi.ApplyStatus(…, SHOW_SEC = 6 s)`, kolejne napisy co `STAGGER_MS = 350` ms przez `Ext.Timer.WaitFor` (gra łączy statusy z tej samej klatki).
- **Propozycja:** statusy-napisy `AT_SHOW_TXT_2/3/4` („Show II”, „Show III”, „Show IV!”, EN = PL), z napisem nad głową, bez portretu i dziennika (`DisablePortraitIndicator;DisableCombatlog;IgnoreResting`), 6 s. Nakłada `Showman.lua` przy wzroście Show do 2/3/4 na strzelcu, z opóźnieniem `STAGGER_MS` (Show rośnie przy `UsingSpell`, a napisy rzutu przychodzą przy trafieniu, więc nie zleją się w jedną klatkę). Bez napisu przy Show 1, przy powtórce, resecie i przy 5.+ skillu (D9 dotyczy też tego).
- Koszt: 3 statusy + 3 uchwyty loca, ok. 15 linii Lua, test `ST.SHOW.OVERHEAD` (kolejność i opóźnienie). Wejdzie jako build 0 pakietu 3 (mały, niezależny), jeśli zatwierdzisz.

## 9. Decyzje autora
**Podjęte 2026-11-30:**
- **D1.** Sentinel III: każde kolejne przechwycenie w tej samej rundzie droższe: 2, 3, 6, 10, 15; nowa runda od 2.
- **D2.** Postawa = skill-przełącznik do końca walki; przechwycenie domyślnie pyta, gracz może ustawić automat. **Sprawdzone: możliwe** (`InterruptDefaultValue "Ask;Enabled"`, wzorzec ParalyzingCritical bez reakcji, z kosztem w zasobie).
- **D3.** Umbral Step bez kosztu ruchu.
- **D4.** Zniżka w ciemności: jedna próba w danych na Aimedzie; przy porażce od razu zwrot z Lua (ograniczenie zapisane).
- **D5.** Znikający łucznik: najpierw niewidzialność, potem automatyczny teleport 3 m od atakującego; niewidzialność jak kopia vanilli, kończy się przy następnym strzale lub skillu.
- **D6.** Teleporting: tylko wróg albo sojusznik.
- **D7.** Ikony z vanilli do czasu własnych PNG. Oprawa: ruchy postaci → ikony → efekty i kolory.
- Ruchy postaci: Umbral Step = DA ShadowStep; Teleporting = DA Door; Sentinel = ruch zwykłego strzału z łuku bez obrażeń, niebędący zwykłym atakiem (test); Znikający łucznik = ruch Misty Step (przez spell-oprawę, pkt 6).

**Podjęte 2026-11-30 (druga tura):**
- **D8.** Jedno przechwycenie z kosztem 2 w danych; blokada wyższego progu w danych (`EnableCondition` + `HasActionResource`), nadwyżkę pobiera Lua zaraz po przechwyceniu. Po każdym przechwyceniu (także Sentinel II: koszt drugiego użycia 4) napis nad głową z kosztem następnego, wzorzec napisów Show (status-napis, `STAGGER_MS`). Brzmienie: EN „Sentinel: next 6”, PL „Strażnik: następne 6”; po ostatnim użyciu I/II: EN „Sentinel: spent”, PL „Strażnik: wyczerpany”.
- **D9.** 6. i dalsze przechwycenie w rundzie = 15.
- **D10.** Runda Sentinela III = od początku tury postaci do początku jej następnej tury.
- **Napisy Show II/III/IV!:** tak, build 0.
- **S3:** jedna próba znalezienia warunku widoczności w danych gry; bez wzorca fallback: zasięg 18 m bez sprawdzania wzroku. Wariant zgłaszany w `decyzje_i_zmiany.md`.
- **S11:** tylko wpis w koncepcie (pkt 13, balans), bez zmian w projekcie.

## 10. Kolejność buildów (tryb pakietowy)
0. **Napisy Show** (pkt 8), jeśli zatwierdzone.
1. **Evasion + Cienisty łucznik (widzenie, `AT_IN_SHADOW`)**: progresja poz. 7, sync.
2. **Próba zniżki na Aimedzie (D4a)**: tooltip i pobranie sprawdzam od razu przez most (`at_test static` + screen tooltipu od Ciebie). Wynik decyduje o buildzie 8.
3. **Umbral Step I/II/III** (dane, licznik w `TurnCounter`, blokada Aimeda).
4. **Teleporting Shot.**
5. **Umbral Sentinel I/II** (postawa, przerwanie, `AT_Sentinel_Shot`, `Sentinel.lua`, `Tempo.CancelNext`, testy „nie zwykły atak”).
6. **Krótka próba P3-A** (jak P1-A): S1, S2, S8, wygląd strzału-oprawy, okienko i automat.
7. **Sentinel III** (poz. 13, koszt wg D1/D8–D10).
8. **Znikający łucznik** (przerwanie, `AT_Vanish_Step`, `AT_VANISHED`, `Vanish.lua`).
9. **Zniżka Cienistego łucznika na pozostałe skille** (dane albo zwrot z Lua, wg buildu 2).
10. Test zbiorczy P3 (`docs/TESTY_ZBIORCZE.md`, sekcja P3).

Zmiana względem wersji 1: build 0 (napisy Show), próba zniżki przeniesiona na początek (build 2, rozstrzyga wariant przed resztą), P3-A po Sentinelu I/II, Znikający łucznik po Sentinelu (ten sam typ ryzyka: przerwanie + `UseSpell`).

## 11. Ryzyka (VERIFY)
| # | Ryzyko | Sprawdzenie |
|---|---|---|
| S1 | `Counterspell()` anuluje atak bronią wroga | P3-A, dziennik walki |
| S2 | przerwanie bez `ReactionActionPoint` i bez `IsAbleToReact` z kosztem `AT_Tricks` pokazuje okienko, pobiera koszt i nie zużywa reakcji | P3-A |
| S3 | „w zasięgu wzroku” dla Sentinela: DA tego nie sprawdza; szukam warunku widoczności przy buildzie 5, inaczej zasięg `Nearby;Far` jak DA | build 5 |
| S4 | `UnlockSpellVariant` z zamianą `BonusActionPoint` (Umbral Step II/III) | test statyczny + tooltip |
| S5 | ujemna dopłata `ModifyUseCosts(Add,AT_Tricks,-1,0)` (brak wzorca) | build 2 |
| S6 | `Osi.TeleportToPosition` 3 m na nierównym terenie, ściany, krawędzie | test w walce |
| S7 | `OnObscurityChanged` odpala w cieniu czaru Darkness i przy wyjściu z cienia | test w walce |
| S8 | ustawienie pytaj/automat jest na identyfikator przerwania; przerwanie odblokowane statusem widać w panelu reakcji | P3-A |
| S9 | `UseSpell(OBSERVER_…)` z przerwania odgrywa animację (strzał Sentinela, `AT_Vanish_Step`); DA robi tak samo, ale u nas niezmierzone | P3-A, build 8 |
| S10 | `AT_Sentinel_Shot` bez obrażeń: czy gra nie traktuje go jako ataku (np. wywołuje `OnAttack` u celu, przerywa niewidzialność wroga) | P3-A |
| S11 | niewidzialność ze Znikającego łucznika bez zdejmowania od obrażeń: trwa, dopóki nie strzelisz (świadomie mocniejsza od vanilli) | test zbiorczy, balans później |
