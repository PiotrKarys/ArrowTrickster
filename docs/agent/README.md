# docs/agent — wszystko dla agenta przejmującego pracę

Ten folder pozwala nowemu agentowi (Claude Code, OpenCode, inny model) przejąć projekt bez wcześniejszego kontekstu, np. po wyczerpaniu limitu w poprzedniej sesji. Nie zastępuje dokumentów projektu: wskazuje kolejność czytania i trzyma aktualny plan pracy.

| Plik | Do czego |
|---|---|
| [`START_AGENTA.md`](./START_AGENTA.md) | wprowadzenie: projekt, sposób pracy z autorem, mapa repo, komendy (Windows i chmura), przepisy na typowe zmiany, pułapki, znane rozbieżności |
| [`PLAN_I_POSTEP.md`](./PLAN_I_POSTEP.md) | **co jest teraz robione**: etapy E0–E6 ze statusami, zależności, dziennik przekazań |
| [`SLOWNIK_NAZW.md`](./SLOWNIK_NAZW.md) | nazwy zdolności: kod ↔ gra PL ↔ gra EN ↔ nazwy robocze |
| [`PRZEKAZANIE_SZABLON.md`](./PRZEKAZANIE_SZABLON.md) | gotowy tekst dla autora do wklejenia nowemu agentowi |

## Procedura przejęcia (dla nowego agenta)

1. Przeczytaj `CLAUDE.md` (korzeń repo), potem `START_AGENTA.md`, `PLAN_I_POSTEP.md` i `SLOWNIK_NAZW.md`. Dokumenty projektu czytaj w kolejności z `START_AGENTA.md` pkt 2.
2. Sprawdź repo: `git status`, `git log --oneline -10`. Porównaj z ostatnim wpisem dziennika w `PLAN_I_POSTEP.md` — commity nowsze niż ten wpis to praca, której plan jeszcze nie zna; przejrzyj ich diff.
3. Uruchom kontrolę (pkt 5 `START_AGENTA.md`): `gen_registry --check`, `check_mod`, offline `static` i `state`. Porównaj liczby z sekcją 2 planu.
4. Wiadomość autora o statusach („E3.3 zrobione”, „E3.5 nie działa: …”) przenieś do tabel w `PLAN_I_POSTEP.md` **przed** dalszą pracą, z datą w dzienniku.
5. Napisz autorowi krótkie podsumowanie: co widzisz jako zrobione, co następne (wg zależności w sekcji 4 planu), pytania. **Nie zaczynaj zmian w kodzie bez jego potwierdzenia**, jeśli następny krok nie jest jednoznaczny.
6. Po każdym kroku: status w tabeli + wpis w dzienniku. Commit tylko na polecenie autora.
