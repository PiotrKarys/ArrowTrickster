# Review kodu Lua v1.0 (bez gry, read-only)

Data: 2026-12-03. Zakres: `Core/*.lua`, `Mechanics/*.lua` (24 pliki + Events/Util/Log/Bridge). `Tests/` pominięte.
Metoda: czytanie kodu, grep po regułach z CLAUDE.md, porównanie sygnatur Osiris z `UnpackedData\Gustav\...\Goals`. Gra nie była uruchamiana, więc część punktów to hipotezy do sprawdzenia w grze (oznaczone „test w grze”).

Wagi: **K** = krytyczny (psuje mechanikę w typowym użyciu), **S** = średni (błąd w wąskim, ale realnym scenariuszu), **D** = drobny (higiena, nic się nie wysypie).

## Podsumowanie
- Nie znalazłem błędu K, który łamałby kompilację lub ładowanie. Reguły CLAUDE.md są w większości dotrzymane: zero globali (jedyny `finalize` to forward-declared `local`), listenery Osiris/Entity/ConsoleCommand tylko w `Core/Events.lua`, brak `Osi.*` przy ładowaniu, `-- OWNS:` w 1. linii (wyjątek: `ShadowArcher.lua`, patrz D3).
- Arność wszystkich zdarzeń w tabeli `OSIRIS` zgadza się z wzorcami w Goals (UsingSpellOnTarget 6, CastedSpell/UsingSpell 5, StatusApplied/Removed 4, KilledBy 4, LeftCombat/EnteredCombat 2 itd.).
- **Jedno zdarzenie z tabeli nie istnieje** (S1), kilka miejsc ma realny wyścig/utratę stanu (S2–S6).
- Niepewne API SE ma w ogromnej większości `-- VERIFY:`. Brakujące opisane w sekcji 3.

---

## 1. Problemy

### S1 — `CharacterCreationFinished` nie jest zdarzeniem Osiris → AutoEquip nigdy nie założy łuku po kreatorze
- `Core/Events.lua:14`, `Mechanics/QoL_AutoEquip.lua:63`
- W Goals występuje tylko `PROC_Shared_CharacterCreationFinished()` (`Gustav/.../Start.txt:19`, `_CharacterCreation_Monk.txt:8`), czyli procedura, nie event. `Ext.Osiris.RegisterListener("CharacterCreationFinished", 0, ...)` albo rzuci błąd (łapany `pcall` → `[AT] RegisterListener ... nieudane` przy każdym starcie), albo nigdy nie odpali. Komentarz `VERIFY: brak wzorca w Goals` potwierdza, że wzorca nie było.
- Scenariusz: nowa postać z AT po kreatorze nie dostaje łuku (działa tylko ścieżka respec). Stara klasa miała ten sam kod (`ArrowTrickster_old/.../Events.lua:14`), więc to dziedziczony martwy kod.
- Poprawka: albo usunąć wpis z `OSIRIS` i wywołać `later(char, "kreator")` z pierwszego `LevelGameplayStarted` dla postaci AT bez broni dystansowej (flaga `AutoEquip_<guid>` i tak chroni przed powtórką), albo sprawdzić w grze, czy da się nasłuchiwać `PROC_Shared_CharacterCreationFinished`. Przy okazji klucz flagi: `"AutoEquip_" .. tostring(char)` używa surowego argumentu, a nie `U.Guid(char)` (D5).

