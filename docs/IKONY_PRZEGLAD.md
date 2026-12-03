# Przegląd ikon Arrow Trickster (2026-12-03)

Zakres: tylko ocena. Obejrzane wszystkie 10 plików `art/icons/*.png` (2048x2048, RGB, tylko `AT_Icon_Tricks` ma alpha), miniatury sprawdzone w 64 px (arkusz kontrolny poza repo). Przypisania z `tools/stats_src/*.txt` (pola `data "Icon"`) i `docs/IKONY_LISTA.md`.

## 1. Stan w liczbach
- Własne ikony `AT_Icon_*`: 10 plików. Używane w 12 wpisach spelli/pasywek i 7 statusach (Lacerating x7 kolorów/wariantów, Moc, Tempo). `AT_Icon_Tricks` nie jest przypisany w żadnym `data "Icon"` (zasób, patrz niżej).
- Ikony z gry: wszystkie pozostałe wpisy (ok. 55 wpisów w spellach, pasywkach, statusach). Czyli **cała klasa poza Lacerating, Moc i Tempo wygląda jak vanilla/cudze klasy**.
- `docs/IKONY_LISTA.md` zakłada 32 nowe ikony; żadna z nich jeszcze nie powstała. Uwaga z listy (wg autora ikony Lacerating/Moc/Tempo są tymczasowe, bez alpha, za szczegółowe) potwierdzona wizualnie.

## 2. Tabela: własne ikony

| Wpis | Ikona | Ocena | Co zmienić |
|---|---|---|---|
| `AT_Lacerating` / `_Base` / `AT_Lacerating_I` (kontener i pasywka) | `AT_Icon_Lacerating` | 3/5. Dobra sylwetka (grot po skosie, jeden motyw), ale kolor czerwono-szary = ten sam co Bleed i Moc. W 64 px grot z czerwonymi smugami zlewa się w "czerwony pędzel". | Kontener powinien być **neutralny** (stal + zimny biały rim, bez czerwieni), bo czerwień ma znaczyć krwawienie. Albo dać wachlarz 3 grotów (kontener = zestaw wariantów). Ograniczyć smugi tła do 2-3 grubych. |
| `AT_Lacerating_Bleed`, status `AT_BLEEDING_I` | `AT_Icon_Lacerating_Bleed` | 4/5. Czytelne: grot z kroplami krwi, czerwone podłoże. Najbardziej "BG3" w nastroju (ciemne, brudne, ziarniste). | Rodzina czerwieni koliduje z kontenerem (patrz wyżej). Kadr: złamany drzewiec u góry ucięty, więc w 64 px wygląda jak zbrukany nóż; skrócić/uciąć wyraźniej lub dodać lotki. |
| `AT_Lacerating_Poison`, `AT_POISONED_I` | `AT_Icon_Lacerating_Poison` | 4/5. Zieleń trucizny + zielony dym, grot zadarty pionowo, najlepszy kontrast do tła. | Grot pionowy, a reszta rodziny po skosie (patrz sekcja 4). Kolor OK, nasycenie lekko wyższe niż vanilla Poison (dopasować do `Action_Mag_PoisonMist`). |
| `AT_Lacerating_Burn`, `AT_BURNING_I`, **także `AT_Volley_III_EmbersBane`** | `AT_Icon_Lacerating_Burn` | 4/5 jako Burn; **błąd jako Volley III**: pożyczona ikona (brak łuku/salwy) nie komunikuje salwy, a spell nazywa się Żar+Klątwa. | Burn: OK, grot płonie w prawo-górę (inny kierunek niż Bleed, w 64 px dobrze). Volley III: osobna ikona `AT_Icon_Volley_EmbersBane` (z listy). |
| `AT_Lacerating_Bane`, `AT_BANE_I` | `AT_Icon_Lacerating_Bane` | 4/5. Fiolet + runy, wyraźnie magiczny i odróżnialny. | Runy na grocie to drobny detal, w 64 px znikają; zostawić 2-3 grubsze znaki lub jedną świecącą runę. Fiolet = kolor Ace (spadu) i Tricks, rodzi pomyłki (sekcja 4). |
| `AT_Lacerating_Slow`, `AT_SLOWED_I` | `AT_Icon_Lacerating_Slow` | 2/5. **Najsłabsza czytelność**: grot niemal ginie pod łańcuchami, cierniem i soplami; w 64 px to jasnoniebieska plama o niskim kontraście z granatowym tłem. Grot pionowy, symetryczny, bez ruchu, więc nie czyta się jako "strzała". | Uprościć: 1 gruby łańcuch zaciskający grot + 1-2 sople, usunąć cierń, grot większy i na skos jak reszta. Podnieść kontrast (ciemniejszy kontur, jaśniejszy rim lodu). |
| `AT_Lacerating_Expose`, `AT_EXPOSED` | `AT_Icon_Lacerating_Expose` | 3/5. Motyw (strzała w pękającą tarczę, złoty błysk) jest czytelny i inny niż reszta. Ale **rozmija się z rodziną**: to nie grot, tylko drewniana tarcza (cała ikona to inny gatunek). Złoty błysk w 64 px przepala środek. | Zachować tarczę, ale grot strzały większy i wyróżniony; stonować flarę (mniej promieni), zostawić 2 pęknięcia. Alternatywa spójna z rodziną: grot z "otwartym" czerwonym pęknięciem pancerza. |
| `AT_Moc`, `AT_MOC_DMG` | `AT_Icon_Moc` | 2/5. Mandala/rune-circle w czerwieni z białym rozbłyskiem: bardzo dużo detalu, kilka koncentrycznych pierścieni, strzała ledwo widoczna w rogu. W 64 px to "czerwona gwiazda/wybuch". Zbyt jaskrawa i neonowa jak na BG3 (vanilla jest bardziej brudna i matowa). Czerwień kolizyjna z Bleed. | Jedno wyraźne centrum: sam grot + 1 pierścień. Zmienić barwę na charakterystyczną dla Mocy (np. złota-bursztynowa lub biała z czerwonym brzegiem), żeby nie był "kolejnym czerwonym". Wyciszyć biały zlew w środku (clipping). |
| `AT_Tempo` | `AT_Icon_Tempo` | 3/5. Klepsydra z grotem w piasku: bardzo czytelna, ciepła, złota, bliska stylowi BG3 (rzeźbiona rama, ciepły rim). Ale **kadr stoi na tle** (kwadratowe ciemne tło z cieniem pod podstawą) i jest "przedmiotem", nie symbolem. Motyw "klepsydra" mówi "czas/odliczanie", nie "tempo/szybkość". | Zostawić paletę. Uprościć ornament ramy (w 64 px drobny), duży grot jako element dominujący, ewentualnie dodać ślad ruchu. Dla Flow/Długiego Pokazu (z listy) NIE używać klepsydry drugi raz. |
| zasób `AT_Tricks` (`AT_TricksPool`) | `AT_Icon_Tricks` | 1/5. **Odstaje od wszystkich**: płaski wektorowy fiolet-złoty pik na szarym, nieprzezroczystym tle (alpha nie jest używana: tło pełne), stylistycznie to emblemat, nie malowana miniatura. Prosty jak ikona zasobu (to akurat OK), ale szare tło wygląda na placeholder. | Przerobić na malowany pik/talię z lekkim ziarnem i grotem w środku, ciemne ciepłe tło lub wpisany w ramkę zasobu; tło szare usunąć. Spójność kolorów z Ace (fiolet) tak, ale odróżnić od Bane. Sprawdzić, jak ikony zasobów wyglądają w vanilli (Action Point/Spell Slot: jednolite, metaliczne). |

