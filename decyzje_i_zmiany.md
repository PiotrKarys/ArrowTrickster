# Decyzje obowiązujące (wyciąg, stan `89c5915`)

Pełny dziennik 2026-11-25 … 2026-12-06 (bez zmian): `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`. Zasady architektury i pułapki silnika: `docs/opencode/00_ZASADY_I_PULAPKI.md`. Odrzucone i otwarte: `docs/opencode/01_ODRZUCONE_I_OTWARTE.md`. Nowe decyzje dopisuj na końcu tego pliku (`## RRRR-MM-DD: temat`).

## Klasa i progresja
- Klasa 1–20, bez podklas i czarowania, szkielet i tożsamość łotra; k8, rzuty obronne Zr/Cha, lekki pancerz, broń prosta, łuki, kusze, sztylety (bez średniego pancerza, A10). Multiclass obsługiwany danymi, bez celu balansowego.
- Progresja v6 (`docs/projekt_progresji.md`); featy na 4/8/12/16, poz. 19 bez nowej cechy. Poziomy 13–20 wymagają UnlockLevelCurve.
- Rangi tylko przez Mistrzostwo trików I/II/III (5/7/11): Gwóźdź programu i Przetasowanie. Pozostałe skille bez rang (2026-12-04).
- Na 3 i 9 wybór Tempo / Showman; Wybór sceniczny B na 3/9/13 (Kurtyna, Oklaski, Bis).
- Ekwipunek: krótki łuk ×2 (pierwsza grupa przepada) + sztylet (2026-12-03).

## Zasób i rytm walki
- Pula: `TRICKS_PER_LEVEL = 3` (`tools/balans.json`) na poz. 1/4/8/12/16, multiclass też na poz. 1; `AT_TricksPool` +1 za każde 4 pkt modyfikatorów Zr+Cha; krótki odpoczynek 50%, długi 100% (2026-12-06).
- Zwykły trafiony atak: +1 Trick raz na rundę; we własnej turze blokuje najbliższy zwrot Tempa.
- **Atak okazyjny poza własną turą** (2026-12-05): +1 Trick jak zwykły atak, zeruje Rytm, **nie blokuje** Tempa (`Mechanics/Tempo.lua`, `M.CountsAttack(inTurn)`).
- Tempo: 1. tura walki +1; dalej +3 przy 0 Trikach na końcu poprzedniej tury, +2 przy 1+. Strażnik mroku nie wpływa na Tempo.
- Ostatni trik: liczy koniec poprzedniej własnej tury (0 Trików), nie start tury.
- Szybkie sztuczki od 4: koszt 1/2/4/8, dalej 8; Cienisty łucznik −1 w zasłonięciu (min. 1); przełącznik zawsze dostępny, dopłata tylko w podpowiedzi skilla. Ukłon wygrywa z dopłatą Szybkich sztuczek.
- Wielki finał (20): akcja dodatkowa raz na walkę; trzy szybkie użycia bez dopłaty, potem 1/4/8, dalej 8.

## Skille i efekty
- Rzut triku: Rozdanie 2×k20 od 7 (ułatwienie); każdy efekt dodatkowy k20 od 10 bez ułatwienia.
- Obrażenia i typ broni: Rozdanie, Gwóźdź programu (bez drugiego Zr), 1. cel Serii, Przebicie, 1. strzała Deszczu; statusowe strzały i skoki Serii mają stałe makra (2026-12-06).
- Kubek debuffów: skok poziomu przy 5 turach, reset do 2, maks. 4 tury na najwyższym poziomie (2026-12-05).
- Prestiż: teleport z Lua na wolny punkt obok celu, cios bez ruchu, `AT_DETO_NOAOO` blokuje atak okazyjny (2026-12-05); wymaga 3 różnych rodzin efektów i sztyletu; zabójstwo +3 Triki.
- Strzał teleportujący usunięty (2026-12-03). „Mój debuff” = dowolny status `AT_` na celu, bez sprawdzania źródła; liczony w Lua (D8).

## Architektura i proces
- Data + BG3SE, twarda zależność (SE ≥ v33). Prefiks `AT_` i nowe UUID wszędzie. Staty tylko w `tools/stats_src/`, rejestr `tools/at_registry.json`.
- `at_sync` tylko suchy przebieg (D7); bez wpisów DEPRECATED (brak save'ów z AT).
- `tools/check_mod.py` = bramka `build.ps1`. Wydanie (`build.ps1 -Release`) bez logów, testów i mostu; wszystkie zdarzenia skilli w dzienniku walki.
- Nazwy EN w motywie scenicznym (Showstopper, Dealer's Choice, The Prestige…; zatwierdzone 2026-12-05); PL tylko terminy z gry.
- Luźny pomysł autora to nie decyzja: warianty i pytanie, potem kod.

## 2026-12-10: drabinka bez Showmana (decyzja autora)
- Owacja na stojąco daje zwrot za 4. różną zdolność także bez pasywki Showman (np. ścieżka Tempo); kod `89c5915` bez zmian (`Mechanics/Ladder.lua:55-56`, bramka tylko `AT_Ladder` i własna tura).
