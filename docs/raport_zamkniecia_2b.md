# Raport zamknięcia 2b i przerwania L3 w danych (2026-11-26)

Raport sporządzony przed wprowadzeniem jakichkolwiek zmian w plikach (krok 1). Ścieżki statów skrócone: `Data/` = `Public/ArrowTrickster_7c8468dd-1fea-41f0-8d89-8ddc34c5a2bd/Stats/Generated/Data/`.

**Stan przed zamknięciem:** zainstalowany build 15:25 (1 866 556 B). Ostatni build potwierdzony w grze (wczytuje się, część mechanik sprawdzona) to wersja z testu 2b na poz. 8. Według kolejności wpisów w logu był to build 13:24 albo C. Buildy 14:11, 14:20 i 15:25 nie mają wyniku testu.

## 0. Zadania w tle
- Zadań cron: brak. Działających agentów: brak.
- Agenci I1–I4 (L3) zatrzymali się na limicie API o ok. 16:00 i nie piszą już do `_staging`.
- `.claude/scheduled_tasks.lock` to blokada sesji Claude Code (pid sesji), nie zaplanowane zadanie. Nic nie było do zatrzymania.

## 1a. Stan mechanik 2a/2b

Legenda: **P** = potwierdzone w grze, **N** = niepotwierdzone, **B** = zgłoszony błąd (otwarty albo po poprawce bez testu).

| Mechanika | Zbudowana (build) | Stan | Uwagi |
|---|---|---|---|
| Szkielet: klasa, zasób Tricks, pula (poziom + mody), krótki 50% / długi 100% | warstwa 1, 2026-11-25 | P | `raport_warstwa1_playtest.md` |
| Tempo (+1 po turze bez zwykłego ataku) | warstwa 1 | P | test 2b: „Tempo +1” |
| Tempo +2 (pokrętło) | 13:24 | N | |
| Lacerating (kontener, 6 wariantów, I→II, zwrot) | 2a, 2026-11-25 | P | |
| Moc (`AT_Moc`) | 2a | P | |
| Trick Shot (interrupt, 1k6) | 2a | P | |
| Trick Shot bez Salwy (18 → 11 SpellId) | 13:24 / 14:20 | N | |
| Ikony skilli, kontener Laceratinga, ikona Tricks i Tempo | 23:48 / 00:16 / 00:39 | P / N | weryfikacja A1–F2 zrobiona; Tricks i Tempo bez wpisu testu |
| Salwa sztuczek (Krwawa mgła, Zgnilizna) | 09:21 | P (kość, Moc połowiczna, I→II) / B | Zgnilizna: zgłoszone 0 kłutych i 0 Mocy, prawdopodobnie pudło |
| Tarcza ze sztuczek | 09:21, `DisableCombatlog` 13:24 | P (widoczna) / N | sumowanie i napis nad głową niesprawdzone |
| Szybka ręka (Sleight) | 09:21 | P | zwrot, blokada w walce, akcja dodatkowa |
| Strzała echa: odświeżanie debuffów | 09:21 | P | |
| Strzała echa: obrażenia powrotu | poprawka 13:24 | B | zgłoszone 0 obrażeń; `MainRangedWeaponDamageType` bez testu |
| As w rękawie (Ace) | 09:21 | P (znika po trafieniu, nie nakłada się zwykłym atakiem) / N | zwrot +1 niesprawdzony |
| Wymierzony strzał (Aimed) | 09:21, kara −1 13:24 | B | „nie da się użyć”, diagnoza w logu (ruch 3 m / obciążenie) |
| Rozszczepiony strzał (Splitting) | 09:21 → C → 14:11 → 14:20 → 15:25 | B | skok nie przechodzi; przebudowa wg DA bez testu; **błąd `Passive.txt:236`** (pkt 1d) |
| Szybkie sztuczki I (koszt akcji 0, +1 Trick, raz na turę, bez MetaMagic) | 13:24 | N | |
| Skille 2b przez `AddSpells` (ekran awansu) | 13:24 | N | wymaga respecu |
| `Highlighted` pasywek w karcie postaci | 13:24 | N | |
| `[DEBUG] Restore Tricks` | 13:24 | N | |
| Hipoteza „wartość > 4000 znaków zawiesza wczytywanie” | C (11:41+) | P pośrednio | zgłoszenia z gry pochodzą z buildu z C, więc gra się wczytywała; formalnego wpisu brak |