### S2 — Shield: po zmianie poziomu (kolejne `LevelGameplayStarted` w tej samej sesji) subskrypcja `ActionResources` może zostać martwa
- `Mechanics/Shield.lua:347-362, 382-387`, `Core/Events.lua:109-128`
- `M.Track` zwraca od razu, gdy `subscribed[g]` jest `true`, a `compSubs` w `Events.lua` nie jest nigdy czyszczone. Stan Lua resetuje się przy wczytaniu save'a, ale **nie** przy przejściu do innego poziomu (`LevelGameplayStarted` odpala przy każdym poziomie). Jeśli encja postaci jest po przejściu inna (uchwyt unieważniony), Tarcza przestaje wykrywać wydane Tricki. Zostaje tylko zapas `AT_TRICK_SPENT` (też ścieżka przez `Observe`, więc OK, ale tylko dla skilli z hakiem).
- Scenariusz: akt/region z ekranem ładowania → Tarcza „przestaje działać” dla Doplat Splittingu i Szybkich sztuczek (te nie mają haka kosztu).
- Poprawka: w handlerze `LevelGameplayStarted` w Shield zrobić `for g in pairs(subscribed) do Events.OffComponent("Shield","ActionResources",g) end; subscribed, subFailed, base = {}, {}, {}` przed `eachAT(M.Track)`. Test w grze: przejście poziomu z postacią AT, potem `!at_shield` (pole „subskrypcja”) i wydanie Tricka.

### S3 — Detonator: podwójna detonacja, gdy `AT_DETO_HIT` przyjdzie po `STRIKE_FALLBACK_MS`
- `Mechanics/Detonator.lua:273-290, 294-304`
- Fallback (3 s od `CastedSpell AT_Detonator`) zeruje `aimed[g]` i wywołuje `M.OnHit`. Spóźniony `AT_DETO_HIT` z prawdziwego ciosu trafia w `IsAimed`, gdzie `rec == nil` → „przyjmij” → drugie `M.OnHit`. Debuffów już nie ma, więc skutek jest mały (brak obrażeń, ale podwójny wpis w `hits[]` i dziennik; `KillRefund` liczy od drugiego ciosu).
- Poprawka: przy fallbacku zapisać `aimed[g] = {fallbackAt = now, target = rec.target, done = true}` i w `IsAimed`/`onStatus` ignorować `HIT` na ten cel przez ~2 s po fallbacku (albo licznik `hitSeq`).

### S4 — Detonator: zabójstwo ciosem daje jednocześnie +3 (Detonator), +1 (Publiczność) i szczebel drabinki (`kill`)
- `Mechanics/Detonator.lua:233-240, 314-322`, `Mechanics/Audience.lua:50-84`, `Mechanics/Ladder.lua:52`
- `M.OnHit` zdejmuje moje debuffy (`RemoveStatus` bez przekazania sprawcy), a ofiara ginie od `AT_DETO_D10_*`/tików. `Audience` ma zapas „debuff zdjęty z ofiary w ostatnich 2 s” (`removed[...]`), który zapisuje się z `StatusRemoved.causee`. Jeśli `causee` to pierwotny sprawca (AT), Publiczność zwróci +1 mimo że debuffy zdjął sam Detonator.
- To może być zamierzone, ale w dokumentach (nagłówek Detonatora: „zabójstwo ciosem zwraca 3 Tricki”) nie ma o tym mowy. Do decyzji autora (nie „błąd kodu”): wpisać do `AUDYT_DO_ZROBIENIA.md`.
- Poprawka (jeśli niechciane): w `M.OnHit` ustawić flagę `suppressAudience[g] = now` na `KILL_MS` i sprawdzać ją w `Audience`, albo czyścić `removed[victim]` po `OnHit`.

### S5 — Audience: zapas „zdjęty w ostatnich 2 s” zależy od `causee` w `StatusRemoved`; przy `causee == nil` zapas nie działa
- `Mechanics/Audience.lua:50-57`
- Przy śmierci silnik zdejmuje statusy; jeśli `StatusRemoved` przychodzi z `causee = nil`/zerowym GUID (usunięcie przez śmierć, nie przez źródło), wpis nie powstaje, a `DR.HasAnyMine(victim, ...)` w momencie `KilledBy` może już nic nie znaleźć. Efekt: Publiczność nie wypłaca (cichy brak zwrotu). Komentarz w pliku już zaznacza `VERIFY w grze`.
- Poprawka odporna na obie kolejności: śledzić „mój debuff był na celu” **przy nakładaniu**, nie przy zdejmowaniu: w `StatusApplied` dla `M.MINE[status]` z `causee` = AT zapisać `applied[victim][caster] = now` i odświeżać przy `StatusRemoved` tylko znacznik czasu. Zapas = „miał mój debuff w ostatnich N tur/s”. (Wzorzec już istnieje w `DebuffRoll`: `Decide` po nałożeniu.)

