# Arrow Trickster v1.0 (2026-12-02)

Pierwsza wersja klasy zbudowanej od zera (projekt progresji v4). Łucznik bez czarowania z zasobem Triki: seria różnych zdolności w turze, odnawianie trików, negatywne efekty jako dodatek.

## Wymagania
- Baldur's Gate 3 z **Script Extenderem (BG3SE) v33+** — bez niego mod nie działa (logika klasy jest w Lua).
- Poziomy 13–20: mod **UnlockLevelCurve** (klasa ma własną progresję do 20).
- Nie łączyć ze starą wersją (`ArrowTrickster_old`, te same nazwy `AT_*`): stary pak usunąć z `Mods\` i z Mod Managera.

## Instalacja
`powershell -File build.ps1 -Release v1.0` (gra wyłączona): generatory, `check_mod` jako bramka, pak instalowany w `%LocalAppData%\Larian Studios\Baldur's Gate 3\Mods\`, kopia wydania w `release\ArrowTrickster_v1.0.pak`. Potem włączyć mod w Mod Managerze. Nowa postać z kreatora (klasa „Sztukmistrz łuku”).

## Zawartość
Poziomy 1–20 według `docs/projekt_progresji.md` (wersja 4); szczegóły per poziom: `docs/AUDYT_DO_ZROBIENIA.md` pkt 1, różnice względem starej klasy: `docs/PORÓWNANIE_v1.0.md`.

## Stan sprawdzenia
- `check_mod` PASS, testy offline (atrapa BG3SE): static 750/0, state 488/1 (manekin tylko w grze), symulacja 19/19; szczegóły w `docs/STAN_PROJEKTU.md`.
- Testy `live`/`combo` z manekinami gotowe (`!at_test live`, `!at_test combo`), jeszcze nieuruchomione w grze.
- **Bez testu w grze.** Lista rzeczy do sprawdzenia w grze i interpretacji do decyzji autora: `docs/AUDYT_DO_ZROBIENIA.md`.

## Diagnostyka w grze (konsola SE)
`!at_test static|state`, `!at_sync` (zgodność z progresją, bez zmian w postaci), `!at_turn`, `!at_quick`, `!at_show`, `!at_tempo`, `!at_moc`, `!at_ace`, `!at_shield`, `!at_split`, `!at_deto`, `!at_sentinel`, `!at_tele`, `!at_bow`, `!at_audience`, `!at_watch`. Logi: `Script Extender\AT_ScriptLog.txt`, raport testów `AT_TestReport.json`.