## 1b. Inwentarz `_staging/L3`
| Plik | Stan | Czego dotyczy |
|---|---|---|
| `BRIEF_L3.md` | gotowe | zasady, kontrakt interfejsów (nazwy `AT_Show_`, `AT_Ladder_`, `AT_RankA_`, `AT_RankB_`), checklista |
| `ROZSTRZYGNIECIA_F1.md` | gotowe | 13 rozstrzygnięć technicznych po researchu |
| `research_R1.md` | gotowe | Showman: flagi grup, poziomy `AT_SHOW_1..4`, premia z Cha, aura |
| `research_R2.md` | gotowe | drabinka: krytyk/zabójstwo, szczeble jako statusy, flaga „moja tura” |
| `research_R3.md` | gotowe | rangi: `IF(HasPassive)`, LevelMap Trick Shota, `ModifyAreaRadius`, Echo III bez wzorca |
| `research_R4.md` | gotowe | ekonomia: FastHands, UnnaturalGrowth, Szybkie sztuczki II/III, Aimed/Sleight II–III |
| `I2/stats.txt`, `loca.tsv`, `loca_en.xml`, `loca_pl.xml` | częściowe | drabinka: 12 wpisów (`AT_Ladder`, `_Turn`, `_SrcAimed/Volley/Kill`, `AT_LADDER_MYTURN`, `SRC_*`, `STEP_1..3`); brak `integration.md`, `risks.md`, `test.md`; bez przeglądu |
| `I1/` | pusty folder | Showman |
| `I3/`, `I4/` | brak (foldery nie powstały) | rangi A, rangi B |
| `review_P1.md`, `review_P2.md` | brak | Faza 3 nie wystartowała |

## 1c. Klasyfikacja elementów L3 (architektura hybrydowa)
| Element | DANE / LOGIKA | Rekomendacja |
|---|---|---|
| Showman: liczniki `AT_SHOW_1..4`, flagi `AT_SHOW_USED_<G>`, zerowanie | LOGIKA | Lua: licznik grup w tabeli per postać, zdarzenia CastSpell / koniec tury; żadnych łańcuchów statusów. |
| Showman: premia do trafienia z Cha | DANE + LOGIKA | Statusy-poziomy z `RollBonus` (wzorzec Duskblade ArcaneAccuracy) zostają w danych, Lua tylko nakłada właściwy poziom. |
| Showman: aura +1 po 4. skillu | DANE + LOGIKA | Status `AT_SHOW_AURA` w danych (koszt widoczny w tooltipie), nakładanie i zdejmowanie w Lua. |
| `AT_SHOW_NOREPEAT` (Szybka ręka III) | LOGIKA | Flaga w stanie Lua, bez statusu. |
| Drabinka: źródła (krytyk Aimed/Salwa, zabójstwo), raz na turę, szczeble, „moja tura” | LOGIKA | Lua; R2 pokazał brak OnKill/OnCriticalHit i niepewny OnTurn, a Lua ma pewne zdarzenia. Szczegóły z `I2/stats.txt` tylko jako referencja. |
| Drabinka: nagroda (akcja / akcja dodatkowa / Trick) | LOGIKA | Lua przywraca zasób po fakcie (decyzja 1), statusy STEP niepotrzebne. |
| Lacerating II: kontener `AT_LaceratingPair` + 4 warianty + SpellList | DANE | Spelle i lista w danych. Zwrot i Moc docelowo w Lua (wspólna funkcja zamiast 4 kopii). |
| Trick Shot k6/k8/k10 (LevelMap `AT_TrickShotDie`) | DANE | Zostaje w danych: jedno pole, pewny wzorzec (Sneak Attack). |
| Salwa II: promień 6 m (`ModifyAreaRadius` przez `UnlockSpellVariant`) | DANE | W danych; jeśli koliduje z wariantem Szybkich sztuczek, to osobny spell, a wybór robi Lua. |
| Echo II: 100% obrażeń | DANE | Para `IF(HasPassive('AT_Echo_II'))` w `AT_Echo_Return`. |
| Echo III: przeskok na najbliższego wroga | LOGIKA | Lua (wybór najbliższego wroga). W danych brak wzorca. |
| Aimed II/III: kara 0 | DANE | `and not HasPassive('AT_Aimed_II')` w `AT_Aimed_I`. |
| Szybka ręka II: +1k4 w 6 m | DANE | Status (wzorzec Bless) + osobny Shout w danych. |
| Szybkie sztuczki II/III (2. i 3. użycie w turze) | DANE + LOGIKA | Koszt i wariant (`ModifyUseCosts`) w danych (decyzja 1), licznik użyć w turze w Lua. |
| +1 akcja dodatkowa poz. 3 (FastHands), +1 akcja poz. 10 (UnnaturalGrowth) | DANE | Kopie vanilli z prefiksem, w `PassivesAdded`. |
| Pasywki-znaczniki rang `AT_<Skill>_II/_III` | DANE | Zostają (Lua i warunki danych pytają `HasPassive`). |
| Listy SpellId (Trick Shot, Ace, Szybkie, Showman) | LOGIKA (źródło) + DANE (wynik) | Jedna tabela w Lua/configu. Pola w danych, które muszą zostać (warunek interruptu, `UnlockSpellVariant`), generować narzędziem z tej tabeli. |