## 3. Ikony z gry (ryzyka)

| Wpis(y) | Ikona z gry | Ryzyko |
|---|---|---|
| `AT_Volley`, `AT_Volley_Base` (+ I/II/III przez dziedziczenie) | `Action_Multiattack_Volley` | Czytelna, ale to cudza akcja (Łowca/Wojownik); ta sama ikona przy 2 wpisach. Wymaga własnej (flagowy skill klasy). |
| `AT_Volley_BloodMist` | `Action_HamstringShot` | Bardzo mylące: ikona "przetnij ścięgno" zamiast salwy z mgłą krwi. |
| `AT_Volley_Rot` | `Action_Mag_PoisonMist` | Ikona jest chmurą trucizny, nie salwą. Podobna do własnej Poison. |
| `AT_Volley_III_EmbersBane` | własna `Lacerating_Burn` | Pożyczka z rodziny Lacerating (patrz wyżej). |
| `AT_Aimed` | `PassiveFeature_Sharpshooter_AllIn` | Ikona pasywki z feata (inny kształt/tło niż spelle); status `AIMED_ROOTED/SLOWED` używa `PassiveFeature_Sentinel_ZeroSpeed`. |
| `AT_Split_Base`, `AT_SPLIT_DMG`, `AT_Unlock_L5` | `Item_ARR_Arrow_Of_Ricochet` | **Ikona przedmiotu (amunicji)**, w stylu ikon przedmiotów, nie akcji. Mylna z ekwipunkiem. Reużyta jeszcze w `Unlock_L5`. |
| `AT_Detonator`, `Detonator_Strike`, `DETONABLE`, `DETO_*` | `Item_ARR_Arrow_Of_Detonation` | Jak wyżej: ikona strzały-przedmiotu, 5 wpisów z jedną ikoną; wygląda jak ammo z ekwipunku. |
| `AT_Sleight`, `AT_Sleight_I`, `SLEIGHT_CHEER` | `PassiveFeature_FastHands` | Sensowna (dłoń), ale z feata Sleight of Hand, motyw jest "ręka", brak kart. |
| `AT_TakeABow`, `AT_BOW_FREE` | `Action_Perform_Flute` | Ikona instrumentu. Efekt Ukłonu nie ma związku z fletem. |
| `AT_Showman`, `SHOW_1/FINALE/ALLY` | `Action_Perform_Lute` | Lutnia bardowa: sensowna tematycznie (pokaz), ale ikona bardowska. |
| `AT_GrandShow`, `AT_GrandFinale`, `GRAND_FINALE` | `Action_Perform_Violin`, `Action_Perform_Drum` | **Skrzypce vs bęben**: dwie ikony instrumentów dla pary Wielki pokaz / Wielki finał (poziom 18 i 20). Nie czytają się jako "finał". |
| `AT_Bow`, `AT_Audience`, `AT_Curtain` | `Action_Perform_Voice`, `Action_InspiringLeader`, `PassiveFeature_BardicInspiration_Defense` | Zestaw 3 ikon bardowskich dla 3 różnych pasywek. Wygląda jak podklasa barda. |
| `AT_UmbralStep`, `STEP_USED_*` | `Spell_Conjuration_MistyStep` | Ikona Misty Step = ten sam spell, którego używają czarodzieje; łatwo pomylić. |
| `AT_Teleporting` | `Spell_Conjuration_DimensionDoor` | Tak samo, ikona czarodziejska (bez łuku). |
| `AT_Piercing_Base`, `PiercingRank_I` | `Action_ArcaneArcher_PiercingArrow` | Ikona strzały Arcane Archera (cudza klasa), 2 wpisy. |
| `AT_PIERCE_PINNED` | `Status_Prone` | Ikona statusu "powalony": myląca, bo to unieruchomienie. |
| `AT_Sentinel`, `Interrupt_Sentinel`, `Sentinel_Shot`, `SENTINEL_STANCE/NEXT_4` | `PassiveFeature_Sentinel_Attack` | 5 wpisów z jedną ikoną; status `SENTINEL_SPENT` i Aimed używają `Sentinel_ZeroSpeed`. To ikony feata Sentinel. |
| `AT_Vanish_Step`, `AT_VanishingArcher`, `Interrupt_Vanish` | `PassiveFeature_Generic_Invisibility` | 3 wpisy: skill, pasywka i przerwanie wyglądają tak samo. Status `AT_VANISHED` ma `Spell_Illusion_Invisibility` (inna ikona niż skill, który go nakłada). |
| `AT_ShadowArcher`, `IN_SHADOW` | `PassiveFeature_Generic_Darkness` | Ogólna "ciemność", pasuje. |
| `AT_ShieldOfTricks`, `SHIELD_MARK` | `Spell_Abjuration_ArmorOfAgathys` | Ikona czaru czarodzieja, kolor szkoły; wprowadza w błąd (Tarcza sztuczek to nie lodowy pancerz). |
| `AT_QuickTricks`, `QUICK_COST_0/1/2/4/8`, `LAST_TRICK` | `Skill_Sorcerer_Passive_Metamagic_QuickenedSpell` | Ikona metamagii czarownika, reużyta w 7 wpisach (pasywka + 5 statusów kosztu + Ostatni trik). Statusy `QUICK_COST_*` nie różnią się wizualnie. |
| `AT_Ladder`, `LADDER_ACTION` | `Skill_Fighter_ActionSurge` | Ikona wojownika (Action Surge); Drabinka to inna mechanika. |
| `AT_Evasion` | `PassiveFeature_Evasion` | Dokładnie ikona vanilli (pasywka o tej samej nazwie w grze), pełna kolizja wizualna. |
| `AT_FabledHuntress` | `PassiveFeature_ImprovedCritical` | Ikona feata wojownika. |
| `ACE_MARK`, `ACE_REFUND` | `Spell_Divination_TrueStrike` | Ace nie ma karty; ikona True Strike. |
| `AT_LongShow` | `GenericIcon_Intent_Debuff` | Generyczna strzałka w dół (ikona intencji AI, nie skilla). |
| `AT_Mastery_II`, `AT_Ranks_II` | `GenericIcon_Intent_Buff` | Dwie pasywki, ta sama generyczna strzałka w górę. |
| `AT_Mastery_III`, `AT_Ranks_III` | `PassiveFeature_Generic_Magical` | Rangi II i III nie różnią się motywem; I-II-III nie czyta się jako progresja. |
| `AT_Unlock_L2` | `Action_Multiattack_Volley` | Pasywka odblokowania = ta sama ikona co skill. |
| `AT_TricksShortRest` | `Action_Dash` | Ikona biegu dla odnowy zasobu; wprowadza w błąd. |

