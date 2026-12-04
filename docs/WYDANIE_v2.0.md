# Arrow Trickster v2.0 (szkic wydania, 2026-12-04)

Decyzja autora: **v2.0, opis EN + PL**. Nazwy i liczby wzięte z loca i rejestru (stan po audycie 2026-12-04 i obszarach z `docs/PLAN_PO_AUDYCIE.md`). Zastępuje `docs/WYDANIE_v1.0.md` (nieaktualny: rangi, Strzał teleportujący, stare nazwy).

Do zrobienia przez autora przed publikacją: zrzuty ekranu (lista niżej), test w grze wg `docs/CHECKLISTA_TESTU_GRA.md`, build `-Release v2.0`.

---

## Nexus: English

**Arrow Trickster** is an archer who never casts a spell. Instead of spell slots you have **Tricks**: spend them on trick shots, win them back mid-fight, and chain different abilities in one turn for the best results. Debuffs (Bleeding, Poisoned, Ignited, Bane) stack up on your targets and grow stronger, but they are the garnish, not the meal.

Levels 1–20, bows, crossbows and daggers, light armour only. Built on the Rogue's identity (dialogue checks treat you as a Rogue).

### How it plays
- **Tricks** – a pool of 2 at level 1, growing to 4 / 6 / 8 at levels 5 / 9 / 17, plus 1 for every 4 points of your combined Dexterity and Charisma modifiers. A basic weapon attack that hits gives 1 Trick once per round; a Short Rest restores half.
- **Trickster's Edge** – your abilities deal extra damage to targets that already carry one of your debuffs. **Ace in the Hole**: miss with an ability and you get Advantage on that target; hit a target with your debuff and you regain a Trick.
- **Trick roll** – debuffs are not automatic: the main shot lands them on a d20 of 7+ with Advantage, every extra effect on 10+. Above a target you see the debuff's name, or **Resisted**.
- **Debuff cup** – every success adds a turn; at 4 turns the debuff rises a level (damage over time up to V, Bane up to II).

### Levels 1–10
- **1:** Lacerating Arrow (4 debuff variants), Trickster's Edge + Ace in the Hole, Evasion.
- **2:** Trick Volley (3 m area, 2–3 arrows per creature, three debuff pairs) and Umbral Step (teleport; further uses in a turn cost 2 Tricks).
- **3:** Master of Ceremonies (temporary HP for spent Tricks) and **two choices at once** (below).
- **4:** Feat, Quick Tricks (pay Tricks instead of an action; surcharge 1, 2, 4, 8 per turn), Splitting Shot (bounces up to 5 targets).
- **5:** Trick Mastery I: Aimed Shot (heavy single shot) and Sleight of Hand (regain Tricks). Bigger pool.
- **7:** Trick Mastery II (both abilities improve), Shadow Archer (darkvision; abilities cost 1 less while obscured).
- **8:** Feat, Piercing Shot (20 m line, Strength save, knocks Prone), Refund Ladder (crits, kills and a 4-ability Show refund an action, a bonus action, then a Trick).
- **9:** Bigger pool, second option of both choices.
- **10:** Detonator (teleport to a target with your Bleeding, Poisoned and Ignited, cash in all remaining damage; a kill returns 3 Tricks) and Umbral Sentinel (toggle: intercept up to two enemy attacks on allies per combat).

### Levels 11–20 (13–20 need UnlockLevelCurve)
- **11:** Trick Mastery III. **12:** Feat, Fabled Huntress (crit on 19–20).
- **13:** last option of choice B. **14:** Vanishing Archer (reaction: turn invisible and leap away when hit, once per combat).
- **16:** Feat. **17:** Last Trick (start a turn with no Tricks: Advantage on your first ability), bigger pool.
- **18:** Grand Show (Charisma to damage after a 4-ability Show). **20:** Grand Finale (three free Quick Tricks in one turn).

### Choices
- **Choice A – Performance Style (level 3, the other at 9):** **Tempo** (regain 2–3 Tricks at the start of your turn unless you made a basic attack) or **Rhythm** (different abilities in a row add Charisma to the attack roll; after four, allies get +1).
- **Choice B – Stage Act (3, 9, 13):** **Curtain Call** (temporary HP at the start of combat), **Audience** (kill an enemy with your debuff: +1 Trick, once per round), **Long Show** (debuffs count twice in the cup, plus the Take a Bow action: your next ability costs no Tricks, once per combat).

