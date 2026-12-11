# Zmiana balansu Arrow Trickster

Wszystkie liczby i formuly balansu sa w `tools/balans.json`, w obiekcie `wartosci`.
Nie edytuj recznie wygenerowanych plikow w `Public/.../Stats/Generated/` ani
`Core/Registry.lua` - generator nadpisuje je wartosciami z tego JSON-a.

Klucze zaczynajace sie od `_` sa komentarzami dla autora i sa pomijane przez generator.
Zwykle liczby zapisuj jako liczby JSON, np. `"TRICKS_ACE_REFUND": 2`.
Formuly statow sa tekstem JSON, np.
`"DMG_PIERCING": "MainRangedWeapon+LevelMapValue(AT_SkillBonus),MainRangedWeaponDamageType"`.
W tekscie formuly nie dodawaj cudzyslowow BG3. Zachowaj ASCII oraz skladnie wyrazen gry.

## Pola w `wartosci`

### Obrazenia

| Klucz | Co zmienia |
|---|---|
| `DMG_LACERATING` | Rozdanie i cztery warianty: obrazenia glowna bronia dystansowa, typ obrazen broni i `AT_SkillBonus`. |
| `DMG_AIMED_I` | Gwóźdź programu I: obrazenia broni + poziom postaci + 2k8. Zrecznosc jest juz uwzgledniona w obrazeniach broni. |
| `DMG_AIMED_II` | Gwóźdź programu II: obrazenia broni + poziom postaci + 3k8. |
| `DMG_AIMED_III` | Gwóźdź programu III: obrazenia broni + poziom postaci + 4k8. |
| `DMG_SPLIT` | Pierwszy cel Serii: `MainRangedWeapon - 2 + AT_SkillBonus`. Tooltip używa tej samej wartości; mechaniczne obrażenia mają minimum 1. Typ obrażeń z broni. |
| `DMG_SPLIT_HOP` | Stala formula skokow Serii w `OnApplyFunctors`. Zostaje bez `MainRangedWeapon`, bo nie potwierdzilismy jego dzialania w statusie. |
| `DMG_SPLIT_CRIT_EXTRA` | Dodatkowa kosc przy krytycznym skoku Serii. |
| `DMG_PIERCING` | Przebijajacy strzal: obrazenia broni + `AT_SkillBonus`, typ obrazen broni. |
| `DMG_VOLLEY_FIRST` | Pierwszy strzal Salwy: obrazenia i typ obrazen glowna bronia dystansowa. |
| `DMG_VOLLEY_FOLLOWUP` | Zwykle obrazenia 2. i 3. strzalu Salwy nakladane przez status (obecnie 1k4). |
| `DMG_VOLLEY_FOLLOWUP_CRIT` | Obrazenia krytyczne 2. i 3. strzalu Salwy nakladane przez status (obecnie 2k4). |
| `DMG_DETONATOR_DAGGER` | Dodatkowe obrazenia od broni zalozonej w glownej rece podczas ukrytego ciosu Detonatora. Wymagany jest sztylet; typ i wartosc bazowa bierze formuła z broni. |

Obrazenia Force, Moc i tiki Detonatora pozostaja oddzielne od `DMG_DETONATOR_DAGGER`.
Obrazenia statusowych skokow Serii i kolejnych strzalow Salwy trzeba zweryfikowac w grze po ich zmianie.

### Pula Trickow i pasywki

