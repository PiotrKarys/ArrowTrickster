# Arrow Trickster v1.0 (2026-12-02)

Pierwsza wersja klasy zbudowanej od zera (projekt progresji v4). Łucznik bez czarowania z zasobem Triki: seria różnych zdolności w turze, odnawianie trików, negatywne efekty jako dodatek.

## Dla gracza

**Sztukmistrz łuku** (Arrow Trickster) to łucznik, który nigdy nie rzuca czarów. Zamiast miejsc na czary ma zasób **Triki**: wydajesz je na zdolności i odzyskujesz w trakcie walki. Najlepiej gra się serią różnych zdolności w jednej turze: każda kolejna inna zdolność buduje Show i premie, a powtarzanie tej samej nie. Negatywne efekty na wrogach (krwawienie, trucizna, podpalenie, utrudnienie) to dodatek do strzelania, nie jego sedno. Klasa działa na poziomach 1–20, używa łuków, kusz i sztyletów, ma tylko lekki pancerz (brak średniego).

### Poziomy 1–4
- **Triki**: pula 2 triki plus 1 za każde 4 punkty sumy modyfikatorów Zręczności i Charyzmy. Zwykły atak, który trafi, daje 1 trik na rundę.
- **Rozdzierająca strzała**: strzał z negatywnym efektem do wyboru (Krwawa rana, Toksyna, Rozżarzenie, Niedola, Okulawienie, Odsłonięcie). Efekt wchodzi na rzut k20.
- **Atut sztukmistrza** i **As w rękawie**: dodatkowe obrażenia na celach z twoim negatywnym efektem; po pudle masz ułatwienie, a trafienie w cel z twoim efektem zwraca trik.
- **Odskok**.
- Poz. 2: **Salwa sztuczek** (obszar 3 m, 2 triki) i **Krok w mroku** (teleport).
- Poz. 3: **Tarcza ze sztuczek** (tymczasowe punkty wytrzymałości za wydane triki), **Strzał teleportujący** oraz pierwsze dwa wybory (niżej).
- Poz. 4: **Szybkie sztuczki** (kolejna zdolność za dopłatę trików zamiast akcji) i **Szybka ręka**.

### Poziomy 5–10
- Poz. 5: **Wymierzony i Rozszczepiony strzał** (ciężki strzał w jeden cel i strzał odbijający się między wrogami); pula rośnie do 4 trików.
- Poz. 6: **Mistrzostwo trików II**: zdolności z poz. 1–5 wzmacniają się.
- Poz. 7: **Cienisty łucznik** (w zasłonięciu zdolności kosztują o 1 trik mniej).
- Poz. 8: **Przebijający strzał** i **Drabinka zwrotów** (za krytyki, zabójstwa i czwartą zdolność w Show odzyskujesz akcję, akcję dodatkową, a potem trik).
- Poz. 9: pula 6 trików, druga opcja z wyboru A i druga z wyboru B.
- Poz. 10: **Detonator** (teleport do celu z trzema twoimi efektami, który rozlicza je naraz) i **Strażnik mroku** (przełącznik: do dwóch przechwyceń ataków wrogów na sojuszników w walce).

### Poziomy 11–20
- Poz. 11: **Mistrzostwo trików III**. Poz. 12: **Baśniowa łowczyni**.
- Poz. 13: trzecia opcja z wyboru B. Poz. 14: **Znikający łucznik** (raz na walkę, gdy wróg cię zrani, za reakcję i 1 trik stajesz się niewidzialny i przeskakujesz 3 m dalej).
- Poz. 17: **Ostatni trik**; pula 8 trików. Poz. 18: **Wielki pokaz** (Charyzma do obrażeń w długiej serii).
- Poz. 20: **Wielki finał**: przez jedną turę pierwsze trzy użycia Szybkich sztuczek są bez dopłaty (potem 1, 4, 8).

### Wybory
**Wybór A (poz. 3, drugi na 9): Styl występu.**
- **Tempo**: na początku tury odzyskujesz 3 triki (po turze bez trików) albo 2; zwykły atak lub przechwycenie Strażnika kasuje to w następnej turze.
- **Showman**: kolejne różne zdolności w turze podnoszą Show i dodają Charyzmę do ataku; sojusznicy w pobliżu dostają premię po czwartej.

**Wybór B (poz. 3, drugi na 9, trzeci na 13): Numer sceniczny.**
- **Kurtyna**: na początku walki dostajesz Tarczę, jakbyś wydał 2 triki, i wyższy limit.
- **Ukłon**: zdolność za akcję dodatkową, raz na walkę: twoja następna zdolność w turze nie kosztuje trików (poza Detonatorem; dopłatę Szybkich sztuczek płacisz).
- **Publiczność**: zabicie wroga z twoim negatywnym efektem zwraca 1 trik, raz na rundę.
- **Długi pokaz**: lekkie negatywne efekty trwają 3 tury zamiast 2.

### Wymagania gracza
Script Extender (BG3SE) jest konieczny; poziomy 13–20 wymagają moda UnlockLevelCurve. Nie łącz z dawną wersją klasy.

## For players

**Arrow Trickster** is an archer who never casts spells. Instead of spell slots you have a resource called **Tricks**: you spend them on skills and win them back during combat. The class plays best as a streak of different skills in one turn: each new different skill builds Show and bonuses, while repeating the same one does not. Debuffs on enemies (bleeding, poison, fire, penalties) are a bonus on top of the shooting, not the core. The class covers levels 1-20, uses bows, crossbows and daggers, and has light armour only (no medium armour).

