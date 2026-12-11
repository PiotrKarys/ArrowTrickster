# Odrzucone, otwarte i VERIFY (stan 2026-12-10)

Elementy odrzucone **nie wracają bez wyraźnej decyzji autora**. Szczegóły i daty: `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`.

## Odrzucone (nadal obowiązuje)
- **Skille i warianty:** Glyph of Ominous Hex (w każdej formie, też odblokowanie za wydane Triki); Trick Shot (okienko i przełącznik); Detonator/Prestiż jako szarża (`Spell_Rush`); opcja „debuffy nie schodzą”; Overdraw; Switcheroo; strzał za akcję dodatkową na poz. 5; przeginki ze wspólnej puli; rangi Szybkich sztuczek; Odpowiedź ogniem; przełącznik obrony; krytyk Salwy; przeskok Echa.
- **Strzał teleportujący (O64, 2026-12-03):** usunięty w całości (`AT_Teleporting`, `Mechanics/Teleporting.lua`, `at_tele`, lista poz. 3). Wpis dotyczy usunięcia w v2.1: kod starej klasy nie jest używany, ale **nie jest to twardy zakaz na przyszłość** — kierunki rozwoju niżej.
- **Debuffy:** pary debuffów Rozdania; wybór wariantu w Przebiciu (jest losowy lekki); unieruchomienie jako ciężki debuff i z Strażnika; ignorowanie odporności fizycznych.
- **Rytm/Showman:** przenoszenie między turami; skalowanie z Zr (jest Cha).
- **Build/obrona:** średni pancerz (A10); Wielki finał 0/0/0/1/2/4/8 (jest 0/0/0/1/4/8).
- **Z Death Archera:** Umbral Shot, Twilight Scare, Greater Darkness, Ominous Shroud, Minor Illusion, Speak with Dead, Disguise, skille miecza, przełączniki pochwy i postawy. **Ze Spelleye (Duskblade):** Spell Power, Arcane Volley/Impairment/Ammunition/Accuracy. Także Decoy Shot, Pass the Trick, Dodge, Quick Draw, podwójne ręczne kusze, losowanie „1 z 3” przy AoE.
- **Technika:** `RestoreResource(SELF,…)`; format `.loca`; wybór łuku przez `SelectEquipment`; słuchacze „wydano Trick” przez `OnActionResourcesChanged`/`OnInterruptUsed`; logika L3 w danych (zastąpiona Lua); `MinimumRollResult` z typem ataku (podejrzany o crash).

