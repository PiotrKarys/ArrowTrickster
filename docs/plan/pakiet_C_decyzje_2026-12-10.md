# Pakiet C: decyzje autora (2026-12-10)

Do wdrożenia po testach z sesji „optimiizing” i commicie `port/p4-p11`. Przy wdrożeniu przenieść do `decyzje_i_zmiany.md`.

## 1. Tarcza i Podniesienie kurtyny
- **Tarcza trików:** bez zmian. `max(1, Zr+Cha)` PW za wydany Trik; limit **3 × poziom** liczony od PW nadanych w walce (zbite PW nie wracają do puli).
- **Kurtyna:** aktywna zdolność (Shout na siebie), koszt **2 Triki**, bez akcji, **raz na walkę**. Daje **2 × poziom** tymczasowego PW.
  - PW Kurtyny są osobne: nie zużywają limitu Tarczy i nie są przez niego ograniczane; dodają się do bieżących PW.
  - 2 Triki kosztu dają normalnie Tarczę (z limitu Tarczy), jak każde wydanie.
  - Usunąć: automatyczną Kurtynę na start walki (`CURTAIN_START_TRICKS`) i podniesienie limitu do 4 × poziom (`CURTAIN_CAP_PER_LEVEL`).
  - Nowy klucz `balans.json`: `CURTAIN_ACTIVE_PER_LEVEL = 2`.
  - Pozyskanie bez zmian: wybór B (poz. 3/9/13); pasywka `AT_Curtain` daje zdolność.
- Technika: `Shield.lua` dopisuje PW Kurtyny ścieżką zapisu Tarczy, poza licznikiem `granted`; sprzątanie po walce obejmuje PW Kurtyny. VERIFY: status-zdarzenie Kurtyny dochodzi do Lua. Testy: limit nie odnawia się po zbiciu, Kurtyna nie zużywa limitu, Triki dobijają resztę limitu po Kurtynie.

## 2. Teleportujący strzał: wariant C
Kierunek z `docs/archiwum/plany/decyzje_update_8.12.md:33-60`: rzut obronny wroga, teleport z Lua na zwalidowany punkt (wzór `Detonator.TeleportTo`), sojusznik bez rzutu, wskrzeszenie z teleportem; poziom 9; nowe UUID efektów (stare `AT_Mark_*`/`AT_Door_*` zakazane). Przed kodem: próby techniczne (rzut przed teleportem, bezpieczny grunt/przepaść, wskrzeszenie) i szczegóły (koszt, cooldown, zasięg, ST) do decyzji autora.
- **Doprecyzowanie autora:** jak najwięcej działających elementów z BV2 (`ArrowTrickster_old`, `Spell_Teleportation.txt:9-41`: typ, celowanie, zasięgi, animacja, dźwięki, efekty jako wzorzec z nowymi UUID). **Jeśli rzutu obronnego wroga nie da się zrobić, przeniesienie wroga usuwamy** (zostaje sojusznik i wskrzeszenie).
- Ikona: `AT_Icon_Teleporting` (karta-drzwi) w stashu z ikonami.
- **Decyzje autora (parametry, 2026-12-10):** przyjęte rekomendacje z `docs/plan/pakiet3_teleport_projekt.md` §5 (akcja + 2 Triki, raz na walkę, cel w zasięgu broni, przeniesienie sojusznika 15 m / wroga 9 m / wskrzeszonego 9 m, rzut wroga na Charyzmę ST 8 + biegłość + Cha, przy zdanym rzucie limit i Triki przepadają, bez obrażeń i leczenia), z tymi zmianami:
  - **Jeden skill bez wariantów** (bez kontenera, bez osobnych spelli Ally/Enemy/Revive) i **bez kroków** (bez drugiego spella do wskazania punktu). Działanie zależy od celu: **wróg** → rzut obronny i przeniesienie; **żywy sojusznik** → przeniesienie; **martwy sojusznik** → wskrzeszenie i przeniesienie.
  - **Rozmiar:** tylko do rozmiaru zwykłego człowieka (Średni i mniejsze); Duży i większy (np. obserwator) nie jest przenoszony.
  - **Bez skalowania** (bez 2 użyć na 13).
  - **Zasięg przeniesienia wspólny: 12 m** dla wroga, sojusznika i wskrzeszonego.
  - **Rzut wroga:** próby w kolejności A (flagi Abort*), B (IgnoreTeleport + Lua), C (teleport i cofnięcie z Lua po zdanym rzucie, utrata statusów dopuszczalna). **C dopuszczalny jako ostatnia deska ratunku** (autor); dopiero gdy wszystkie zawiodą, przeniesienie wroga wypada.
  - Jeśli w jednym spellu nie da się zrobić rzutu obronnego wroga przed przeniesieniem (U6/U7), przeniesienie wroga usuwamy (decyzja wcześniejsza).

## 3. Owacja na stojąco: wariant C
Tura kończy się z 0 Trików i padł co najmniej 1 szczebel drabinki → na początku następnej tury +1 Trik (`TRICKS_LADDER_REFUND`), ale tylko gdy Tempo nie wypłaciło premii za 0 Trików (brak `AT_Tempo` albo Tempo zablokowane atakiem). Bez kumulacji. Stan końca tury zapisuje `TurnCounter` (handler TurnEnded). Scenariusz offline przed wdrożeniem.

## 3a. Porażenie: koszt (pakiet nowych efektów)
Skille nakładające Porażenie (wariant Rozdania, wariant Deszczu sztuczek) mają **większy koszt w Trikach niż pozostałe warianty**, bo upuszczenie broni jest mocne. Propozycja: +1 Trik względem pozostałych wariantów (wartość w `balans.json`); ostateczna liczba po modelu balansu.

## 4. HP
`HP_PER_LEVEL` zostaje **5** (`HP_BASE` 8). Ujednolicić dokumenty planu, które podają „docelowo 7” (`.opencode/plan/raport_gotowosci.md`, `13_plan_i_podzial.md:691`).