### Levels 1-4
- **Tricks**: a pool of 2 Tricks plus 1 for every 4 points of your combined Dexterity and Charisma modifiers. A basic attack that hits restores 1 Trick per round.
- **Lacerating Arrow**: a shot with a debuff of your choice (Bleeding, Poisoned, Ignited, Bane, Hobbled, Exposed). The debuff lands on a d20 roll.
- **Trickster's Edge** and **Ace in the Hole**: extra damage against targets that carry one of your debuffs; after a miss you get Advantage, and a hit on a target with your debuff refunds a Trick.
- **Evasion**.
- Level 2: **Trick Volley** (3 m area, 2 Tricks) and **Umbral Step** (teleport).
- Level 3: **Shield of Tricks** (temporary hit points for Tricks spent), **Teleporting Shot**, and the first two choices (below).
- Level 4: **Quick Tricks** (the next skill costs extra Tricks instead of an action) and **Sleight of Hand**.

### Levels 5-10
- Level 5: **Aimed Shot and Splitting Shot** (a heavy single-target shot and a shot that bounces between enemies); your pool grows to 4 Tricks.
- Level 6: **Trick Mastery II**: your skills from levels 1-5 get stronger.
- Level 7: **Shadow Archer** (while obscured, skills cost 1 Trick less).
- Level 8: **Piercing Shot** and **Refund Ladder** (crits, kills and your fourth skill in Show refund an action, a bonus action, then a Trick).
- Level 9: pool of 6 Tricks, a second option from choice A and a second from choice B.
- Level 10: **Detonator** (teleport to a target with three of your debuffs and cash them all in at once) and **Umbral Sentinel** (a toggle: up to two interceptions of enemy attacks on allies per combat).

### Levels 11-20
- Level 11: **Trick Mastery III**. Level 12: **Fabled Huntress**.
- Level 13: a third option from choice B. Level 14: **Vanishing Archer** (once per combat, when an enemy hurts you, spend your reaction and 1 Trick to turn invisible and hop 3 m away).
- Level 17: **Last Trick**; pool of 8 Tricks. Level 18: **Grand Show** (Charisma added to damage in a long streak).
- Level 20: **Grand Finale**: for one turn your first three Quick Tricks uses have no surcharge (then 1, 4, 8).

### Choices
**Choice A (level 3, second at 9): Performance Style.**
- **Tempo**: at the start of your turn you regain 3 Tricks (after a turn that ended with none) or 2; a basic attack or a Sentinel interception cancels it for the next turn.
- **Showman**: each new different skill in a turn raises Show and adds Charisma to the attack roll; nearby allies get a bonus after the fourth.

**Choice B (level 3, second at 9, third at 13): Stage Act.**
- **Curtain Call**: at the start of combat you gain a Shield as if you had spent 2 Tricks, and a higher cap.
- **Take a Bow**: a bonus action, once per combat: your next skill this turn costs no Tricks (except Detonator; you still pay the Quick Tricks surcharge).
- **Audience**: killing an enemy that has one of your debuffs restores 1 Trick, once per round.
- **Long Show**: your light debuffs last 3 turns instead of 2.

### Player requirements
Script Extender (BG3SE) is required; levels 13-20 need the UnlockLevelCurve mod. Do not combine with the old version of the class.

## Wymagania
- Baldur's Gate 3 z **Script Extenderem (BG3SE) v33+** — bez niego mod nie działa (logika klasy jest w Lua).
- Poziomy 13–20: mod **UnlockLevelCurve** (klasa ma własną progresję do 20).
- Nie łączyć ze starą wersją (`ArrowTrickster_old`, te same nazwy `AT_*`): stary pak usunąć z `Mods\` i z Mod Managera.

## Instalacja
`powershell -File build.ps1 -Release v1.0` (gra wyłączona): generatory, `check_mod` jako bramka, pak instalowany w `%LocalAppData%\Larian Studios\Baldur's Gate 3\Mods\`, kopia wydania w `release\ArrowTrickster_v1.0.pak`. Potem włączyć mod w Mod Managerze. Nowa postać z kreatora (klasa „Sztukmistrz łuku”).

## Zawartość
Poziomy 1–20 według `docs/projekt_progresji.md` (wersja 4); szczegóły per poziom: `docs/AUDYT_DO_ZROBIENIA.md` pkt 1, różnice względem starej klasy: `docs/PORÓWNANIE_v1.0.md`.

## Stan sprawdzenia
- `check_mod` PASS, testy offline (atrapa BG3SE): static 1483/0, state 1171/1 (manekin tylko w grze), symulacja 29/29; szczegóły w `docs/STAN_PROJEKTU.md`.
- Testy `live`/`combo` z manekinami gotowe (`!at_test live`, `!at_test combo`), jeszcze nieuruchomione w grze.
- **Bez testu w grze.** Lista rzeczy do sprawdzenia w grze i interpretacji do decyzji autora: `docs/AUDYT_DO_ZROBIENIA.md`.

## Diagnostyka w grze (konsola SE)
`!at_test static|state`, `!at_sync` (zgodność z progresją, bez zmian w postaci), `!at_turn`, `!at_quick`, `!at_show`, `!at_tempo`, `!at_moc`, `!at_ace`, `!at_shield`, `!at_split`, `!at_deto`, `!at_sentinel`, `!at_tele`, `!at_bow`, `!at_audience`, `!at_watch`. Logi: `Script Extender\AT_ScriptLog.txt`, raport testów `AT_TestReport.json`.