## Uchylone wpisy starego rejestru (wygrywa bieżący kod)
- **Feat na 16 (dawne O55 i #27):** w 2026-12-01 (klasa BV2) feat na 16 odrzucono, bo razem z Rozpędem dawał skok mocy. Plan od zera usunął Rozpęd i przywrócił feat. **Kod:** `AllowImprovement=true` na 4/8/12/16 (`Public/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/Progressions/Progressions.lsx:50,88,128,164`), zgodnie z `Arrow_Trickster_koncept_v6.md:75`.
- **Teleport z Lua w Prestiżu (dawne #3, O51):** od 2026-12-05 Prestiż teleportuje z Lua na wolny punkt obok celu (`AT_DETO_NOAOO`), od 2026-12-10 za plecy celu.
- **Rangi Tempa, Strażnika i Detonatora, Echo, `AT_ExtraAction`, Longbow ×2, puste wpisy DEPRECATED, „ikony jak w vanilli”:** dotyczyły starej klasy; dziś Tempo i Strażnik bez rang, krótki łuk ×2, bez DEPRECATED, ikony kartowe.

## Otwarte pytania autora
- **Balans po playteście:** obrażenia bazowe i typy obrażeń skilli (zwłaszcza Prestiżu bez debuffów), wartości debuffów, sumowanie premii do trafienia (Rytm, ułatwienie z Asa), nazwa pasywki „Moc”, balans multiclass. Podklasy odłożone.
- **Rozstrzygnięte 2026-12-10:** Owacja na stojąco daje zwrot za 4. różną zdolność także bez Rytmu (`AT_Showman`), np. na ścieżce Tempa; bez okna łaski (koniec tury przed `CastedSpell` = zwrot przepada). Bramka: pasywka `AT_Ladder` i własna tura (`Mechanics/Ladder.lua`, `TurnCounter.lua`, próg `SHOW_FINALE_AT` w `tools/balans.json`). Decyzja: `decyzje_i_zmiany.md` (2026-12-10).

## Rozstrzygnięte w kodzie, do sprawdzenia w grze
- **Atak okazyjny w turze wroga — rozstrzygnięty w kodzie, brak testu w grze.** Decyzja 2026-12-05: liczy się jak zwykły atak (+1 Trick raz na rundę, zeruje Rytm) i **nie blokuje** odzysku Tempa. Kod: `M.CountsAttack(inTurn)` = tylko we własnej turze, znacznik `AT_TEMPO_ATTACKED` poza turą zdejmowany od razu (`Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/Mechanics/Tempo.lua:9-11,93,359-369`). Otwarte: sprawdzić ręcznie w grze (manekiny zamrożone nie wywołują ataku okazyjnego), czy hak danych daje `AT_BASIC_HIT` przy ataku okazyjnym (`-- VERIFY` w `Tempo.lua`).

## VERIFY w grze (na świeżym buildzie)
1. Obrażenia i typ obrażeń broni: Rozdanie, Gwóźdź programu, 1. cel Serii, Przebicie, 1. strzała Deszczu sztuczek, cios Prestiżu.
2. Statusowe strzały 2/3 Deszczu i skoki Serii (stałe makra; nie zakładamy, że `OnApplyFunctors` może użyć `MainRangedWeapon`).
3. Cooldown Przetasowania raz na turę.
4. Prestiż: cios bez zapasu czasu i bez ataku okazyjnego (teleport z Lua). Od 2026-12-10 teleport za plecy celu (`Detonator.TP_SIDE = "behind"`, propozycja autora: postać nie odchodzi od celu po teleporcie); porównanie ze starym punktem: `!at_deto tp front|behind`.
5. Kontener skilla bez `IsAttack` (próba R5).
6. `L2.VOLLEY3.SHOTS/DOTS` pada tylko w pełnym przebiegu `live` (osobno 3/0).
7. As w rękawie przy zabójstwie (wymuszone pudło `AC(100)` nie działa).
8. Przerwanie Odwrócenia uwagi (`AT_Interrupt_Sentinel`): czy `Counterspell()` na `OnSpellCast` anuluje atak bronią.
9. Model balansu z kodu wdrożony (`tools/balance_v7.py`, `docs/BALANS_v7.md`; stare modele usunięte 2026-12-10). Po weryfikacji obrażeń w grze przeliczyć raport.
10. Seria: silnik nie wybiera martwego celu skoku (`ExtraProjectileTargetConditions` z `not Dead()` w `AT_Split_Base`, 2026-12-10).
11. Seria: skok na cel zabity w trakcie łańcucha bez obrażeń i Mocy (`Osi.IsDead`, `Mechanics/Splitting.lua`, P4).

Testy z manekinami (`at_spawn`, `at_test` state/live/combo/all) tylko z `--safe` i po potwierdzeniu autora w czacie. Próby `AT_Probe_*` nigdy w progresji ani na listach.

## Pomysły autora do kolejnego update'u (2026-12-10, nie decyzje)
Źródło: przegląd `ArrowTrickster_new/.opencode/plan/13_plan_i_podzial.md` (plan na bazie `f23aeb5`, niewiążący) z uwagami autora. Każdy punkt przed kodem: warianty i decyzja autora.
- **Szybkie sztuczki:** bez włączania przełącznikiem — pasywka aktywna zawsze; pierwsze użycie w turze bez dopłaty (płaci się akcję i bazowy koszt w Trikach), dopłata od powtórek.
- **Gwóźdź programu:** autor otwarty na propozycje (plan: 3 użycia na turę zamiast `OncePerTurn`, malejąca siła).
- **Nowe rodziny efektów (wdrożone 2026-12-11, pakiet 2, domyślne wartości D1-D9 do potwierdzenia przez autora):** Korozja, Porażenie, Okaleczenie. Przebicie (9A): pula 5 rodzin DoT, Okaleczenie przy nieudanym rzucie celu; Porażenie w Serii: jeden rzut obronny na cel na użycie (D7). Otwarte: odzysk Tricka przy odporności celu (krok 11, po próbie `StatusAttemptFailed`).
- **Prestiż:** wdrożone raz na turę, zwrot za zabójstwo raz na rundę (decyzje 2026-12-10).
- **Szybkie sztuczki bez przełącznika** i **Gwóźdź programu z resetem po zabójstwie:** kierunki przyjęte 2026-12-10 (`decyzje_i_zmiany.md`), do wdrożenia.
- **Tarcza / Podniesienie kurtyny:** do przemyślenia (plan: aktywna Kurtyna za Triki, zachowanie Tarczy, bez podwójnego tymczasowego PW).
- **Teleportujący strzał:** może wrócić w dowolnej formie, ważne, żeby działał tak samo jak wcześniej; nowe UUID (stare `AT_Mark_*`/`AT_Door_*` nie wracają).
- **Odporność:** gdy cel ma 100% odporności na nakładany stan, odzyskujesz Trik (mechanika zwrotu, nie zmiana statusów).
- **HP:** tylko wartość `HP_PER_LEVEL` w `tools/balans.json` (dziś 5); wartość do decyzji autora.
- **Owacja na stojąco pamięta szczebel (dopisane do planu 2026-12-10):** kończysz turę z 0 Trików → szczebel drabinki przechodzi na następną turę. Przed kodem warianty (który szczebel, jak długo, czy łączy się z Tempem po 0).
- **Odrzucone 2026-12-10:** mądrzejszy wybór rodziny w Deszczu sztuczek/Przebiciu/Rozdaniu (autor: losowość celowo, przy wielu akcjach w turze łatwo dojść do Prestiżu w 1 turę); nowe zdolności z listy Claude'a (Va banque, Druga karta, Znaczona karta).

## Kierunki długofalowe (poza bieżącym kodem)
Źródło: `docs/archiwum/plany/decyzje_update_8.12.md` (szkic koncepcyjny; nie jest stanem kodu ani specyfikacją do wdrożenia).
- **Broń karciarza:** docelowo rzut kartami zamiast łuku, krótszy zasięg; wymaga Blendera (model, tekstury, animacje) (`:19-29`, `:378-390`). Nie wdrażać teraz, ale nie projektować mechanik tak, jakby klasa miała na zawsze zostać łucznikiem.
- **Teleport (kierunek powrotu):** sojusznik bez rzutu obronnego; wróg po rzucie obronnym; tylko bezpieczny grunt (bez zrzucania w przepaść); wskrzeszenie i teleport sojusznika; bazowo raz na walkę, skalowanie z poziomem i liczbą celów (`:33-60`). Do sprawdzenia: wybór bezpiecznego punktu, przeszkody, brak miejsca, a także połączenie wskrzeszenia z teleportem.
- **Testy przeżywalności:** postać 150 HP + amulet Kondycji 23 + aktualne źródła temp HP; nie oceniać na standardowej postaci; porównać 6 vs 7 HP/poziom (`:255-265`).
- **Zasada pracy agenta:** analiza zależności → plan → wdrożenie; nie zmieniać mechanik bez wskazania wpływu na inne systemy, nie wprowadzać wielu dużych zmian naraz bez testów pośrednich; szacunki odróżniać od testów (`:392-403`).