## 1d. Znane błędy i otwarte ryzyka w modzie
| # | Plik:linia | Opis | Stan |
|---|---|---|---|
| E1 | `Data/Passive.txt:236` | `AT_Split_Track` Conditions `"SpellId('AT_Split')\"`: backslash przed cudzysłowem. Może połknąć następne wpisy (`AT_Split_Carry1/2`, `AT_Split_I`) | **naprawiane w kroku 2** |
| E2 | `Data/Spell_Projectile.txt:147` | Aimed „nie da się użyć”; podejrzany `Movement:3` przy obciążeniu | **zamknięte** (test 17:58: Aimed rzucalny, wchodzi As) |
| E3 | `Data/Spell_Projectile.txt:225-236` | Splitting: rozszczepienie bez testu po przebudowie wg DA; `IgnorePreviouslyPickedEntities` (:236) niepotwierdzone; Ace i Trick Shot na `AT_Split_Hop` niepewne | N |
| E4 | `Data/Spell_Shout.txt:68,74` | Echo: `MainRangedWeapon/2,MainRangedWeaponDamageType` w Shoucie z `UseSpell` (`Status_BOOST.txt:261`); plan B `1d6` Piercing | B |
| E5 | `Data/Passive.txt:247,257` | nośniki Splittinga w OnAttack: jeśli 1. cel zginie, debuffy mogą nie przejść | N |
| E6 | `Data/Passive.txt:209-228` | Szybkie sztuczki: świecenie ikon i gaśnięcie przełącznika bez MetaMagic; zwykły atak przy włączonym przełączniku | N |
| E7 | `Data/Status_BOOST.txt:216-226` | Tarcza: czy Overwrite przywraca pełne temp HP; dwa źródła temp HP | N |
| E8 | `Data/Spell_Target.txt:15-60`, `Passive.txt:137` | Salwa bez `IsAttack`: Ace i krytyk 19 (`ReduceCriticalAttackThreshold`) niepotwierdzone | N |
| E9 | `Data/Passive.txt:164,177-178` | Ace: debuff wymagany już przy pudle (F-02); zwrot za każdy cel AoE (P2-02) | decyzja autora |
| E10 | `Data/Spell_Shout.txt:20` | Szybka ręka: `max(1,CharismaModifier)` w RestoreResource; plan B :40-45 | N |
| E11 | `Data/Passive.txt:9` | Tempo w `OnTurn`: R2 podejrzewa, że OnTurn odpala też na końcu tury (niewyjaśnione obserwacje) | N |
| E12 | `Progressions/Progressions.lsx:13,24` | `AT_Debug_Unlock` w progresji poz. 1 (do usunięcia przed wydaniem) | znane |
| E13 | `Data/Status_BOOST.txt:1-7` | `AT_TEMPO_ATTACKED` bez `SG_RemoveOnRespec` | znane (warstwa 1) |
| E14 | zasób `Tricks` (ActionResourceDefinitions) | nazwa bez prefiksu `AT_`; zmiana = ryzyko dla save'a | **zrobione 17:49:** `AT_Tricks`, UUID bez zmian; ryzyko save'a do testu (log) |
| E15 | `Data/Spell_Projectile.txt` (SpellRoll `RangedWeaponAttack`) | Extra Attack z multiclassu: następny skill AT za akcję może być darmowy (R4) | N, multiclass na drugim planie |
| E16 | save / progresja | skille z `AddSpells` nie trafiają do postaci, która już ma dany poziom; respec u Withersa obowiązkowy | znane |
| E17 | `Data/Passive.txt:241-257` (`AT_Split_Carry1/2`, kontekst `OnAttack` :245, :255), `Data/Spell_Projectile.txt:222` (`AT_Split` SpellSuccess → `SpawnExtraProjectiles(AT_Split_Hop)`), `:243` (`AT_Split_Hop` SpellSuccess, gałęzie `HasStatus('AT_SPLIT_CARRY_*',context.Source)`), `Data/Passive.txt:231-237` (`AT_Split_Track`, OnCast), `Data/Status_BOOST.txt:309-316` (nośniki, `EndTurn`) | **Przenoszenie debuffów Splittinga zawodne** (test 17:58): raz nic, raz Toksyna od razu na II. Prawdopodobne przyczyny: **(1) kolejność zdarzeń**: nośniki `AT_SPLIT_CARRY_*` nakłada pasywka w `OnAttack`, a skoki spawnuje `SpellSuccess` 1. strzału. Jeśli `OnAttack` wykonuje się po `SpellSuccess` (albo strzały rozszczepienia lądują w tej samej klatce), skok sprawdza nośnik, zanim powstał → „nic”. Ryzyko opisane już w buildzie C (wpis „decyzje autora po teście 2b”, ryzyko C). **(2) Toksyna II jest zgodna z kodem**, jeśli cel skoku miał już moją Toksynę I/II (gałąź II przed I w `:243`). Bez logów nie da się odróżnić od błędu. **(3) Nośniki trwają do końca tury** (`EndTurn`), a zdejmuje je tylko `OnCast` Splittinga. Rozjazd `OnCast`/`OnAttack` przy drugim Splittingu w tej samej turze (Szybkie sztuczki) może przenieść debuffy z poprzedniego 1. celu. | **migracja do Lua** (poz. 2 w kolejce): odczyt debuffów 1. celu i nałożenie na cele skoków w jednym zdarzeniu, bez nośników |
| E18 | `Data/Spell_Projectile.txt:236-247` (`AT_Split_Hop`) | Skoki Splittinga bez wpisów w dzienniku walki (test 17:58). W danych brak flagi lub pola, które by to tłumaczyło (porównanie z DA i vanillą w logu, wpis „test autora (build 17:58)…”). Prawdopodobnie ograniczenie silnika dla `SpawnExtraProjectiles`. | ograniczenie; opcja Lua: własny wpis do dziennika |