## 4. Wnioski ogólne

**Co już działa (3 dobre cechy rodziny Lacerating):**
- Wspólny motyw: ten sam grot z kolcami i półksiężycowymi wcięciami, pędzlowy ślad, ciemne tło, jeden kolor akcentu na wariant. To dobra baza "rodziny wariantów".
- Wspólna kompozycja po skosie i dymy/efekty elementu: Bleed (krew), Poison (zieleń), Burn (ogień), Bane (fiolet), Slow (lód). Po kolorze odróżniają się dobrze (czerwień/zieleń/pomarańcz/fiolet/błękit).
- Malarski, miękki rim light, drobne iskry i ziarno blisko stylu BG3.

**Co nie gra:**
1. **Przy tle**: wszystkie ikony to pełne prostokątne kwadraty z własnym tłem (kolor tła zależny od ikony: czarny, granat, bordo, zieleń, szary). Spec w `IKONY_LISTA.md` żąda alpha, a pliki są RGB. Jeśli pipeline `build.ps1` zrobi z nich atlas 1:1, kolor tła będzie widoczny jako kafel. Vanilla ma jednolity układ: ciemne podłoże z lekkim winietowaniem i ciepłą krawędzią dla danego typu akcji. Dziś każda ikona ma inne tło (Tricks wręcz jasnoszare), co rozbija wrażenie jednej klasy.
2. **Brak wspólnej ramki/podstawy typu.** W BG3 ikony akcji z paska mają stałą ramkę nakładaną przez UI, ale podłoże jest spójne (np. ciepły brąz dla ataków bronią, zielonkawe dla magii natury). Nasze ikony mają tła ze wszystkich kolorów, więc na pasku skille klasy będą wyglądać jak zbiór z różnych modów.
3. **Oświetlenie**: Lacerating (Bleed/Burn/Bane/Poison) mają źródło światła z grotu, ale Moc (rozbłysk w centrum), Expose (flara) i Tempo (światło ze środka klepsydry) mają inne zasady i dużo mocniejszy bloom. Ujednolić: jedno źródło (od lewej-góry), rim w kolorze akcentu, bloom do ok. 30% obecnego.
4. **Czytelność 64 px**: dobre Bleed, Burn, Poison. Słabe: Slow (zlewa się), Moc (neonowa gwiazda), Tricks (płaska i szara), Bane (runy nieczytelne, ale sylwetka OK). Wszystkie 2048 px są drobiazgowe; w UI skille mają ok. 64 px, a lista/statusy ok. 32-40 px.
5. **Czerwień zdominowana**: Lacerating (kontener), Bleed i Moc są czerwone i podobne; trzy wpisy "najważniejsze" kolorystycznie się zlewają. Fiolet dubluje się: Bane, Tricks, (przyszły) Ace.
6. **Mieszanka kierunków grotu**: Lacerating po skosie dół-prawo, Burn góra-prawo, Poison pionowo, Bane pionowo, Slow pionowo, Bleed po skosie dół-lewo. Wzorzec rodziny powinien mieć stały kąt (np. 45 stopni, grot w prawo-górę) i stałą skalę grotu (zajmuje 60-70% kadru).
7. **Rozmiar jest mylący**: ikony są 2048 px, a spec 1024 px; wielkość nie szkodzi (build skaluje), ale detal przy 64 px potwierdza, że rysunek jest za gęsty.
8. **Spadek stylu na styku**: własne ikony (malowane, ciemne, ziarniste) vs ikony vanilli (mniejszy kontrast, ciepła stonowana paleta, jeden symbol bez efektów cząsteczkowych). Własne mają więcej efektów (dym, iskry, bloom) niż typowe BG3: wyglądają bliżej "WoW/Hearthstone". To kolejny powód, żeby ujednolicić stonowanie.

