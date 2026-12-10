---
description: Zrób commit zmian w repo Arrow Trickster
agent: build
---

Zrób commit wszystkich istotnych zmian w repo `PiotrKarys/ArrowTrickster` na bieżącej gałęzi (`git branch --show-current`).

1. Sprawdź `git status` i `git diff --stat`.
2. Dodaj zmiany: `git add -A`, potem `git restore --staged` dla `Mods/*/ScriptExtender/Lua/Core/BuildInfo.lua`, jeśli commit nie dotyczy buildu (plik zmienia każdy build). `.pak`, `.loca` i wygenerowane DDS są w `.gitignore`.
3. Zrób commit z wiadomością w formacie: `<obszar>: <co zmienione>`.
   - Obszary: `dane`, `lua`, `testy`, `stats`, `ikony`, `loca`, `tools`, `docs`, `config`, `balans`.
   - Przykład: `lua: dodano Mechanika/Tempo.lua z naprawą wykrywania ataku`.
4. Nie pushuj bez wyraźnej zgody autora.
5. Pokaż wynik `git log --oneline -3` po commitcie.

Jeśli użytkownik poda obszar lub opis, użyj go we wiadomości commit.