| Klucz | Co zmienia |
|---|---|
| `TRICKS_PER_LEVEL` | Przyrost puli z poziomu na poziomach 1, 4, 8, 12 i 16 oraz wartosc puli w wierszu multiclass na poziomie 1. |
| `TRICKS_POOL_THRESHOLD_1` ... `_5` | Progi sumy modyfikatorow Zrecznosci i Charyzmy pasywki `AT_TricksPool`. Musza rosnac. |
| `TRICKS_POOL_GAIN` | Liczba Trickow z kazdego osiagnietego progu pasywki `AT_TricksPool`. |
| `TRICKS_SHORT_REST_PERCENT` | Procent maksymalnej puli odzyskiwany przy krotkim odpoczynku (0-100). |
| `TRICKS_TEMPO_FIRST_TURN` | Zwrot z pasywki Tempo w pierwszej turze walki. |
| `TRICKS_TEMPO_EMPTY` | Zwrot z Tempo, gdy poprzednia ture zakonczono z 0 Trickow. |
| `TRICKS_TEMPO_NONEMPTY` | Zwrot z Tempo, gdy poprzednia ture zakonczono z co najmniej 1 Trickiem. |
| `TRICKS_BASIC_ATTACK_GAIN` | Zwrot za trafienie zwyklym atakiem (raz na runde). |
| `TRICKS_ACE_REFUND` | Zwrot pasywki Asa w rekawie. |
| `TRICKS_AUDIENCE_REFUND` | Zwrot pasywki Publicznosci. |
| `TRICKS_LADDER_REFUND` | Zwrot pasywki Drabinki. |
| `SHIELD_MIN_THP_PER_TRICK` | Minimalna liczba tymczasowych PW za wydany Trick dla Tarczy. |
| `SHIELD_CAP_PER_LEVEL` | Limit tymczasowych PW z Tarczy na poziom klasy. |
| `CURTAIN_ACTIVE_PER_LEVEL` | Tymczasowe PW na poziom klasy z aktywnej zdolnosci Podniesienie kurtyny (poza limitem Tarczy). Koszt zdolnosci: `COST_CURTAIN`. |

Zwroty Tempo maja zakres 0-3, bo dla tych wartosci istnieja osobne statusy/opisy.
Generator sprawdza poprawne typy, zakresy i rosnace progi.

### Pozostale liczby (centralizacja 2026-12-10)

Grupy w `balans.json` (komentarz `_grupa` nad kazda opisuje znaczenie):

| Grupa | Klucze | Gdzie trafiaja |
|---|---|---|
| Klasa | `HP_BASE`, `HP_PER_LEVEL`, `SKILL_BONUS_BY_LEVEL` (20 liczb), `MOC_BY_LEVEL`, `MOC_HALF_BY_LEVEL` (20 kosci) | `ClassDescriptions.lsx`, `Levelmaps/LevelMapValues.lsx` (generator) |
| k20 | `K20_DEBUFF_DC`, `K20_PIERCING_DC`, `K20_VOLLEY_DC`, `K20_SPLIT_CARRY_DC` | Lua: DebuffRoll, Piercing, Volley, Splitting |
| Kubek | `CUP_ADD_TURNS`, `CUP_ADD_TURNS_BIS`, `CUP_LEVEL_UP_TURNS`, `CUP_RESET_TURNS`, `CUP_MAX_TURNS` | Lua: DebuffRoll, LongShow |
| Koszty | `COST_*`, `SENTINEL_COSTS`, `SPLIT_HOP_COSTS`, `QUICK_COSTS`, `FINALE_FREE_USES`, `FINALE_COSTS`, `STEP_EXTRA_COST`, `SHADOW_DISCOUNT`, `TRICKS_DETONATOR_REFUND`, `DETONATOR_MIN_DEBUFFS` | `at_registry.json` (pole `koszt`), staty (`{{COST:}}`, `{{IDX:}}`, `{{SUM:}}`), Lua |
| Zasiegi | `SPLIT_HOP_RADIUS`, `VOLLEY_AREA_RADIUS`, `UMBRAL_STEP_RANGE`, `SENTINEL_RANGE`, `DETONATOR_RANGE`, `PIERCING_RANGE`, `SLEIGHT_CHEER_RADIUS`, `GRAND_SHOW_AURA_RADIUS`, `VANISH_TELEPORT_DIST`, `TELE_AREA` | staty, Lua (Seria, Znikanie, Teleportujacy strzal: wspolny promien przeniesienia 12 m) |
| Kosci i czasy | `DOT_DIE`, `BANE_I_DIE`, `BANE_II_DIE`, `DETONATOR_DIE`, `DETONATOR_DICE_PER_DEBUFF`, `SLEIGHT_*`, `ACE_MARK_TURNS`, `SKILL_ATTACK_PENALTY` (twarda kara do trafienia wszystkich skilli z rzutem, lista ACE_ALL, pasywka AT_Moc; rangi Gwozdzia roznia sie tylko obrazeniami; kara widoczna w opisie Atutu), `GRAND_SHOW_ALLY_ATTACK`, `PIERCING_SAVE_DC_BASE`, `TELE_SAVE_DC_BASE` (ST wroga Teleportujacego strzalu na Charyzme: 8 + biegloscia + mod. Charyzmy), `VOLLEY_SHOTS_MIN/MAX`, `SHOW_FINALE_AT` | staty, Lua |

