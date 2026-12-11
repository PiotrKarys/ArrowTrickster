---
description: Zrób commit zmian w repo Arrow Trickster
agent: build
---

Commit tylko na wyraźne polecenie autora. Zrób commit wszystkich istotnych zmian w repo `PiotrKarys/ArrowTrickster` (bieżąca gałąź robocza; nie commituj na `main` bez polecenia autora).

1. Sprawdź `git status` i `git diff --stat`.
2. Złap wszystkie zmiany: `git add -A` (wyklucz `.pak`, `.loca`, wygenerowane DDS — są w `.gitignore`).
3. Zrób commit z wiadomością w formacie: `<obszar>: <co zmienione>`.
   - Obszary: `dane`, `lua`, `testy`, `stats`, `ikony`, `loca`, `tools`, `docs`, `config`.
   - Przykład: `lua: dodano Mechanika/Tempo.lua z naprawą wykrywania ataku`.
4. Nie pushuj bez wyraźnej zgody autora.
5. Pokaż wynik `git log --oneline -3` po commitcie.

Jeśli użytkownik poda obszar lub opis, użyj go we wiadomości commit.