**Spójna paleta do przyjęcia (propozycja do decyzji autora):**
- Baza: stal ciemnoszara + brąz drewna + kość słoniowa lotek, podłoże ciepłe ciemne (#1b1a1c do #26211f), jedno tło dla wszystkich (z delikatną winietą).
- Akcent per rodzina: Bleed czerwień (#b3262c), Poison zieleń (#7fbf2a), Burn pomarańcz (#e8731a), Bane fiolet (#7a3fc2), Slow błękit lodowy (#8cc7e6), Expose/Moc złoto-bursztyn (#e0a82e), zasoby (Tricks/Tempo) złoto-miedź.
- Motywy statusów/skilli teatralnych (Showman, Ace, Ladder): karta, maska, kurtyna w złocie+bordo z jednym wspólnym zdobieniem (np. romb jak w ramie klepsydry).
- Światło: jedno źródło z lewej-góry, rim w kolorze akcentu, bez bloomu przekraczającego kontur.

## 5. Priorytety (co poprawić najpierw)

1. **Nowe ikony dla skilli z paska (to, co gracz widzi stale):** Volley (+ BloodMist/Rot/EmbersBane), Aimed, Split, Detonator, Sleight, Sentinel, Piercing, Umbral Step, Teleporting, Vanish, GrandFinale. 15 wpisów z listy A; priorytet nr 1, bo dziś to czyste vanilla/mylące (HamstringShot dla salwy, skrzypce dla finału).
2. **Wizualna spójność własnych ikon (poprawka istniejących):** ujednolicić tło i kąt grotu w rodzinie Lacerating, przerobić Slow (czytelność), Moc (uproszczenie i zmiana barwy), Tricks (usunięcie szarego tła), kontener Lacerating (neutralny). Ma to niewielki koszt (przeróbki) i duży zysk.
3. **Statusy i pasywki o wielokrotnym reużyciu:** QuickTricks (7 wpisów), Sentinel (5), Detonator (5), Showman (4), Vanish (3). Przynajmniej jedna własna ikona na każdą grupę (dziedziczą przez `using`, więc koszt = 1 ikona).
4. **Rodzina II/III:** osobne motywy dla `Ranks_II`/`Ranks_III` i `Mastery_II/III` (z listy: brąz/srebro, cyfry rzymskie) zamiast generycznych strzałek.
5. **Pasywki teatralne/klasowe:** Showman, Ace, Ladder, ShieldOfTricks, GrandShow, FabledHuntress.
6. **Pasywki niskiego priorytetu:** Evasion (kolizja z nazwą vanilli, ale tylko 1 wpis), AT_TricksShortRest (Action_Dash).

## 6. Wpisy z ikonami z gry, dla których warto zrobić własne (kolejność)
1. `AT_Volley` + warianty (BloodMist, Rot, EmbersBane): flagowy skill, 4 wpisy dziś na pożyczkach, w tym 2 mylące.
2. `AT_Split_Base` (Ricochet ammo) i `AT_Detonator` (Detonation ammo): ikony przedmiotów w roli akcji; 2 wpisy + 8 statusów.
3. `AT_GrandShow` / `AT_GrandFinale` (skrzypce/bęben): szczyt klasy poz. 18-20, dziś zupełnie niepasujące.
4. `AT_UmbralStep` i `AT_Teleporting` (Misty Step, Dimension Door): ikony czarów, niespójne z "łucznik bez czarowania".
5. `AT_ShieldOfTricks` (Armor of Agathys): ikona czaru czarodzieja.
6. `AT_QuickTricks` + `QUICK_COST_*` (Quickened Spell): 7 wpisów na jednej cudzej ikonie.
7. `AT_Showman` / `AT_Bow` / `AT_Audience` / `AT_Curtain` / `AT_TakeABow`: 5 wpisów bardowskich ikon; własny motyw teatralny (maska, kurtyna, ukłon).
8. `AT_Sentinel`, `AT_Vanish_Step`, `AT_Aimed`, `AT_Piercing_Base`, `AT_Sleight`: skille z paska bez własnego obrazu.
9. `AT_PIERCE_PINNED` (Status_Prone): status wprowadzający w błąd.
10. Zasób `AT_Tricks`: przerobić (patrz tabela) i faktycznie przypisać (obecnie żaden `data "Icon"` nie wskazuje `AT_Icon_Tricks`).

## 7. Ryzyko techniczne do sprawdzenia (poza oceną artystyczną)
- Własne ikony są RGB z pełnym tłem (poza Tricks): sprawdzić, jak `build.ps1` generuje atlas i czy kolory tła nie psują wyglądu przy zaokrąglonej ramce paska.
- Rozmiar 2048 vs spec 1024: zdecydować, który obowiązuje (spec w `IKONY_LISTA.md` mówi: min. 1024, z alpha).