## 1e. Ręczne listy w danych (kandydaci do migracji)
| Plik:linia | Wpis | Pole | Pozycje |
|---|---|---|---|
| `Interrupt.txt:16` | `AT_Interrupt_TrickShot` | Conditions | 11 × SpellId |
| `Passive.txt:16` | `AT_Tempo_Track` | Conditions | 4 × SpellId (zwykłe ataki) |
| `Passive.txt:137` | `AT_Volley_I` | Boosts | 3 × SpellId |
| `Passive.txt:164` | `AT_Ace` | StatsFunctors | 42 × SpellId (3 × 14) + 1 × HasAnyStatus (11) |
| `Passive.txt:177` | `AT_Ace_Miss` | Conditions | 14 × SpellId |
| `Passive.txt:178` | `AT_Ace_Miss` | StatsFunctors | 2 × HasAnyStatus (11) |
| `Passive.txt:218` | `AT_QuickTricks` | Boosts (`UnlockSpellVariant`) | 13 × SpellId |
| `Passive.txt:220` | `AT_QuickTricks` | Conditions | 13 × SpellId |
| `Passive.txt:247` | `AT_Split_Carry1` | StatsFunctors | 12 × HasAnyStatus (rodziny 2-elementowe) |
| `Passive.txt:257` | `AT_Split_Carry2` | StatsFunctors | 12 × HasAnyStatus (rodziny) |
| `Spell_Projectile.txt:40,51,62,73,84` | `AT_Lacerating_Bleed/Poison/Burn/Bane/Slow` | SpellSuccess | 2 × HasAnyStatus (11) |
| `Spell_Projectile.txt:95` | `AT_Lacerating_Expose` | SpellSuccess | 2 × HasAnyStatus (11) |
| `Spell_Projectile.txt:139` | `AT_Aimed` | SpellSuccess | 1 × HasAnyStatus (11) |
| `Spell_Projectile.txt:167` | `AT_Echo` | SpellSuccess | 1 × HasAnyStatus (11) |
| `Spell_Projectile.txt:211` | `AT_Split` | SpellSuccess | 1 × HasAnyStatus (11) |
| `Spell_Projectile.txt:232` | `AT_Split_Hop` | SpellSuccess | 1 × HasAnyStatus (11), 2439 znaków |
| `Spell_Target.txt:37` | `AT_Volley_BloodMist` | SpellSuccess | 1 × HasAnyStatus (11) |
| `Spell_Target.txt:49` | `AT_Volley_Rot` | SpellSuccess | 1 × HasAnyStatus (11) |
| `Spell_Shout.txt:68` | `AT_Echo_Return` | SpellProperties | 11 × HasStatus (łańcuch odświeżania) |
| `tools/check_mod.py:34` | `TRICKSHOT_EXEMPT` | (narzędzie) | 3 spelle Salwy |

