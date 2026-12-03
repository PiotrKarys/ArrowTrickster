# Test P0: fundament + próba R5 (build 2026-12-02)

Cel: nowy mod wczytuje się w grze, most i runner działają, a próba R5 pokazuje, jak zrobić kontener skilla, którego klik **nie** wykonuje zwykłego ataku. Klasy jeszcze nie ma (wchodzi w P1), więc wystarczy dowolny save z dowolną postacią z łukiem.

Wynik każdego punktu: `OK` albo `FAIL` + screen/log. Piszesz w czacie np. `P0.3 OK`.

## 0. Przygotowanie
1. **Mod Manager:** włącz nowy **ArrowTrickster** (UUID `d0f0c3a9-…`); wpis starego AT (UUID `7c8468dd-…`, pak już przeniesiony do `ArrowTrickster_old\backup\`) usuń z listy, jeśli został. Duskblade jak zawsze.
2. Gra → dowolny save → postać z **łukiem** w slocie broni dystansowej.
3. Konsola SE: `!at_bridge on`. W czacie: „most włączony”. Jeśli stoisz w bezpiecznym miejscu (do testu z manekinem), dopisz: „stoję bezpiecznie na save'ie testowym”.

## 1. Agent przez most (bez Twojej pracy)
- **P0.1** `status` mostu → odpowiada.
- **P0.2** `at_test static` → FAIL 0 (offline: 13/0).
- **P0.3** `at_test state` (tylko po „stoję bezpiecznie”) → `ST.CORE.MODVARS` PASS, `ST.DUMMY.SPAWN` PASS (manekin powstaje i znika).
- **P0.4** `at_probe give` → 3 kontenery próbne na pasku (log `probe: nadane 3/3`).

## 2. Próba R5 (Ty, ok. 5 min)
Agent wyśle `at_spawn 1` (manekin wroga, walka). Na pasku są 3 nowe ikony:
- **A** = kontener jak w starej klasie (ikona Chromatic Orb),
- **B** = bez `IsAttack` (ikona Hail of Thorns),
- **C** = jak vanillowy Chromatic Orb (ikona Chromatic Orb Thunder).

Dla każdego (A, B, C), w swojej turze:
1. **Klik w samą ikonę kontenera i klik w manekina, bez wybierania wariantu.** Co się dzieje? Jedno z: (a) otwiera się lista wariantów / nic nie strzela, (b) postać strzela **zwykłym atakiem** (dziennik walki: atak bronią dystansową), (c) strzela wariantem (dziennik: „[PROBA] R5 A1” itd.).
2. **Wybór wariantu z listy** (np. „[PROBA] R5 B1”) i strzał: wariant działa, w dzienniku jego nazwa + 1 obrażenie od mocy.

Wynik w czacie, np. `A: b, wariant OK; B: a, wariant OK; C: a, wariant OK` (+ screen dziennika walki, jeśli coś niejasne). Akcje: po każdym strzale `!at_spawn 1` albo koniec tury, jak wygodnie.

## 3. Koniec
- Agent: `at_probe remove`, `at_spawn clear`.
- Wybrany wzorzec kontenera trafia do `CLAUDE.md` (pkt 6 checklisty) i do P1 (Rozdzierająca strzała, Salwa). Spelle próbne znikają z rejestru w następnym buildzie.
