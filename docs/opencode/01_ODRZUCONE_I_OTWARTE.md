# Odrzucone, otwarte i VERIFY (stan `89c5915`)

Elementy odrzucone **nie wracają bez wyraźnej decyzji autora**. Szczegóły i daty: `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`.

## Odrzucone (nadal obowiązuje)
- **Skille i warianty:** Glyph of Ominous Hex (w każdej formie, też odblokowanie za wydane Triki); Trick Shot (okienko i przełącznik); Detonator/Prestiż jako szarża (`Spell_Rush`); opcja „debuffy nie schodzą”; Overdraw; Switcheroo; strzał za akcję dodatkową na poz. 5; przeginki ze wspólnej puli; rangi Szybkich sztuczek; Odpowiedź ogniem; przełącznik obrony; krytyk Salwy; przeskok Echa.
- **Strzał teleportujący (O64, 2026-12-03):** usunięty w całości (`AT_Teleporting`, `Mechanics/Teleporting.lua`, `at_tele`, lista poz. 3). Wpis dotyczy usunięcia w v2.1: kod starej klasy nie jest używany, ale **nie jest to twardy zakaz na przyszłość** — kierunki rozwoju niżej.
- **Debuffy:** pary debuffów Rozdania; wybór wariantu w Przebiciu (jest losowy lekki); unieruchomienie jako ciężki debuff i z Strażnika; ignorowanie odporności fizycznych.
- **Rytm/Showman:** przenoszenie między turami; skalowanie z Zr (jest Cha).
- **Build/obrona:** średni pancerz (A10); Wielki finał 0/0/0/1/2/4/8 (jest 0/0/0/1/4/8).
- **Z Death Archera:** Umbral Shot, Twilight Scare, Greater Darkness, Ominous Shroud, Minor Illusion, Speak with Dead, Disguise, skille miecza, przełączniki pochwy i postawy. **Ze Spelleye (Duskblade):** Spell Power, Arcane Volley/Impairment/Ammunition/Accuracy. Także Decoy Shot, Pass the Trick, Dodge, Quick Draw, podwójne ręczne kusze, losowanie „1 z 3” przy AoE.
- **Technika:** `RestoreResource(SELF,…)`; format `.loca`; wybór łuku przez `SelectEquipment`; słuchacze „wydano Trick” przez `OnActionResourcesChanged`/`OnInterruptUsed`; logika L3 w danych (zastąpiona Lua); `MinimumRollResult` z typem ataku (podejrzany o crash).