### S6 — Vanish/Teleporting: `TeleportToPosition` i cofnięcie wroga po stałym czasie (`BACK_MS = 1200`) to wyścig z teleportem silnika
- `Mechanics/Teleporting.lua:72-89`, `Mechanics/Vanish.lua:62-65`
- Teleporting: silnik teleportuje cel zawsze; `AT_TELE_RESIST` przychodzi z `OriginSpellFail`, a cofnięcie po 1200 ms zakłada, że ruch silnika już się zakończył. Jeśli animacja teleportu trwa dłużej, cel ląduje w miejscu docelowym silnika po cofnięciu. Komentarz `VERIFY` jest, ale nie ma zabezpieczenia.
- Poprawka: po `back()` sprawdzić po kolejnych 800 ms `U.Distance(obj, pozycja_początkowa)`; jeśli > 1 m, powtórzyć `TeleportToPosition` (max 2 próby), logując `[AT] teleporting: korekta`.
- Vanish: `U.Osi("FindValidPosition", ...)` zwraca `ok, vx, vy, vz` zgodnie ze wzorcem `Brewery.txt:197-199` (6 argumentów w, 3 out; `TeleportToPosition` 10 argumentów — zgodne). OK.

### S7 — Splitting: `diagStop` iteruje po wszystkich encjach `ServerCharacter` przy każdym końcu łańcucha (domyślnie włączone)
- `Mechanics/Splitting.lua:328-346, 441-459, 62`
- `M.NearbyEnemies` robi `Ext.Entity.GetAllEntitiesWithComponent("ServerCharacter")` i dla każdej encji `Osi.GetPosition` (+ `IsDead` i `IsEnemy` dla bliskich). Na dużej lokacji to setki wywołań Osiris w jednej klatce po każdym Rozszczepionym strzale. Skutek: mikroprzycinka po łańcuchu (testy offline tego nie pokażą).
- Poprawka: `M.DIAG_STOP = false` w wydaniu (wymusza `!at_split diag on` na czas diagnozy), albo filtr po `entity.Transform.Transform.Translate` bez `Osi`.

### S8 — Log: zapis całego pliku do 8000 linii co sekundę w walce
- `Core/Log.lua:42-55`
- Każda linia ustawia `dirty` i planuje flush za 1 s; flush zapisuje cały bufor (≤ 8000 linii, kilkaset KB) przez `Ext.IO.SaveFile`. Przy intensywnym logowaniu w walce (Show, drabinka, Split, Detonator — dziesiątki linii na rzut) to powtarzany zapis ~0,5–1 MB/s.
- Poprawka: flush co 3–5 s (`FLUSH_MS`) albo zapis tylko ogona (np. ostatnie 2000 linii) + osobny plik archiwalny; `Log.Flush()` na żądanie mostu zostaje.

### S9 — Kurtyna i Tempo: `LeftCombat` + ponowne `EnteredCombat` tej samej walki daje drugą premię
- `Mechanics/Shield.lua:392-394, 418-421`, `Mechanics/Tempo.lua:268-273, 255-266`
- `LeftCombat` robi `M.Clear`, który zeruje m.in. pole `curtain` (Shield) i `combat`/`first` (Tempo). Po powrocie do tej samej walki: Kurtyna znów daje „2 Tricki” Tarczy (limit `granted` też wyzerowany), a Tempo znów uznaje „pierwszą turę” (+1).
- Scenariusz: wyjście poza zasięg walki i powrót, albo sztuczka z teleportem/niewidzialnością dającym `LeftCombat`.
- Poprawka: w `Shield.EndCombat`/`Tempo.Clear` zachować `curtain`/`first` jako „ostatnia walka” (`lastCombat = guid`) i porównywać `combat == lastCombat` w `Curtain`/`EnteredCombat`. Do decyzji autora, czy to w ogóle problem (zasady walki w BG3: `LeftCombat` bywa rzadkie).

