# Projekt progresji 1–20 — wersja 6 (aktualna)

Jedyna obowiązująca specyfikacja progresji. Wersje 1–5 i analiza D6 są w historii Git (commit `89c5915`) i w `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`. Układ poziomów (skille, cechy, featy 4/8/12/16) opisuje `Arrow_Trickster_koncept_v6.md` (sekcje 3–4); dane: `Public/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/Progressions/Progressions.lsx`.

## Wersja 6 (decyzje autora 2026-12-04, po audycie kodu)
Układ skilli z wersji 5 (bez rang; rangi tylko przez Mistrzostwo trików 5/7/11). Doprecyzowanie puli i obrażeń z 2026-12-06 opisano niżej. Szczegóły audytu: `docs/archiwum/audyty/AUDYT_2026-12-04.md`.

**Rzut triku (zasada ogólna):** tylko Rozdanie rzuca 2×k20 od 7 (z ułatwieniem). Każdy efekt dodatkowy (strzała Deszczu sztuczek, debuff Przebicia, przeniesienie na odbicie Serii) rzuca k20 od 10 bez ułatwienia (55%).

**Zmiany zasad:**
- **Przebicie (B2):** losowy debuff po oblanym rzucie na Siłę wchodzi przy k20 od 10 (wcześniej bez rzutu). Przewrócenie zawsze. Przewrócenie z tego samego strzału nie daje mu Atutu (C1).
- **Deszcz sztuczek (B3):** 2. i 3. strzała mają własny rzut na trafienie (k20 + Zręczność + biegłość przeciw KP celu, bez magii łuku). 20 = trafienie krytyczne (2k4), 1 = pudło. Pudło: bez obrażeń i bez rzutu triku. Efekty broni tylko na 1. strzale. Śmierć celu kończy jego serię (inne cele w obszarze dostają swoje strzały).
- **Seria / Rozszczepiony (B6):** odbicie przenosi debuff z 1. celu tylko przy k20 od 10 (wcześniej 2×k20 od 7).
- **Detonator + Bis (B1):** Bis **nie** dokłada tiku przy detonacji (wycofane ustalenie z wersji 5). Bis działa tylko przez kubek (+2 tury zamiast +1), co i tak podnosi tiki Detonatora (kości = poziom × tury).
- **Publiczność (C3):** zabójstwo ciosem Detonatora też się liczy: +3 triki (Detonator) i +1 trik (Publiczność, raz na rundę).
- **Znikający łucznik (A3):** w ukryciu i niewidzialności celowo nie pyta o przerwanie.

**Potwierdzone bez zmian (celowe, nie błąd):**
- Strażnik mroku: przechwycenie zdejmuje z atakującego **wszystkie** twoje debuffy, mimo konfliktu z Detonatorem (koszt przechwycenia). „Mój debuff” bez sprawdzania źródła, jak w całej klasie (B5).
- Ukłon nie obniża dopłaty kolejnych Mignięć (B4).
- **Pula Tricków (decyzja autora 2026-12-06):** przyrost `TRICKS_PER_LEVEL` na poziomach 1, 4, 8, 12 i 16 (plus premia `AT_TricksPool`); wartość `3` jest w `tools/balans.json`. Multiclass na poziomie 1 dostaje tę samą wartość.
- **Obrażenia broni (decyzja autora 2026-12-06):** Rozdanie, Gwóźdź programu, pierwszy cel Serii, Przebicie i pierwszy strzał Deszczu sztuczek korzystają z obrażeń i typu obrażeń broni. Gwóźdź programu nie dodaje Zręczności drugi raz. Statusowe strzały 2/3 Salwy i skoki Serii zachowują stałe kości; ich działanie w grze wymaga sprawdzenia.
- **Owacja na stojąco (drabinka, zatwierdzone 2026-12-02):** źródło „4. różny skill” liczy licznik tury niezależnie od pasywki Showman, więc działa też przy wyborze Tempa (`Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/Mechanics/Ladder.lua:3-4`, decyzja autora 2026-12-10: zostaje; komentarz „DO AUDYTU” w kodzie nieaktualny).