`MAIMED_SLOW_PERCENT` (Okaleczenie) to ruch DO N% normalnego (`ActionResourceMultiplier(Movement,N,0)`): 50 = polowa ruchu, nie "spowolnienie o 50%"; mniejsza liczba = mocniejsze spowolnienie.

Makra w `tools/stats_src/*.txt` (tylko w liniach `data`): `{{VAL:KLUCZ}}`, `{{IDX:LISTA:N}}` (element od 1),
`{{SUM:LISTA:N}}` (suma pierwszych N), `{{COST:SPELL}}` (cale pole `koszt` z `at_registry.json`).

**Statusy z wartoscia w nazwie** (`AT_QUICK_COST_N`, `AT_QUICK_SHADOW_N`, `AT_SENTINEL_NEXT_N`, `AT_DETO_D10_n`,
`AT_STEP_SHADOW_1`) nie sa generowane. Po zmianie `QUICK_COSTS`, `FINALE_COSTS`, `SENTINEL_COSTS`, `SHADOW_DISCOUNT`,
`STEP_EXTRA_COST` albo kosci Detonatora `check_mod` powie, ktorego statusu lub ktorej liczby brakuje w danych —
dopisz go w `Status_BOOST.txt`.

## Opisy (loca EN/PL)

`tools/balans_loca.json` wiaze teksty z kluczami: kazdy fragment (np. `"costs {SENTINEL_COSTS.2} Tricks"`)
musi wystapic w tekscie uchwytu. Po zmianie wartosci `check_mod` da FAIL z dokladnym brakujacym fragmentem —
popraw wtedy tekst w `english.xml` i `polish.xml` (terminy PL tylko z gry). Skladnia: `{KLUCZ}`, `{KLUCZ.N}`,
`{KLUCZ.abs}`, `{KLUCZ.dice}` (ostatnia kosc formuly, w PL `NkM`), `{KLUCZ.minus}`. Liczby w `[1]`, `[2]`
(DescriptionParams) zmieniaja sie same.

## Dokumenty (.md)

Liczby balansu w dokumentach pisz jako `` `KLUCZ` (wartosc) ``, np. `` `QUICK_COSTS` (1/2/4/8) ``, `` `K20_DEBUFF_DC` (7) ``
(lista = wartosci rozdzielone `/`, kosci `NdM` pisane `NkM`). `check_mod` sprawdza wartosc w nawiasie w plikach z listy
`dokumenty` w `tools/balans_loca.json` (README, koncept, progresja, stan, checklista). Zdania bez kluczy (README dla gracza)
wiaze sie fragmentami `pl` w tej samej liscie (skladnia jak dla loca). Po zmianie wartosci popraw tekst dokumentu.
Dziennik decyzji (`decyzje_i_zmiany.md`) i archiwum nie sa sprawdzane: zapisuja stan z dnia decyzji.

## Co pilnuje check_mod (10d)

- kazdy klucz `balans.json` jest gdzies uzyty; `R.balance.X` w Lua istnieje w JSON;
- w `Mechanics/*.lua` stale `M.X = liczba` tylko z `R.balance` (wyjatki: `*_MS`, `*_SEC`, linia z `-- TECH: powod`);
- w `stats_src` zadnych recznych kosztow `AT_Tricks:N`, promieni, `Distance(N)`, kosci `NdM`, zwrotow i progow Trikow;
- Uklon (10a): koszt w Trikach kazdego skilla z `grupa_showmana` (bez `bez_uklonu`, tez wariantow) musi miescic sie w `koszt_trikow` listy TRICKS, inaczej FAIL "dodaj N do koszt_trikow" (zmiana `COST_*` na 4+ wymaga wpisu w rejestrze);
- statusy z wartoscia w nazwie zgodne z balansem; liczby w loca i w dokumentach z tabela powiazan.

