---
description: Recenzja bieżących zmian w projekcie
agent: plan
---

Zrecenzuj zmiany w projekcie Arrow Trickster.

1. Pokaż `git status` i `git diff --stat`.
2. Dla każdego zmienionego pliku sprawdź:
   - Czy zmiany są zgodne z `AGENTS.md` i `docs/opencode/01_DECYZJE.md`?
   - Czy prefiks `AT_` jest zachowany?
   - Czy nie ma kolizji z vanilli ani innymi modami?
   - Czy pliki Lua mają `-- OWNS:` i wykrywacz w `check_mod.py`?
   - Czy staty są w `tools/stats_src/` (nie w `Public/…/Stats`)?
   - Czy UUID nowych obiektów są w `uuid_registry.md`?
3. Wypisz problemy w kolejności ważności, z plikiem i linią.
4. Nie edytuj plików — tylko zgłaszaj wnioski.
