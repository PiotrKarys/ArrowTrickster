# Zasady architektury i pułapki silnika (stan `89c5915`)

Ścieżki względem korzenia repo. `M` = `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua`.
Pełna historia decyzji: `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`.

## Zasady (obowiązujące)
- **Data + BG3SE (Lua)**, SE ≥ v33 (`RequiredVersion`), bez fallbacku. Dane = UI, koszty, blokady, progresja, staty, loca; Lua = warunki, liczniki, zwroty, k20, „mój debuff” i Moc (D8).
- **Prefiks `AT_`** w statach, statusach, zasobach, komendach (`at_*`), stanie (`AT_State`) i logach (`[AT]`); każdy nowy obiekt = nowe UUID w `uuid_registry.md`.
- **Staty tylko w `tools/stats_src/*.txt`**; `tools/gen_registry.py` generuje `Public/.../Stats/Generated/Data/*.txt`. Wartości balansu w `tools/balans.json` (makro `{{VAL:KLUCZ}}`).
- **Rejestr `tools/at_registry.json`** = jedno źródło spelli, pasywek, statusów i list; listy SpellId tylko makrami `{{SPELLID_OR:LISTA}}` / `{{NAMES:LISTA}}`.
- **Pliki generowane (nie edytować):** `M/Core/Registry.lua`, `M/Core/ProgressionData.lua`, `M/Core/BuildInfo.lua`, staty w `Public/`.
- **Jedna mechanika w jednym miejscu:** plik `M/Mechanics/*.lua` ma w 1. linii `-- OWNS: <mechanika>`, a `tools/check_mod.py` ma wykrywacz w `OWNS_DATA`. Wyjątek: `ShadowArcher.lua` (logika w danych) na liście `LUA_NO_OWNS` (`tools/check_mod.py:472`).
- **Lua:** bez globali, stan w ModVars `AT_State` (klucze płaskie), zero `Osi.*` przy ładowaniu pliku, listenery silnika tylko w `M/Core/Events.lua`, niepewne API = `-- VERIFY:`. Każde pole stanu tury musi być w `M.FIELDS` (test `ST.TURN.FIELDS_PERSIST`).
- **Bez wpisów DEPRECATED**, `at_sync` tylko suchy przebieg (D7). Build wydaniowy usuwa testy i most.
- **Komentarze `//` w `tools/stats_src/` są kopiowane 1:1 do `Public/.../Stats/Generated/Data/`** (`tools/gen_registry.py:145-158`); zmiana samego komentarza bez regeneracji = `DIFF` w `gen_registry --check`, czyli FAIL `check_mod` (10b). Znane nieaktualne komentarze o Ukłonie: `tools/stats_src/Passive.txt:156`, `tools/stats_src/Status_BOOST.txt:358-359` (kod: Ukłon wygrywa z dopłatą, `M/Mechanics/Bow.lua:2-5`).

## Checklista nowego skilla
Rejestr (`tools/at_registry.json`) → staty w `tools/stats_src/` (koszt i blokada w danych, listy makrami, bez „mój debuff”/Mocy) → Lua z `-- OWNS:` + wykrywacz w `check_mod.py` + komenda `at_*` na białej liście mostu → loca EN i PL (ta sama `version`, terminy PL z gry) → UUID w `uuid_registry.md` → progresja przez `AddSpells` w `Selectors` (bez rang) → wzorzec potwierdzony plik:linia w vanilli/BG3Reference → ikona `art/icons/AT_Icon_<Nazwa>.png` (min. 1024) → test w `M/Tests/Cases/` + `check_mod` PASS + offline static PASS.

## Narzędzia — rzeczywiste flagi na `89c5915`
| Narzędzie | Flagi |
|---|---|
| `tools/gen_registry.py` | `--quiet`, `--check` (diff bez zapisu, kod 1) |
| `tools/gen_progression_lua.py` | tylko `--quiet` (zawsze zapisuje; **brak `--check`**) |
| `tools/gen_buildinfo.py` | `--quiet`, `--release`, `--out <plik>` |
| `tools/check_mod.py` | tylko `--rebuild-icon-cache`; sam woła `gen_registry.py --check --quiet` (kontrola 10b); dla `ProgressionData.lua` sprawdza tylko istnienie pliku |
| `tools/bridge.py` | `status`, `send <cmd> [arg...]`, `--timeout S`, `--safe`, `--json` |
| `build.ps1` | generatory z `--quiet` (zapis) → `check_mod.py` jako bramka → pak; `-Release <wersja>` |