### S10 — Sentinel: `TC.Get(char).combat` bez zabezpieczenia
- `Mechanics/Sentinel.lua:124`
- `TC.Get` zwraca `nil` dla postaci spoza AT (`!at_sentinel sim` na hoście bez klasy AT, albo `AT_SENTINEL_HIT` z `causee` spoza AT — ten ostatni jest odfiltrowany w l. 187, więc zostaje tylko komenda). Błąd łapany przez `pcall` komendy, ale log pokaże `blad:`.
- Poprawka: `local tc = TC.Get(char); if tc == nil then return end` na początku `M.OnIntercept`.

### S11 — `Util.StatusSource` zwraca `nil` przy nieznanych polach → „mój debuff” staje się „czyjkolwiek debuff AT”
- `Core/Util.lua:204-217`, `Mechanics/DebuffRoll.lua:191-196`, `Splitting.lua:310-315`, `LongShow.lua:47-51`
- Reguła „src == nil → traktuj jako mój” ma sens jako zapas, ale jeśli nazwy pól SE (`CauseGUID`, `Cause.Uuid.EntityUuid`) są inne, **wszystkie** sprawdzenia „mój debuff” (Moc, Ace, Publiczność, Detonator, Straznik: zdejmowanie) cicho uznają dowolny debuff z rejestru AT za mój. Jednak dziś (1 gracz z AT) skutek to tylko brak rozróżnienia między dwoma strzelcami AT, więc waga S, nie K.
- Poprawka: policzyć w `Util` licznik `statusSourceUnknown` i wypisać go w `!at_moc`/`!at_deto` (Detonator ma już `stats.unknownSource`), plus test w grze `!at_probe`: czy `Statuses[i].CauseGUID` zwraca napis.

### D1 — Detonator: błąd priorytetu operatorów w obliczaniu `moc`
- `Mechanics/Detonator.lua:220`
- `(type(Power) == "table" and Power.Apply and Power.Apply(...)) ~= nil` daje `true`, gdy `Power` nie jest tabelą albo `Power.Apply` jest `nil` (`false ~= nil`). Teraz `Power` zawsze jest tabelą, więc nieszkodliwe.
- Poprawka: `local dmg = Power.Apply(caster, target, "full", "detonator"); p.moc = dmg ~= nil`.

### D2 — Piercing używa `math.random()`, reszta `Ext.Math.Random`
- `Mechanics/Piercing.lua:38`, `DebuffRoll.lua:82-88`
- Komentarz w `DebuffRoll` mówi, że w SE v33 `math.random`/`randomseed` są ograniczone, stąd `Ext.Math.Random`. `math.random()` bez argumentów może działać, ale nie da się go wymusić w testach.
- Poprawka: wstrzykiwany RNG jak w `DebuffRoll` (`M.SetRng`), domyślnie `Ext.Math.Random(0, 999999) / 1000000`.

### D3 — `ShadowArcher.lua` bez `-- OWNS:` w 1. linii
- `Mechanics/ShadowArcher.lua:1`
- Plik jest tylko diagnostyką (logika w danych), więc brak OWNS ma uzasadnienie w komentarzu, ale reguła CLAUDE.md mówi o każdym pliku mechaniki. Sprawdzić, czy `check_mod.py` tego nie flaguje; ewentualnie `-- OWNS: (brak, tylko diagnostyka; logika w danych)`.

