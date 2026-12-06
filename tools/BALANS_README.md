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
| `CURTAIN_CAP_PER_LEVEL` | Limit tymczasowych PW na poziom klasy z Kurtyna. |
| `CURTAIN_START_TRICKS` | Liczba Trickow, wedlug ktorej Kurtyna wylicza poczatkowa Tarcze. |

Zwroty Tempo maja zakres 0-3, bo dla tych wartosci istnieja osobne statusy/opisy.
Generator sprawdza poprawne typy, zakresy i rosnace progi.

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
3. Po zmianie Tarczy/Kurtyny sprawdz tymczasowe PW za Trick, limit, start walki
   i koniec walki.
4. Z lukiem lub kusza sprawdz Rozdanie, trzy rangi Gwozdzia programu, pierwszy cel Serii,
   Przebicie oraz pierwszy strzal Salwy. Obrazenia powinny korzystac z zalozonej broni.
5. Osobno sprawdz skoki Serii i kolejne strzaly Salwy - sa nakladane statusami.
   Nie zakladamy, ze `MainRangedWeapon` dziala w ich `OnApplyFunctors`.
6. Potwierdz, ze obrazenia Force Mocy i Detonatora nie ulegly zmianie.
