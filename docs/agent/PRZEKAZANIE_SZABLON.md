# Szablon przekazania pracy nowemu agentowi

Dla autora: skopiuj blok niżej do nowej sesji, uzupełnij miejsca w `< >` i statusy. Wystarczą same identyfikatory zadań z `docs/agent/PLAN_I_POSTEP.md` (np. `E3.3`). Jeśli nic nie zmieniło się od ostatniego wpisu w dzienniku planu, sekcję statusów możesz pominąć.

---

```text
Przejmujesz pracę nad modem Arrow Trickster (BG3). Repo: PiotrKarys/ArrowTrickster, gałąź: <nazwa gałęzi>.
Środowisko: <Windows, katalog C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_main | chmura Claude Code>.

Zanim cokolwiek zmienisz:
1. Przeczytaj CLAUDE.md, potem docs/agent/README.md i wykonaj procedurę przejęcia (START_AGENTA, PLAN_I_POSTEP, SLOWNIK_NAZW).
2. Przenieś moje statusy niżej do docs/agent/PLAN_I_POSTEP.md (tabele + wpis w dzienniku).
3. Uruchom kontrole (check_mod, offline static/state) i porównaj z planem.
4. Napisz mi krótko: co uważasz za zrobione, co następne, pytania. Kod dopiero po moim potwierdzeniu.

Statusy od ostatniego wpisu w dzienniku:
- zrobione: <np. E2.1 (build 14:20), E2.2 (static 1150/0), E3.3>
- nie działa: <np. E3.5 — po ataku okazyjnym brak +1 Tricka; logi w AT_ScriptLog.txt>
- nie zrobione / pominięte: <np. E3.8>
- wstrzymane / zmiana planu: <np. E5 przesuwamy po wydaniu>
- nowe decyzje: <np. E4.2: tak, ujednolicamy nazwy w dokumentach do nazw z gry>

Następne zadanie: <np. E4.1 — zebrać uwagi z E3 i przygotować warianty poprawek | „zaproponuj”>

Zasady bez zmian: decyzje podejmuję ja (pomysł ≠ decyzja), staty tylko w tools/stats_src, commit i push tylko na moje polecenie, most i manekiny tylko po mojej zgodzie w czacie.
```

---

## Krótsza wersja (gdy agent zna już projekt z tej samej sesji)

```text
Kontynuuj wg docs/agent/PLAN_I_POSTEP.md. Statusy: <ID: status, ...>. Następne: <ID>. Zaktualizuj plan i dziennik.
```
