# ARCHIWUM — Arrow Trickster v2.2 (repo zamknięte 2026-12-12)

To repozytorium jest **zarchiwizowane i tylko do odczytu**. Nie rozwijamy tu już moda.
Zostaje jako **kotwica porównawcza**: źródło działających logik, zachowań, testów i znanych błędów.

## Co jest w środku

- `main` = `e46e782` — kod źródłowy wydania **v2.2** z 2026-12-11 16:14.
- Zawartość `main` odpowiada **1:1** pakietowi `ArrowTrickster_v2.2.pak` (wypakowanemu i porównanemu plik po pliku).
  Jedyny wyjątek: `ScriptExtender/Lua/Core/BuildInfo.lua` — w repo stoi na stałe `build = "dev"` / `release = false`,
  a w paku jest stempel daty buildu i `release = true` (tak działa `build.ps1`).
- Ten pak jest **ostatnią wersją potwierdzoną w grze**: działa, bez znanych błędów. To jest punkt odniesienia.

## Gdzie trwa dalsza praca

- Prywatne repo: **`PiotrKarys/ArrowTrickster3`**, gałąź `update/nowe-doty`, linia wydań **3.x** (`modVersion 3.0.0.0`).
- Pełna historia tego repo została tam sklonowana — nic nie zginęło.
- Tam trafił też pakiet „wszystkie liczby rozgrywki do `tools/balans.json`” + strażnik liczb w loca
  (praca z 2026-12-11 po buildzie v2.2); przeszedł bramki offline, ale **nie był jeszcze testowany w grze**.

## Jak odtworzyć build z tego repo

```powershell
# gra wyłączona; wymaga Python + LSLib (Divine.exe) wg CLAUDE.md
python -I tools/gen_registry.py
python -I tools/check_mod.py        # musi być PASS
python -P tools/offline/run_fuzz.py --n 400 --seed 1
powershell -File build.ps1          # -Release vX, gdy chcesz kopię w release\
```

Uwaga: świeży klon nie ma wygenerowanych ikon (`*.DDS` są w `.gitignore`);
pierwsze `check_mod` da FAIL „brak ikony zasobu” do czasu uruchomienia
`python -P tools/png_to_skill_icons.py art/icons <modDir> <publicDir>` (robi to `build.ps1` w kroku 0).

## Bramki (stan na 2026-12-12)

| bramka | wynik |
|---|---|
| `check_mod` | PASS |
| `run_tests static` | PASS 1707, FAIL 0, SKIP 2 |
| `run_tests state` | PASS 1345, FAIL 0, SKIP 4 |
| `run_fuzz --n 400 --seed 1` | 0 FAIL |

## Tagi

- `v2.2-dziala` — `e46e782`, baza kodu wydania v2.2 (to, co leży w grze).
- `v2.1-dziala` — poprzednie wydanie.