## Uchylone wpisy starego rejestru (kod `89c5915` wygrywa)
- **Feat na 16 (dawne O55 i #27):** w 2026-12-01 (klasa BV2) feat na 16 odrzucono, bo razem z Rozpędem dawał skok mocy. Plan od zera usunął Rozpęd i przywrócił feat. **Kod:** `AllowImprovement=true` na 4/8/12/16 (`Public/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/Progressions/Progressions.lsx:50,88,128,164`), zgodnie z `Arrow_Trickster_koncept_v6.md:75`.
- **Teleport z Lua w Prestiżu (dawne #3, O51):** od 2026-12-05 Prestiż teleportuje z Lua na wolny punkt obok celu (`AT_DETO_NOAOO`).
- **Rangi Tempa, Strażnika i Detonatora, Echo, `AT_ExtraAction`, Longbow ×2, puste wpisy DEPRECATED, „ikony jak w vanilli”:** dotyczyły starej klasy; dziś Tempo i Strażnik bez rang, krótki łuk ×2, bez DEPRECATED, ikony kartowe.

## Otwarte pytania autora
- **Balans po playteście:** obrażenia bazowe i typy obrażeń skilli (zwłaszcza Prestiżu bez debuffów), wartości debuffów, sumowanie premii do trafienia (Rytm, ułatwienie z Asa), nazwa pasywki „Moc”, balans multiclass. Podklasy odłożone.
- **Rozstrzygnięte 2026-12-10 (autor: zostaje) — Owacja na stojąco (drabinka) za 4. zdolność bez Showmana** (`Mechanics/Ladder.lua:3-4` „DO AUDYTU”; ścieżki Lua względem `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/`). Stan kodu `89c5915`:
  - Licznik ciągu (`show`, `chain`) liczy każda postać AT, niezależnie od pasywki `AT_Showman`: `TurnCounter.OnUse` jest wołane dla każdego `UsingSpell` (`Mechanics/TurnCounter.lua:555`), a przy 4. różnej zdolności ustawia `pending4` (`:174-175`, `SHOW_FINALE = 4` w `:34`).
  - Po `CastedSpell` tej zdolności (`:614`) `Ladder.lua:55-56` woła źródło `show4`. Bramka to wyłącznie pasywka `AT_Ladder` i własna tura (`TurnCounter.lua:236-237`). `AT_Ladder` dostaje każda postać na poz. 8 (`Public/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/Progressions/Progressions.lsx:92`), także po wyborze Tempa.
  - **Efekt w grze, nie tylko licznik:** kolejny szczebel drabinki (akcja → akcja dodatkowa → Trick, każde źródło raz na turę; `TurnCounter.lua:32,238-248`) jako status `AT_LADDER_ACTION`/`_BONUS`/`_TRICK` (`Ladder.lua:36`). Status ma `OnApplyFunctors RestoreResource(ActionPoint|BonusActionPoint|AT_Tricks…)` (`tools/stats_src/Status_BOOST.txt:1145-1170`), napis i wpis w dzienniku walki. Zwrot akcji przepada, jeśli akcja nie była wydana (`Ladder.lua:9`).
  - **Bez Showmana nie ma:** premii z Cha, statusów Rytmu (`Mechanics/Showman.lua:33`) ani aury sojuszników `AT_SHOW_FINALE` (`Showman.lua:122-123`). Sojusznicy nic nie dostają. Mod nie wywołuje przerwania ani końca tury.
  - Brak okna łaski: jeśli tura skończy się przed `CastedSpell`, `TurnEnded` zeruje `pending4` (`TurnCounter.lua:77,132-135,473-478`) i zwrot przepada (obserwacja D123 z 2026-11-30, decyzja autora: bez poprawki).
  - Decyzja autora 2026-12-10: gracz z Tempem (bez Showmana) **dostaje** zwrot drabinki za 4. różną zdolność; bez zmian w kodzie. Komentarz „DO AUDYTU” w `Ladder.lua:3-4` jest nieaktualny (do usunięcia przy najbliższej zmianie Lua).

## Rozstrzygnięte w kodzie, do sprawdzenia w grze
- **Atak okazyjny w turze wroga — rozstrzygnięty w kodzie, brak testu w grze.** Decyzja 2026-12-05: liczy się jak zwykły atak (+1 Trick raz na rundę, zeruje Rytm) i **nie blokuje** odzysku Tempa. Kod: `M.CountsAttack(inTurn)` = tylko we własnej turze, znacznik `AT_TEMPO_ATTACKED` poza turą zdejmowany od razu (`Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/Mechanics/Tempo.lua:9-11,93,359-369`). Otwarte: sprawdzić ręcznie w grze (manekiny zamrożone nie wywołują ataku okazyjnego), czy hak danych daje `AT_BASIC_HIT` przy ataku okazyjnym (`-- VERIFY` w `Tempo.lua`).

## VERIFY w grze (na świeżym buildzie)
1. Obrażenia i typ obrażeń broni: Rozdanie, Gwóźdź programu, 1. cel Serii, Przebicie, 1. strzała Deszczu sztuczek, cios Prestiżu.
2. Statusowe strzały 2/3 Deszczu i skoki Serii (stałe makra; nie zakładamy, że `OnApplyFunctors` może użyć `MainRangedWeapon`).
3. Cooldown Przetasowania raz na turę.
4. Prestiż: cios bez zapasu czasu i bez ataku okazyjnego (teleport z Lua).
5. Kontener skilla bez `IsAttack` (próba R5).
6. `L2.VOLLEY3.SHOTS/DOTS` pada tylko w pełnym przebiegu `live` (osobno 3/0).
7. As w rękawie przy zabójstwie (wymuszone pudło `AC(100)` nie działa).
8. Przerwanie Strażnika: czy `Counterspell()` na `OnSpellCast` anuluje atak bronią.
9. Po weryfikacji: aktualizacja `tools/balance_v6.py` i `docs/BALANS_v6.md`.
10. Seria: silnik nie wybiera martwego celu skoku (`ExtraProjectileTargetConditions` z `not Dead()` w `AT_Split_Base`, 2026-12-10).
11. Seria: skok na cel zabity w trakcie łańcucha bez obrażeń i Mocy (`Osi.IsDead`, `Mechanics/Splitting.lua`, P4).

Testy z manekinami (`at_spawn`, `at_test` state/live/combo/all) tylko z `--safe` i po potwierdzeniu autora w czacie. Próby `AT_Probe_*` nigdy w progresji ani na listach.

## Kierunki długofalowe (poza stanem `89c5915`)
Źródło: `docs/archiwum/plany/decyzje_update_8.12.md` (szkic koncepcyjny; nie jest stanem kodu ani specyfikacją do wdrożenia).
- **Broń karciarza:** docelowo rzut kartami zamiast łuku, krótszy zasięg; wymaga Blendera (model, tekstury, animacje) (`:19-29`, `:378-390`). Nie wdrażać teraz, ale nie projektować mechanik tak, jakby klasa miała na zawsze zostać łucznikiem.
- **Teleport (kierunek powrotu):** sojusznik bez rzutu obronnego; wróg po rzucie obronnym; tylko bezpieczny grunt (bez zrzucania w przepaść); wskrzeszenie i teleport sojusznika; bazowo raz na walkę, skalowanie z poziomem i liczbą celów (`:33-60`). Do sprawdzenia: wybór bezpiecznego punktu, przeszkody, brak miejsca, a także połączenie wskrzeszenia z teleportem.
- **Testy przeżywalności:** postać 150 HP + amulet Kondycji 23 + aktualne źródła temp HP; nie oceniać na standardowej postaci; porównać 6 vs 7 HP/poziom (`:255-265`).
- **Zasada pracy agenta:** analiza zależności → plan → wdrożenie; nie zmieniać mechanik bez wskazania wpływu na inne systemy, nie wprowadzać wielu dużych zmian naraz bez testów pośrednich; szacunki odróżniać od testów (`:392-403`).