### Requirements
- Baldur's Gate 3 **Patch 8** or later.
- **Script Extender (BG3SE) v33+** – required; the class logic runs in Lua.
- **UnlockLevelCurve** – only for levels 13–20.
- Compatible with other class mods (everything uses its own `AT_` names and UUIDs; no vanilla entries are overwritten). Multiclassing supported.
- Works in Honour Mode (as far as Script Extender runs there). Saves started without the mod are fine; a new character or respec is needed to play the class.
- Multiclassing: ability bonuses scale with total character level, like many vanilla features.

### Known limitations
- AI-controlled Arrow Tricksters (charmed, AI companion mods) only see costs and damage, not Trick refunds.
- The 2nd and 3rd arrow of Trick Volley roll to hit with Dexterity + proficiency only (no bow enchantment, Archery style or Rhythm).
- The starting bow may need to be equipped by hand after character creation.

---

## Nexus: Polski

**Sztukmistrz łuku** (Arrow Trickster) to łucznik, który nigdy nie rzuca czarów. Zamiast miejsc na czary ma **triki**: wydajesz je na sztuczki strzeleckie, odzyskujesz w trakcie walki, a najlepiej gra się serią różnych zdolności w jednej turze. Negatywne efekty (Krwawienie, Zatrucie, Rozżarzenie, Zguba) narastają na celach, ale to dodatek, nie sedno.

Poziomy 1–20, łuki, kusze i sztylety, tylko lekki pancerz. Szkielet łotra (w dialogach jesteś łotrem).

### Jak się gra
- **Triki** – pula 2 na poz. 1, potem 4 / 6 / 8 na poz. 5 / 9 / 17, plus 1 za każde 4 punkty sumy modyfikatorów Zręczności i Charyzmy. Zwykły atak, który trafi, daje 1 trik raz na rundę; krótki odpoczynek przywraca połowę.
- **Atut** – zdolności zadają dodatkowe obrażenia celom, które mają już twój negatywny efekt. **As w rękawie**: pudło zdolnością daje ułatwienie na ten cel, a trafienie celu z twoim efektem zwraca trik.
- **Rzut triku** – efekty nie wchodzą same: główny strzał przy k20 od 7 z ułatwieniem, każdy efekt dodatkowy od 10. Nad celem widać nazwę efektu albo **Odparte**.
- **Kubek** – każdy sukces dodaje turę; przy 4 turach efekt rośnie o poziom (obrażenia co turę do V, Zguba do II).

### Poziomy 1–10
- **1:** Rozdanie (4 warianty efektu), Atut + As w rękawie, Odskok.
- **2:** Deszcz sztuczek (obszar 3 m, 2–3 strzały na istotę, trzy pary efektów) i Mignięcie (teleport; kolejne użycia w turze za 2 triki).
- **3:** Mistrz ceremonii (tymczasowe PW za wydane triki) i **dwa wybory naraz** (niżej).
- **4:** Atut (feat), Szybkie sztuczki (triki zamiast akcji; dopłata 1, 2, 4, 8 w turze), Seria (odbicia do 5 celów).
- **5:** Mistrzostwo trików I: Gwóźdź programu (ciężki strzał) i Przetasowanie (odzyskanie trików). Większa pula.
- **7:** Mistrzostwo trików II (obie zdolności mocniejsze), Zgaszone światło (widzenie w ciemności; w osłonie zdolności o 1 trik tańsze).
- **8:** Atut (feat), Przebicie (linia 20 m, rzut obronny na Siłę, powalenie), Owacja na stojąco (krytyki, zabójstwa i 4 zdolności w Show zwracają akcję, akcję dodatkową, potem trik).
- **9:** Większa pula, druga opcja obu wyborów.
- **10:** Prestiż (teleport do celu z twoim Krwawieniem, Zatruciem i Rozżarzeniem, całe pozostałe obrażenia naraz; zabójstwo zwraca 3 triki) i Odwrócenie uwagi (przełącznik: do dwóch przechwyceń ataków wroga na sojuszników w walce).

### Poziomy 11–20 (13–20 wymagają UnlockLevelCurve)
- **11:** Mistrzostwo trików III. **12:** Atut (feat), Sokole oko (krytyk przy 19–20).
- **13:** ostatnia opcja wyboru B. **14:** Wyparowanie (reakcja: niewidzialność i odskok po trafieniu, raz na walkę).
- **16:** Atut (feat). **17:** Podwinięte rękawy (tura bez trików: ułatwienie na pierwszą zdolność), większa pula.
- **18:** Wielki pokaz (Charyzma do obrażeń po 4 zdolnościach w Show). **20:** Wielki finał (trzy Szybkie sztuczki bez dopłaty w jednej turze).