## Pułapki silnika BG3 (potwierdzone, nie powtarzać)
**Staty i dziedziczenie**
- Ten sam spell w dwóch `UnlockSpellVariant` jednego pola = crash przy ładowaniu (reguła `check_mod`).
- Wartość `data` ≥ ~4096 znaków zawiesza ładowanie; limit moda 4000 (WARN), znak spoza ASCII = FAIL.
- `using` tylko na wpis z tego samego pliku i leżący **wyżej**; `using` nie przenosi `UseCosts` na kontener (koszt wpisz wprost, też `DualWieldingUseCosts`).
- Pole `Base` i inne pola int to `ConstantInt` ("2.5" → 2); `check_mod` 11c = FAIL.
- Ujemny `ModifyUseCosts(Add,…)` nie działa — zniżka przez `Replace`. Dwa warianty kosztu na jednym spellu się nie łączą (osobne statusy).
- `MinimumRollResult` z typem rzutu ataku podejrzany o crash przy wczytaniu save'a (nieużywany).
- Spell w ziemię (GROUND): `Character()` w `TargetConditions` wymusza postać; używaj `not Self() and not Ally() and not Item() and not Dead()`.
- Typ `Teleportation` zawsze przenosi — rzutu obronnego wroga przed teleportem nie da się zrobić w danych.

**Statusy**
- Statusy pomocnicze z `DisableCombatlog` (inaczej pusty wpis w dzienniku); znaczniki też `DisableOverhead;DisablePortraitIndicator;IgnoreResting`.
- `IF(HasStatus(..))` w `Boosts` statusu liczy się tylko przy nałożeniu — po zmianie warunku nałóż status ponownie.
- Statusy-napisy z czasem 0 znikają od razu (używaj 6 s); napisy z jednej klatki się scalają (odstęp ~350 ms, `STAGGER_MS`).
- Dwa statusy `DealDamage` z tej samej klatki się nie sumują; `DealDamage(MainRangedWeapon,…)` nałożony z Lua bierze broń strzelca.
- Silnik bierze większe temp HP; vanillowe `FALSE_LIFE` nadpisuje Tarczę (Tarcza zapisuje komponent `health`).

**Przerwania i Osiris**
- Przerwania nie pytają niewidzialnej postaci bez `InterruptWhileInvisible`.
- Reakcja na obrażenia od wroga: `InterruptContext OnPreDamage` (brak kontekstu „po obrażeniach”).
- `Osi.UseSpell` omija koszt, akcję i cooldown w walce. `Osi.PlayAnimation` bierze zasób animacji, nie `SpellAnimation`.
- `Osi.RemoveSpell` na spellu z `AddSpells` nie trzyma. `Ext.Require` działa tylko przy ładowaniu pliku.
- SE v33 zwraca pola funktorów jako `Array<stats::FunctorGroup>` — testy runtime N/A, pola sprawdza `check_mod`.

**Progresja i ekran awansu**
- Ramkę „Akcje” rysuje tylko `AddSpells` albo widoczna pasywka z `UnlockSpell`; ukryty nośnik jej nie pokaże.
- `PassivePrototype` ukrywa wpis w panelu awansu; `IsHidden` wygrywa z `ForceShowInCC`.
- `PassivesRemoved` na wyższym poziomie zdejmuje pasywkę (i jej `UnlockSpell`) także na istniejącym save'ie — mechanizm Mistrzostwa trików.
- Pierwsza grupa ekwipunku startowego przepada (krótki łuk ×2 w `Equipment.txt`).
- Lokalizacja tylko jako `english.xml`/`polish.xml` (format `.loca` nie był przyjmowany).

## Wzorce danych (do ponownego użycia)
- Przełącznik: pasywka `IsToggled;ToggledDefaultAddToHotbar;Highlighted` + własny `ToggleGroup`, bez MetaMagic; `ToggleOn/OffFunctors` nakłada status-znacznik.
- Łańcuch skoków (Seria): wzorzec DA (`ProjectileCount "4"`, `IgnorePreviouslyPickedEntities`, `WeaponTypes "None"`, bez `IsAttack`).
- Efekty z DA kopiowane jako MEI z nowymi UUID (`check_mod` reguła 11).
- Bonus cech w kreatorze: `SelectAbilityBonus(...)` tylko w wierszu poz. 1 single-class.