## Jak dodac modyfikator

1. Zmien formule istniejacego klucza `DMG_*` albo dodaj nowy, unikalny klucz z liter,
   cyfr i `_` w `wartosci`. Przyklad dodania dodatkowej kosci do Przebicia:

   ```json
   "DMG_PIERCING": "MainRangedWeapon+LevelMapValue(AT_SkillBonus)+1d6,MainRangedWeaponDamageType"
   ```

   Formula `MainRangedWeapon` juz zawiera obrazenia broni i modyfikator atrybutu.
   Nie dodawaj ponownie `DexterityModifier`, chyba ze celowo chcesz liczyc go drugi raz.
2. W przypadku nowego klucza podepnij go w odpowiednim `tools/stats_src/*.txt`
   przez `{{VAL:KLUCZ}}` albo pobierz z Lua jako `R.balance.KLUCZ`.
   Samo dodanie klucza do JSON-a niczego w grze nie zmienia.
3. Jesli wartosc pojawia sie w opisie, zaktualizuj tez generowanie lub `DescriptionParams`,
   by tooltip nadal odpowiadal mechanice.
4. Uruchom generator, walidacje i testy opisane ponizej. Nie poprawiaj recznie plikow
   wygenerowanych - popraw zrodlo i wygeneruj je ponownie.

## Komendy

Uruchamiaj z katalogu glownego repozytorium. Zamknij gre przed budowaniem, jesli build
ma instalowac moda w katalogu gry.

```powershell
python -I tools/gen_registry.py
python -I tools/check_mod.py
python -P tools/offline/run_tests.py static
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

`gen_registry.py` aktualizuje staty, lokalizacje/opisy i wygenerowane dane Lua.
`check_mod.py` sprawdza zgodnosc zrodel i wynikow generatora.
Test `static` uruchamia statyczne przypadki offline. `build.ps1` ponownie generuje dane,
wykonuje `check_mod.py`, pakuje moda i domyslnie go instaluje.

Aby zbudowac pakiet bez instalowania:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -NoInstall
```

## Sprawdzenie w grze

1. Sprawdz pule na poziomach 1, 4, 8, 12 i 16; premia `AT_TricksPool` jest osobna.
   Poziomy 13-20 wymagaja moda UnlockLevelCurve.
2. Przetestuj zwroty `AT_TricksPool`, krotki odpoczynek, Tempo, zwykly atak, Asa,
   Publicznosc i Drabinke. Porownaj ilosc Trickow przed i po aktywacji.
3. Po zmianie Tarczy/Kurtyny sprawdz tymczasowe PW za Trick, limit, rzut Kurtyny (PW poza limitem)
   i koniec walki.
4. Z lukiem lub kusza sprawdz Rozdanie, trzy rangi Gwozdzia programu, pierwszy cel Serii,
   Przebicie oraz pierwszy strzal Salwy. Obrazenia powinny korzystac z zalozonej broni.
5. Osobno sprawdz skoki Serii i kolejne strzaly Salwy - sa nakladane statusami.
   Nie zakladamy, ze `MainRangedWeapon` dziala w ich `OnApplyFunctors`.
6. Potwierdz, ze obrazenia Force Mocy i Detonatora nie ulegly zmianie.

## Model balansu v7: opcje startu walki i pliku wyjsciowego
- `python -P tools/balance_v7.py --start-tricks N` - walka zaczyna sie z N Trikami (pula maksymalna bez zmian, zwroty i Rytm dzialaja jak zwykle); bez opcji pelna pula (zachowanie domyslne, raport `docs/BALANS_v7.md` bez zmian).
- `--out sciezka` (z `--md`) - zapis raportu do innego pliku (wzgledem katalogu projektu) zamiast `docs/BALANS_v7.md`, np. `--out tmp/start5.md`. Przebieg z `--start-tricks` zapisuje stan do `tmp/offline_out/v7_last_start.json` (nie nadpisuje `v7_last.json`).
- W wyniku procesu Lua doszlo pole 14: srednia liczba uzyc Prestizu na walke w ocenie koncowej (`prestige` w wierszach wyniku).
