---
description: Kondensuje kolejną porcję dziennika decyzje_i_zmiany.md
agent: archiwista
subagent: true
---

Przeczytaj następną porcję pliku `decyzje_i_zmiany.md` (od ostatniej przetworzonej sekcji, po datach/nagłówkach `## RRRR-MM-DD:`) i zwróć wyciąg faktów w formacie archiwisty:

## DECYZJE (wiążące)
## ODRZUCONE (z powodem)
## BŁĘDY / OTWARTE
## NOWE POJĘCIA / UUID / PREFIXY

Następnie wynik zostanie dopisany do `docs/opencode/01_DECYZJE.md`, `02_ODRZUCONE.md`, `03_BACKLOG.md` i `04_SLOWNIK.md` przez główną sesję.

Jeśli to pierwsza porcja, zacznij od najstarszej sekcji (2026-11-25). Jeśli nie — kontynuuj od miejsca, gdzie skończyła się poprzednia porcja (sprawdź `docs/opencode/00_STAN.md` lub ostatni wpis w `01_DECYZJE.md`).