### D4 — Własne `Ext.Timer.WaitFor` poza `Events.After` (brak `pcall` w callbacku)
- `Mechanics/Splitting.lua:432`, `DebuffRoll.lua:301, 364`, `QoL_AutoEquip.lua:57`, `Core/Log.lua:53`
- `Events.After` opakowuje callback w `pcall` z logiem. W Splittingu błąd w `finalize` z timera nie jest logowany z prefiksem `[AT]`, a łańcuch zostaje z `closed = true` w `chains[...]` do następnego strzału.
- Poprawka: w Splittingu/DebuffRoll/AutoEquip użyć `Events.After(ms, fn)`; `Log.lua` zostaje (Events zależy od Log).

### D5 — Spójność kluczy GUID
- `QoL_AutoEquip.lua:30` (`tostring(char)`), `Tempo.lua` używa `U.Guid`. Różne formy argumentu (`DB_Players` vs `RespecCompleted`) mogą dać dwa różne klucze flagi.
- Poprawka: `U.Guid(char)` wszędzie przy kluczach ModVars i tabelach sesji.

### D6 — Bridge: wynik `Events.After(wait, ...)` ignorowany
- `Mechanics/Bridge.lua:213`
- Gdy timer nie wystartuje, `st.busy` zostaje `true` i most przestaje przyjmować komendy do końca sesji.
- Poprawka: `if not Events.After(wait, cb) then cb() end`.
- Uwaga: whitelista Lua zawiera `at_spawn`/`at_test`; wymóg `--safe` pilnuje tylko `tools/bridge.py`. To zgodne z opisem w pliku, ale warto dopisać w `docs/projekt_most.md`, że drugiej linii obrony po stronie Lua nie ma.

### D7 — Stan bez sprzątania
- `Audience.lua` (`AT_Audience_key_<guid>`), `Tempo.lua` (`basicKey`), `Shield.lua` (pola) rosną o klucze na postać. To kilkadziesiąt kluczy na drużynę, więc bez znaczenia, ale `readState`/`copyState` kopiują całą tabelę przy każdym `PVGet`/`PVSet` (TurnCounter robi 17 `PVGet` na `Load`). Wydajność OK dla 4 postaci; gdyby kiedyś rosło, trzymać cache stanu na tick.

### D8 — `Tempo.lua:301`: nieużywana zmienna `spell = "zwykly atak"` służy tylko do logu; `Tempo.relevant` woła `HasPassive` + `IsArrowTrickster` dla każdej postaci na każdy `TurnStarted` (też wrogów). Koszt pomijalny.

---

## 2. Kolejność i wyścigi zdarzeń (analiza)

| Para | Założenie | Ocena |
|---|---|---|
| `AT_MOC_EV` przed `AT_DREQ_*` (Power / DebuffRoll) | `SpellSuccess` aplikuje statusy w kolejności funktorów, Osiris kolejkuje `StatusApplied` FIFO | Sensowne; debuff z tego strzału i tak wchodzi z opóźnieniem ≥ 350 ms (`STAGGER_MS`, l. 299 DebuffRoll), więc margines jest duży. **Wyjątek:** `NO_STAGGER`/`show=false` + `turns` — wtedy pierwszy debuff idzie w tej samej klatce. Test w grze (VERIFY F13 już w nagłówku Power). |
| Ace (`AT_ACE_EV`) vs debuff tego samego strzału | Jw. | Zgodne z notą „DO AUDYTU” w `Ace.lua`. |
| `TurnStarted` Tempo → `TurnStarted` TurnCounter | Handlery w kolejności `Ext.Require` (Tempo wcześniej) | Tempo woła `Tempo.Subscribe` (LastTrick) **przed** `TC.startTurn`; LastTrick nakłada status niezależny od TC, więc bez konfliktu. Teleporting (`TC.Subscribe("TurnStart")`) nakłada `AT_FIRST_SKILL` po resecie TC. OK. |
| `TurnStarted` przed `CombatRoundStarted` | TC ma leniwy reset i okno `DUP_WINDOW_MS` | OK (opisane w nagłówku, ścieżka `round == nil`). |
| `TurnStarted` przed `EnteredCombat` | R6 w Tempo (`R6Keep`) | OK. |
| `KilledBy` vs `StatusRemoved` (śmierć zdejmuje statusy) | Audience ma zapas 2 s | Patrz S4, S5. |
| `UsingSpell` → `CastedSpell` (skill) | `ABORT_MS = 5000`, para po `root` | OK; `SkillDone` jest emitowany nawet bez pary (`found == nil`), a konsumenci (Bow, LastTrick, Teleporting, Umbral) nie sprawdzają `matched`, więc spell z `UsingSpell` poza naszym trackingiem też zużywa Ukłon/Ostatni trik. Zamierzone? Ładniej: sprawdzać `matched` tam, gdzie zużycie jest „kosztowne”. |
| `SkillDone` dla Detonator Strike (`AT_Detonator_Strike`) | Klasyfikacja `wewnetrzny` w rejestrze | Sprawdzić w `at_registry.json`, że `AT_Detonator_Strike` ma flagę `wewnetrzny` (inaczej zużyje Ukłon/Pierwszy skill drugi raz). Poza zakresem kodu Lua, ale kluczowe dla poprawności. |
| Shield `ActionResources` callback vs zapisy `U.SetResource` (Tempo, Splitting, Sentinel) | Obie ścieżki liczą względem jednej bazy | OK; zlanie dwóch zmian w jednym ticku (np. +3 Tempo i −1 wydane) zgubi jeden Trick Tarczy (rzadkie). |
| `LeftCombat` vs `CombatEnded` | Zapasowe, idempotentne `EndCombat` | OK. |

