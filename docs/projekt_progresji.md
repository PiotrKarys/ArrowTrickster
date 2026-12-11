# Progresja 1–20 — wersja 6 (aktualna)

Tabela poziomów zgodna z danymi: `Public/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/Progressions/Progressions.lsx` (wygenerowany odpowiednik dla Lua: `Core/ProgressionData.lua`). Nazwy jak w grze (PL), w nawiasie ID; pełna mapa nazw: [koncept](../Arrow_Trickster_koncept_v6.md#mapa-nazw). Decyzje, z których wynika ten układ (v6 z 2026-12-04 i późniejsze): [`decyzje_i_zmiany.md`](../decyzje_i_zmiany.md). Wersje 1–5: historia Git i `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`.

| Poz. | Zdolności (pasek) | Cechy pasywne | Wybory | Triki | Atut (feat) |
|---:|---|---|---|---|---|
| 1 | Rozdanie (`AT_Lacerating`) | Trik z ataku, Pula trików, Oddech (krótki odpoczynek), Atut (`AT_Moc`), As w rękawie, Odskok | 4 umiejętności, premia cech (tylko single-class) | +`TRICKS_PER_LEVEL` | — |
| 2 | Deszcz sztuczek (`AT_Volley`), Mignięcie (`AT_UmbralStep`) | — | — | — | — |
| 3 | — | Mistrz ceremonii (`AT_ShieldOfTricks`) | Styl występu: Tempo / Rytm; Numer sceniczny: Oklaski (odblokowują Podniesienie kurtyny) / Bis (odblokowuje Ukłon) | — | — |
| 4 | Seria (`AT_Split`) | Szybkie sztuczki (pasywka, bez przełącznika) | — | +`TRICKS_PER_LEVEL` | ✓ |
| 5 | Gwóźdź programu, Przetasowanie (przez Mistrzostwo) | Mistrzostwo trików I | — | — | — |
| 6 | — | Szybkie dłonie (`FastHands`, vanilla Złodzieja, 1:1; druga akcja dodatkowa) | — | — | — |
| 7 | rangi II obu zdolności | Mistrzostwo trików II (zastępuje I), Zgaszone światło (`AT_ShadowArcher`) | — | — | — |
| 8 | Przebicie (`AT_Piercing_I`) | Owacja na stojąco (`AT_Ladder`) | — | +`TRICKS_PER_LEVEL` | ✓ |
| 9 | Teleportujący strzał (`AT_Teleporting`) | — | Styl występu (druga opcja); Numer sceniczny (druga opcja) | — | — |
| 10 | Prestiż (`AT_Detonator`) | Odwrócenie uwagi (`AT_Sentinel`, przechwycenie) | — | — | — |
| 11 | rangi III obu zdolności | Mistrzostwo trików III (zastępuje II) | — | — | — |
| 12 | — | Sokole oko (`AT_FabledHuntress`) | — | +`TRICKS_PER_LEVEL` | ✓ |
| 13 | — | — | — | — | — |
| 14 | — | Wyparowanie (`AT_VanishingArcher`, reakcja) | — | — | — |
| 15 | — | — | — | — | — |
| 16 | — | — | — | +`TRICKS_PER_LEVEL` | ✓ |
| 17 | — | Podwinięte rękawy (`AT_LastTrick`) | — | — | — |
| 18 | — | Wielki pokaz (`AT_GrandShow`) | — | — | — |
| 19 | — | — (bez nowej cechy) | — | — | — |
| 20 | Wielki finał (`AT_GrandFinale`) | — | — | — | — |

- `TRICKS_PER_LEVEL` (3) z `tools/balans.json`; premia `AT_TricksPool` za sumę modyfikatorów Zr+Cha dochodzi niezależnie.
- Multiclass: wiersz poziomu 1 z tymi samymi pasywkami, Rozdaniem i przyrostem Trików, 1 umiejętność, bez premii cech i części biegłości.
- Rangi mają tylko Gwóźdź programu i Przetasowanie (przez Mistrzostwo trików 5/7/11: `UnlockSpell` rangi, `PassivesRemoved` poprzedniej). Pozostałe zdolności bez rang.
- Poziomy 13–20 wymagają moda UnlockLevelCurve.
- Wielki finał (20, wariant B, autor 2026-12-11): do końca tury `FINALE_FREE_USES` (3) kolejne zdolności z Szybkich sztuczek nie zużywają akcji ani dopłaty w Trickach, także przy wolnej akcji; potem `FINALE_COSTS` (1/4/8) w zwykłym trybie Szybkich sztuczek (akcja zużyta).