Razem: 4 listy SpellId skilli (Trick Shot, Ace ×4, Szybkie ×2, próg krytyka Salwy) i 13 kopii listy „mój debuff” (11 statusów).

## 2. Wykonane po raporcie (krok 2–3)
- **Poprawka:** `Data/Passive.txt:236` `"SpellId('AT_Split')\"` → `"SpellId('AT_Split')"`. Przeszukanie wszystkich `Stats/*.txt` (sekwencja `\"` oraz nieparzysta liczba cudzysłowów w liniach innych niż komentarze) dało tylko to jedno trafienie.
- **`tools/check_mod.py`:** nowa kontrola (FAIL): backslash przed cudzysłowem oraz nieparzysta liczba cudzysłowów w linii `data` (komentarze pomijane). Sprawdzona na kopii moda ze starym błędem: FAIL dla `Passive.txt:236`.
- **check_mod:** PASS (69 wpisów, 125 uchwytów EN = PL = użyte, 11 SpellId w Trick Shocie, 41 UUID).
- **Build:** 17:41, 1 866 491 B, zainstalowany. Pak rozpakowany: `Passive.txt:236` = `data "Conditions" "SpellId('AT_Split')"`, 0 wystąpień `\"` w Stats, 73 pliki.
- **Archiwum:** `_staging/L3` → `_archive/L3_data_research/` (+ README). Pliki 2b (`I1..I4`, `BRIEF_common.md`, `research_2b.md`, `research_R1..R4.md`, `review_P1/P2.md`, `entry_2b.md`, `scenario_2b.md`, `decyzje_robocze_autora.md`, `infra_loca.tsv`) → `_archive/2b_staging/`. Narzędzia `_staging/integrate.py`, `prog_add.py`, `spellid_add.py` są starszymi kopiami `tools/`: różni się tylko ścieżka w docstringu, w `integrate.py` także końce linii. Przeniesione do `_archive/2b_staging/tools_old/`. `_staging/` jest pusty, `backup/` i `tmp/` bez zmian.