## 3. Niepewne API SE bez `-- VERIFY:` (do dopisania lub potwierdzenia)
- `Osi.IsInCombat` — `Core/Util.lua:128-131` (powszechne w Goals, ale bez cytatu).
- `Osi.GetHostCharacter` — `Core/Util.lua:32-36`.
- `Osi.TogglePassive(char, passive)` — `Mechanics/Sentinel.lua:92` (jest zapas `RemoveStatus` po 500 ms; dopisać VERIFY z odwołaniem do `TestRunner` cleanup).
- `Ext.Stats.Get(name)` w `DebuffRoll.statExists` (l. 255-258) — istnieje w SE, potwierdzić zwrot `nil` dla nieistniejącej nazwy (inaczej `d.show` zawsze ustawiony i ostrzeżenie „brak statusu wyniku” nigdy nie wystąpi).
- `Ext.IO.LoadFile/SaveFile` (Log, Bridge, Tempo, TurnCounter) — ścieżki względne do `Script Extender\`; działa (AT_TestReport.json), VERIFY tylko w Bridge (jest).
- Pozostałe zależne od SE (`Ext.Entity.Subscribe`, `Replicate`, `Health.TemporaryHp`, `ActionResources`, `StatusManager.Statuses`, `Classes.Classes`, `Ext.Math.Random`, `GetAllEntitiesWithComponent`, `FindValidPosition`) mają `VERIFY`.

## 4. Zgodność z regułami CLAUDE.md
- **Bez globali:** OK (grep `^[A-Za-z_]+\s*=` w Core/Mechanics: tylko `finalize = function` przypisane do wcześniej zadeklarowanego `local`).
- **Listenery tylko w Core/Events.lua:** OK (`RegisterListener`, `Ext.Events`, `Entity.Subscribe`, `RegisterConsoleCommand` tylko tam). Timery poza Events: patrz D4.
- **Zero `Osi.*` przy ładowaniu:** OK (cała obsługa Osiris przez `U.Osi` w funkcjach; `Ext.Vars.RegisterModVariable` w `Util.lua:227` to API SE, nie Osiris).
- **`-- OWNS:` w 1. linii:** OK dla 23 z 24 mechanik; `Splitting.lua` ma 3 linie (1–3), `ShadowArcher.lua` bez (D3).
- **Stan w ModVars `AT_State`:** OK; wartości proste, jedyny wyjątek to tabela w `Sentinel.Save` (`Sentinel.lua:70-72`, zapis zagnieżdżonej tabeli przez `PVSet`) — działa, bo zawsze zapisywana w całości (`M.Save(g, st)`), ale łamie komentarz „wartości proste” w `TurnCounter`/`Util`. Zalecenie: spłaszczyć do `Sentinel_combat_<g>`, `..._uses_<g>`, `..._roundUses_<g>`.
- **Prefiks `AT_`/`[AT]`/`at_*`:** OK.

## 5. Proponowana kolejność poprawek
1. **S1** (AutoEquip), **S2** (Shield po zmianie poziomu) — tanie, pewne.
2. **S8, S7** (log i diagnostyka Splittingu) — poprawiają płynność w walce.
3. **S3, S10, D1, D4, D6** — drobne łatki w kodzie.
4. **S4, S5, S9** — najpierw decyzja autora (zachowanie), potem kod.
5. **S6, S11** — przy najbliższym teście w grze (`!at_probe` + obserwacja teleportów).

Plan testów w grze, które rozstrzygną hipotezy: (a) przejście poziomu z AT i `!at_shield`; (b) zabójstwo Detonatorem z Publicznością (liczniki `!at_audience`, `!at_deto`); (c) udany rzut wroga na Strzał teleportujący z długą animacją; (d) `!at_moc`/`!at_ace` po strzale w cel z debuffem innego strzelca (`StatusSource`).

---

## 6. Status poprawek (2026-12-03, weryfikacja główna sesja)
| Punkt | Status |
|---|---|
| S1 | **Fałszywy alarm.** `CharacterCreationFinished()` jest zdarzeniem Osiris: `Shared/Mods/Shared/Story/RawFiles/Goals/Z_Shared_CharacterCreation.txt:171` (`IF CharacterCreationFinished()`). Poprawiony tylko komentarz w `Core/Events.lua`. |
| S2 | Poprawione: `Shield.Resubscribe()` przy każdym `LevelGameplayStarted` (zdjęcie i ponowne założenie subskrypcji `ActionResources`). |
| S3 | Poprawione: `fellBack` + `Detonator.IsLateHit` (spóźniony `AT_DETO_HIT` na ten sam cel w ciągu 3 s po detonacji z zapasu jest pomijany). Test: `sim_klasa_v1_brzegowe.lua`. |
| S4, S5, S9 | Do decyzji autora (zachowanie), kod bez zmian. |
| S6 | Poprawione: po cofnięciu kontrola pozycji po 800 ms, do 2 prób, tolerancja 1 m (`Teleporting.CHECK_MS/BACK_TRIES/BACK_TOL`). Do potwierdzenia w grze. |
| S7 | Poprawione: `Splitting.DIAG_STOP = false` domyślnie (`!at_split diag on`). |
| S8 | Poprawione: `Log.FLUSH_MS` 1000 → 3000. |
| S10 | Poprawione: zabezpieczenie `TC.Get(char) == nil` w `Sentinel.OnIntercept`. |
| S11 | Poprawione: licznik `U.StatusSourceStats()` (found/unknown/errors), wypisywany przez `!at_moc`. |
| D1 | Poprawione (`p.moc = Power.Apply(...) ~= nil`). |
| D2 | Poprawione: `Ext.Math.Random` zamiast `math.random` w Piercing. |
| D3 | Bez zmian: plik tylko diagnostyczny, `check_mod` go wyłącza (PASS). |
| D4 | Poprawione: Splitting, DebuffRoll, AutoEquip przez `Events.After` (pcall + log). `Log.lua` zostaje. |
| D5 | Poprawione: klucz flagi AutoEquip z `U.Guid`. |
| D6 | Poprawione: Bridge wykonuje `finish` od razu, gdy timer nie wystartuje. |
| D7, D8 | Bez zmian (wydajność pomijalna). |

Po poprawkach: `check_mod` PASS, offline static 1483/0, state 1171/1 (`ST.DUMMY.SPAWN` tylko w grze), `sim_klasa_v1` i `sim_klasa_v1_brzegowe` FAIL 0.