### Wybory
- **Wybór A – Styl występu (poz. 3, druga opcja na 9):** **Tempo** (2–3 triki na początku tury, jeśli nie było zwykłego ataku) albo **Rytm** (różne zdolności z rzędu dodają Charyzmę do testu ataku; po czterech sojusznicy +1).
- **Wybór B – Numer sceniczny (3, 9, 13):** **Podniesienie kurtyny** (tymczasowe PW na start walki), **Oklaski** (zabicie wroga z twoim efektem: +1 trik, raz na rundę), **Bis** (efekty liczą się w kubku podwójnie, plus akcja Ukłon: następna zdolność bez trików, raz na walkę).

### Wymagania
- Baldur's Gate 3 od **Patcha 8**.
- **Script Extender (BG3SE) v33+** – konieczny, logika klasy jest w Lua.
- **UnlockLevelCurve** – tylko dla poziomów 13–20.
- Zgodny z innymi modami klas (własne nazwy `AT_` i UUID, bez nadpisywania vanilli). Multiclass obsługiwany.
- Działa w trybie Honor (o ile działa w nim Script Extender). Save bez moda jest w porządku; klasę wybierasz nową postacią albo respecem.
- Multiclass: premie zdolności rosną z łącznym poziomem postaci, jak wiele cech vanilli.

### Znane ograniczenia
- Sztukmistrz pod AI (zauroczony, mody AI towarzyszy) widzi tylko koszty i obrażenia, nie zwroty trików.
- 2. i 3. strzała Deszczu sztuczek rzucają na trafienie tylko z Zręcznością i biegłością (bez magii łuku, stylu Łucznictwa i Rytmu).
- Łuk startowy może trzeba założyć ręcznie po kreatorze.

---

## Changelog v1.0 → v2.0 (EN skrót na Nexusa, PL szczegóły w `decyzje_i_zmiany.md`)
- **No more ranks.** Abilities are granted directly; only Aimed Shot and Sleight of Hand improve through Trick Mastery I–III (levels 5 / 7 / 11).
- **Debuff cup:** debuffs gain turns and rise in level (damage over time I–V, Bane I–II). Slowed and Exposed removed; Lacerating Arrow has 4 variants.
- **Trick Volley rebuilt:** three debuff pairs, 2–3 arrows per creature, the extra arrows roll to hit.
- **Umbral Step:** further uses in a turn cost 2 Tricks. **Splitting Shot** moved to level 4. **Teleporting Shot** removed.
- **Long Show** now includes Take a Bow. **Piercing Shot** debuff needs a Trick roll (10+). **Detonator** needs your three damage-over-time debuffs and cashes in their remaining damage.
- **Readability:** tooltips show dice computed by the game; Trick rolls show the debuff name or "Resisted".
- **New animations and effects** for 12 abilities (vanilla Arcane Archer, Monk, Bard and Bladesinger effects), sound on Detonator and Grand Finale.
- Starting gear: shortbow + dagger. No console output in the release build.

## Zrzuty ekranu (autor)
1. Kreator: klasa, ikona, opis. 2. Pasek z Rozdaniem (lista 4 wariantów). 3. Deszcz sztuczek w walce (napisy „Trafienie”/nazwa efektu). 4. Cel z Krwawieniem III (tooltip z kośćmi). 5. Ekran awansu poz. 3 (dwa wybory). 6. Prestiż (Detonator) w akcji. 7. Wielki finał / Pieśń ostrza.

## Kroki wydania
1. Gra wyłączona. `python -I tools/gen_registry.py --check` = 0 różnic, `python -I tools/check_mod.py` = PASS.
2. `powershell -File build.ps1 -Release v2.0` — bramka `check_mod`, wersja bez diagnostyki (`BuildInfo.release`, bez `Tests/` i mostu), kopia `release\ArrowTrickster_v2.0.pak`.
3. Test dymny wydania (deklarujemy Honor i multiclass: sprawdzić oba na tym buildzie): checklista sekcja E (D5: brak `[AT]` w konsoli, komendy `!at_*` nieznane) + nowa postać poz. 1.
4. Nexus: opis EN + PL (wyżej), zrzuty, wymagania (BG3SE, UnlockLevelCurve opcjonalnie), plik `ArrowTrickster_v2.0.pak`.
5. Commit + tag `v2.0` (na polecenie autora).

`meta.lsx`: `Version64` = 2.0.0.0 (`72057594037927936`, wzór BG3: major << 55).
