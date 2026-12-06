# Zmiana balansu Arrow Trickster

Liczby obrażeń zmieniaj w `tools/balans.json`, w obiekcie `wartosci`. Nie poprawiaj ręcznie wygenerowanych plików w `Public/.../Stats/Generated/` ani plików Lua generowanych z rejestru. W źródłach statów (`tools/stats_src/*.txt`) wartości są oznaczone makrem `{{VAL:KLUCZ}}`; `tools/gen_registry.py` wstawia za nie wartość z JSON-a.

Klucze zaczynające się od `_` są opisami dla człowieka i generator je pomija. Wartości tekstowe zapisuj jako poprawne wyrażenia statów BG3, ASCII i bez dodatkowych cudzysłowów. Wartości liczbowe wpisuj jako liczby JSON, nie jako tekst.

## Pola w `balans.json`

| Klucz | Co zmienia |
|---|---|
| `TRICKS_PER_LEVEL` | Liczba Tricków dodawana na poziomach 1, 4, 8, 12 i 16. Ta sama wartość jest pulą w wierszu multiclass na poziomie 1. Przy obecnym `3` pula z poziomu wynosi 3 / 6 / 9 / 12 / 15 przed osobną premią pasywki `AT_TricksPool`. |
| `DMG_LACERATING` | Rozdanie: obrażenia głównej broni dystansowej, typ obrażeń z broni oraz `AT_SkillBonus`. Używane przez bazę i cztery warianty (5 wpisów). |
| `DMG_AIMED_I` | Gwóźdź programu I: obrażenia broni + poziom postaci + 2k8. Zręczność nie jest dodawana osobno, bo jest już w obrażeniach broni. |
| `DMG_AIMED_II` | Gwóźdź programu II: obrażenia broni + poziom postaci + 3k8. |
| `DMG_AIMED_III` | Gwóźdź programu III: obrażenia broni + poziom postaci + 4k8. |
| `DMG_SPLIT` | Pierwszy cel Serii: obrażenia broni − 2 + `AT_SkillBonus`, minimum 1; typ obrażeń z broni. |
| `DMG_SPLIT_HOP` | Stałe obrażenia skoków Serii w `OnApplyFunctors`. Zostają niezależne od `MainRangedWeapon`, dopóki nie zostanie to sprawdzone w grze. |
| `DMG_SPLIT_CRIT_EXTRA` | Dodatkowa kość przy krytycznym skoku Serii. |
| `DMG_PIERCING` | Przebicie: obrażenia broni + `AT_SkillBonus`, typ obrażeń z broni. |
| `DMG_VOLLEY_FIRST` | Pierwszy strzał Deszczu sztuczek: obrażenia i typ obrażeń głównej broni dystansowej. |
| `DMG_VOLLEY_FOLLOWUP` | Zwykłe obrażenia 2. i 3. strzału Deszczu sztuczek, nakładane przez status: stałe 1k4. |
| `DMG_VOLLEY_FOLLOWUP_CRIT` | Obrażenia krytycznego 2. lub 3. strzału Deszczu sztuczek, nakładane przez status: stałe 2k4. |

Detonator i Moc zadające obrażenia Force nie są częścią tej zmiany i pozostają bez zmian.

## Dokładne komendy

Uruchamiaj je z katalogu głównego repozytorium. Przed buildem zamknij grę, bo domyślny build instaluje pakiet do folderu `Mods` gry.

```powershell
python -I tools/gen_registry.py
python -I tools/check_mod.py
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

`gen_registry.py` aktualizuje źródła pochodne, w tym staty, pulę w progresji/opisach oraz wygenerowane dane Lua. `check_mod.py` sprawdza poprawność i zgodność wygenerowanych plików. `build.ps1` ponownie uruchamia generatory i `check_mod.py`, pakuje moda i instaluje go. Jeśli chcesz tylko zbudować pakiet bez instalowania go w grze:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -NoInstall
```

## Sprawdzenie w grze

1. Sprawdź poziom puli na 1, 4, 8, 12 i 16: powinno przybywać po `TRICKS_PER_LEVEL`. Wartość na poziomie 16 wymaga moda UnlockLevelCurve. Premia z `AT_TricksPool` jest osobna.
2. Wyposaż postać w łuk lub kuszę i sprawdź Rozdanie, trzy rangi Gwoździa programu, pierwszy cel Serii, Przebicie i pierwszy strzał Deszczu sztuczek. Obrażenia oraz typ obrażeń powinny zmieniać się wraz z bronią.
3. Sprawdź, że Gwoźdź programu nie dolicza Zręczności drugi raz.
4. Oddzielnie sprawdź obrażenia statusów 2. i 3. strzału Deszczu sztuczek (1k4, krytyk 2k4) oraz skoków Serii (`DMG_SPLIT_HOP` i dodatkowa kość krytyku). Nie zakładamy, że `MainRangedWeapon` działa w `OnApplyFunctors`.
5. Upewnij się, że obrażenia Force Mocy i Detonatora pozostały bez zmian.
