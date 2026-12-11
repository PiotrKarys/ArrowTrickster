# Pomysły na później

Luźne pomysły autora odłożone na przyszłość. To **nie są decyzje**: przed wdrożeniem każdy pomysł wymaga wariantów i decyzji autora (`decyzje_i_zmiany.md`). Nowe pomysły dopisuj na końcu.

## 2026-12-11: Detonator jako Sneak Attack (pomysł na pasywkę)
- **Pomysł:** cios Detonatora korzysta z bonusów do Sneak Attacka w walce wręcz (synergia z przedmiotami, które go wzmacniają).
- **Stan:** odłożone. Przedmiot autora z napisem „Assassinate” pochodzi z moda, więc w tej wersji pomijamy.
- **Ustalenia techniczne:**
  - Bonusy przedmiotów działają tylko na konkretne skille: `SpellId('Target_SneakAttack')`, `Projectile_SneakAttack`, `Interrupt_SneakAttack`. Przykład z vanilli: `MAG_ForcefulSneakAttack_Passive`, +1k4 mocy, w `MAG_Stalker_Gloves` (GustavDev `Passive.txt:3542`, `Armor.txt:2564`).
  - Cios Detonatora to osobny skill `AT_Detonator_Strike`, więc gra nie uzna go za Sneak Attack.
  - `Assassinate_*` to pasywki podklasy Łotrzyk Zabójca (Shared `Passive.txt:397-413`); żaden przedmiot z vanilli ich nie daje.
- **Warianty na przyszłość:**
  - **A:** pasywka lub cios Detonatora dolicza bonusy znanych pasywek przedmiotów (warunek `HasPassive(...)`). Same dane, lista przedmiotów wpisywana ręcznie.
  - **B:** Lua odpala vanillowy `Target_SneakAttack` jako cios. Działa ze wszystkim, co wzmacnia Sneak Attack, ale wymaga poziomów Łotrzyka, ładunku i ułatwienia.
  - **C:** cios dolicza kości Sneak Attacka przy poziomach Łotrzyka. Duża zmiana balansu, a przedmioty i tak nie zadziałają.

## 2026-12-11: pomysły autora z testów w grze
- **Wyparowanie mało użyteczne** (reakcja na odskoku + niewidzialność). Pomysły autora: niewidzialności nie da się zdjąć w trakcie albo reakcja nie zadaje obrażeń. Rekomendacja nocna: `docs/plan/nocne_decyzje_do_przegladu.md`.
- **Narastająca kara celności za powtarzanie tego samego skilla.** Autor przy utrudnieniu ma stale 90–95% trafienia. Pomysł: każde kolejne użycie tego samego skilla w turze obniża szansę trafienia. Rekomendacja nocna: `docs/plan/nocne_decyzje_do_przegladu.md`.
- **Narzędzia testowe:** wymuszone pudło (test Asa w rękawie) i wywołanie ataku okazyjnego postaci gracza. Nie zmieniają rozgrywki, więc mogą wejść bez decyzji.
