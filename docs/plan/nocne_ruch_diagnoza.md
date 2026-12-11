# Diagnoza: za mało ruchu (postać AT, poz. 20), 2026-12-11

> **DECYZJA AUTORA (2026-12-11), nadrzędna:** „kara ruchu z Gwoździa nie ma zabierać maksymalnego; postać ma 9 m/9 m, po użyciu Gwoździa ma mieć 6 m/9 m”. Gwóźdź programu (I/II/III) kosztuje tylko 3 m bieżącego ruchu (`COST_AIMED_MOVEMENT`) i nie nakłada już `AT_AIMED_ROOTED` ani `AT_AIMED_SLOWED` (statusy zostały jako puste wpisy zgodności z save'ami, zdejmowane po wczytaniu w `Mechanics/AimedReset.lua`; klucz `AIMED_SLOW_PERCENT` usunięty). Warianty (b) i (b2) poniżej są nieaktualne (H1 przestaje mieć znaczenie: nie ma statusu ruchu w turze strzelca); wariant (a) pasywki +3 m pozostaje do decyzji.


Autor (polecenie z 02:40): „5 m bazowego ruchu to za mało; jeśli to wina klasy, co najmniej 7 albo 9 m”. Do tego: po resecie Gwoździa zabrakło ruchu. Analiza: agent Opus (tylko odczyt), zapis i weryfikacja: główna sesja.

## Skąd postać ma ruch (vanilla)
- Ruch gracza daje rasa na poziomie 1 (Shared `Progressions/Progressions.lsx`):
  - 9 m: Human `:1411`, elfy wysokie i drowy, tieflingi, Githyanki, postacie pochodzenia;
  - 10,5 m: elfy leśne;
  - 7,5 m: krasnoludy, gnomy, niziołki (`:1567`, `:1596`, `:1605`, `:1687`, `:1732`, `:1741`).
- Obciążenie (`ENCUMBERED_LIGHT`, Shared `Status_BOOST.txt:369-378`) mnoży zużycie ruchu ×1,5. Przy 7,5 m daje to dokładnie 5 m.

## Co w modzie dotyka ruchu
- Żadna pasywka ani progresja klasy nie zmniejsza ruchu na stałe.
- Działają tymczasowo:
  - `AT_AIMED_ROOTED` (Gwóźdź I/II): `ActionResourceBlock(Movement)`, `TickType "StartTurn"` (`tools/stats_src/Status_BOOST.txt:524-533`);
  - `AT_AIMED_SLOWED` (Gwóźdź III): −50% ruchu, `TickType "StartTurn"` (`:535-544`);
  - koszt każdego Gwoździa: 3 m ruchu (`COST_AIMED_MOVEMENT`).

## Najbardziej prawdopodobna przyczyna (H1)
- Kolejność w logu: `AT_AIMED_SLOWED` znika ok. 170 ms **po** starcie następnej tury postaci (`AT_ScriptLog.txt` ok. :1956–1965).
- Silnik odnawia ruch na starcie tury, a mnożnik −50% jest wtedy jeszcze aktywny.
- Skutek: po turze z Gwoździem III następna tura zaczyna się z połową ruchu: 4,5 m przy rasie 9 m, 3,75 m przy rasie 7,5 m.
- To tłumaczy też, czemu po resecie zabrakło ruchu: 4,5 − 3 = 1,5 m, a drugi Gwóźdź potrzebuje 3 m.
- H1 trzeba potwierdzić w grze (VERIFY).

Inne możliwe przyczyny:
- **H2:** autor patrzył po zapłaceniu 3 m za Gwóźdź.
- **H3:** mała rasa i Obciążenie (7,5 m przy zużyciu ×1,5 daje 5 m); wtedy to nie wina klasy.

**Test w grze (5 min):**
1. Sprawdź na karcie postaci rasę, szybkość ruchu i to, czy postać ma ikonę Obciążenia.
2. Zanotuj ruch na starcie tury po turze **bez** Gwoździa.
3. Zanotuj ruch na starcie tury po turze **z** Gwoździem III.

Jeśli w kroku 3 ruch jest mniejszy niż w kroku 2, przyczyną jest H1.

## Warianty i rekomendacja
- **(b) Wdrożona na gałęzi `nocne/rekomendacje`:** `AT_AIMED_SLOWED` i `AT_AIMED_ROOTED` działają tylko do końca tury strzelca (`TickType "EndTurn"`).
  - Wzorce w vanilli: DASH (Shared `Status_BOOST.txt:1165-1176`) i HAMSTRING (`:1590-1601`).
  - Następna tura ma pełny ruch rasy, czyli ≥ 7,5 m.
  - Opisy „do następnej tury” zmieniają się na „do końca tury”.
- **(b2)** Koszt ruchu Gwoździa (3 m) obniżony do 0 albo 1,5 m. Nie wdrożono; decyzja autora.
- **(a) Pasywka +3 m:** do wdrożenia, jeśli po (b) ruch nadal jest za mały.
  - (a1) Vanillowy `FastMovement` 1:1 (Shared `Passive.txt:2056-2065`).
  - (a2) Własna „Lekki krok” na poz. 2 (wzór: `Mobile_PassiveBonuses`, Shared `Passive.txt:2242-2248`).
  - Nie wdrożono.
- **(c)** Jeśli winna jest rasa albo Obciążenie: bez zmian w klasie.
