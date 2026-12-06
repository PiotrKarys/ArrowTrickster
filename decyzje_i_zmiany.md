# Decyzje i zmiany

## 2026-11-25: warstwa 1 (szkielet)

### Zbudowane
- Mod `ArrowTrickster` (UUID w `uuid_registry.md`), zależności: GustavDev, GustavX.
- Klasa `AT_ArrowTrickster`: k8 (BaseHp 8, 5 na poziom), cecha główna Dex, rzuty czarów na Cha, bez podklas, bez czarowania.
- Zasób `Tricks`: odnowa na długim odpoczynku (`ReplenishType Rest`), widoczny na pasku.
- Pula z poziomu: 2 (poz. 1), +2 na poz. 5, 9 i 17 (razem 8).
- Pula z modów: pasywka `AT_TricksPool`, +1 za każde 4 punkty sumy modyfikatorów Dex+Cha (progi 4/8/12/16/20).
- Krótki odpoczynek: `AT_TricksShortRest`, `RestoreResource(Tricks, 50%, 0)`.
- Tempo: `AT_Tempo_Track` (znacznik `AT_TEMPO_ATTACKED` po zwykłym ataku) i `AT_Tempo` (+1 Trick na początku tury w walce, jeśli nie ma znacznika).
- Biegłości: rzuty Dex i Cha; lekki pancerz od poz. 1, średni od poz. 2; łuki, kusze, rapier, miecz długi; 4 umiejętności z listy ośmiu.
- Multiclass (poz. 1): lekki pancerz, łuki i kusze, 1 umiejętność, pula 2 i pasywki Tricks/Tempo.
- Poziomy 14–20: puste wiersze. Featy: 4, 8, 12.
- Narzędzie: `build.ps1` (loca, pak, instalacja do folderu Mods gry).

### Decyzje zatwierdzone przez autora
- Pierwsza tura walki daje +1 z Tempo (zgodnie z pkt 16 konceptu).
- Reakcje nie psują Tempo, bo znacznik ustawiają tylko `Projectile/Target_MainHandAttack` i `_OffhandAttack`.
- Dodatkowe akcje (poz. 3/10/15/20) przesunięte na warstwę 3. Bez skilli dawałyby tylko dodatkowe zwykłe ataki.
- Tag klasy: tag Rogue z vanilli (`f8a0608b-…`), tymczasowo. **Do rewizji później:** daje opcje dialogowe [Rogue].
- Ikony (tymczasowe kopie SoulEssence z Mind Weavera jako `Tricks.DDS`, ikona pasywek `Action_Dash`) i ekwipunek startowy (longbow, rapier, skórzana zbroja i buty, 2 mikstury leczenia, zwój Revivify, klucze, sakiewka alchemiczna) są tymczasowe.
- Atak z zaskoczenia przed walką nie zabiera Tempo w 1. turze (opcja A): znacznik `AT_TEMPO_ATTACKED` zdejmuje `AT_Tempo_Reset` na `OnCombatStarted`.

### Porządek w projekcie
- Folder `_reference` przeniesiony z projektu do `C:\Users\piotr\Documents\BG3Mods\BG3Reference\` (żeby nie zajmował miejsca w projekcie). Ścieżka zaktualizowana w `CLAUDE.md`. `build.ps1` pakuje tylko `Mods` i `Public`, więc nie był od niego zależny.

### Ryzyka do sprawdzenia w grze
- `GetModifier(context.Source.Dexterity)` w `Boosts` (plan B: progi na wartościach statystyk jak w Duskblade).
- Czy `50%` w `RestoreResource` to połowa maksimum, czy połowa brakującego.
- Czy `SpellId(...)` w `OnAttack` łapie zwykłe ataki, a `OnTurn` odpala na początku Twojej tury.
- Czy klasa jest widoczna u Withersa i przyznaje wszystkie poziomy do 13.

## 2026-11-25: poprawki warstwy 1 przed playtestem

### Zmiany
- **Składnia `RestoreResource` ujednolicona** na formę bez `SELF`: `RestoreResource(Tricks, 1, 0)` w `AT_Tempo` (wcześniej `SELF,Tricks,1,0`). `AT_TricksShortRest` bez zmian. Obie formy są prawdziwe w danych gry, ale ta wybrana ma wzorce dla każdego kontekstu, którego używamy:
  - `OnTurn`, forma `RestoreResource(Res, N%, 0)`: vanilla `Shared/.../Stats/Generated/Data/Passive.txt:419-420`; Mind Weaver `Soul.txt:911-913` (`RestoreResource(SoulEssence, 50%, 0)`).
  - `OnShortRest`, ta sama forma: Mind Weaver `Passive.txt:1390-1391` (`RestoreResource(MindSurge, 100%, 0)`).
  - Z `IF(...)` i liczbą bezwzględną, bez `SELF`: vanilla `Shared/.../Passive.txt:1665` (`IF(...):RestoreResource(SorceryPoint,1,0)`).
  - Forma z `SELF` istnieje (`Gustav/.../Passive.txt:616`, Mind Weaver `Soul.txt:67`), więc poprzednia nie była błędna, tylko niejednolita.
- **Reset Tempo na wejściu w walkę:** nowa pasywka `AT_Tempo_Reset` (`OnCombatStarted`, `RemoveStatus(SELF,AT_TEMPO_ATTACKED)`), dodana do poz. 1 i wiersza multiclass. `OnCombatStarted` jest na liście kontekstów w `Shared/.../Stats/Generated/Structure/Base/ValueLists.txt:1186`, wzorzec użycia z `SELF`: Death Archer `Passive.txt:304-305`.
- **Debug skill** `AT_Debug_SpendTrick` (koszt `Tricks:1`, bez akcji, cel `Self()`, bez efektu, ikona `Action_Dash`). Nadawany przez pasywkę `AT_Debug_Unlock` (`UnlockSpell`), wybrałem ją zamiast listy czarów w progresji, bo nie wymaga nowej listy ani UUID, a wzorzec jest w Nightbringerze (`Passive.txt:20,110`). Pasywka jest w `PassivesAdded` na poz. 1 i w wierszu multiclass.

### Do usunięcia przed wydaniem
1. Cały plik `Public/ArrowTrickster_*/Stats/Generated/Data/AT_DEBUG.txt` (spelle `AT_Debug_SpendTrick`, `AT_Debug_RestoreTricks` (od 2026-11-26) i pasywka `AT_Debug_Unlock`).
2. `;AT_Debug_Unlock` z `PassivesAdded` w `Progressions.lsx` (2 miejsca: poz. 1 i wiersz multiclass).
3. 6 wpisów `[DEBUG]` w **obu** `Mods/.../Localization/English/english.xml` i `.../Polish/polish.xml` (uchwyty `h512ea889…`, `h95fb28f7…`, `h4756e247…`, `h540b85e4…`, `h2bf1c4b0…`, `hda287ff7…`).

### Niepewne, do sprawdzenia w grze
- Kolejność zdarzeń: czy `OnCombatStarted` odpala przed pierwszym `OnTurn`, i czy atak z zaskoczenia ustawia znacznik przed czy po starcie walki. Jeśli po, atak otwierający walkę nadal zabierze Tempo w 1. turze. W grze: zaatakuj z ukrycia, wejdź w walkę, sprawdź Tricks na starcie 1. tury.
- Czy spell z pustym `SpellProperties` w ogóle się rzuca i zabiera Tricka.

## 2026-11-25: po pierwszym teście (ikony, zasób, longbow)

### Zmiany (wdrożone, zbudowane, zainstalowane)
- **Ikony klasy (zgoda autora):** własne placeholdery fiolet+złoto (złota strzała na fioletowym kole w złotym pierścieniu), nieskompresowane DDS A8R8G8B8 bez mipmap, nazwa = `Name` klasy:
  - `Mods/ArrowTrickster_*/GUI/Assets/ClassIcons/AT_ArrowTrickster.DDS` (300 px)
  - `.../GUI/Assets/ClassIcons/hotbar/AT_ArrowTrickster.DDS` (144 px)
  - `.../GUI/AssetsLowRes/ClassIcons/AT_ArrowTrickster.DDS` (152 px)
  - Generator: `tools/gen_class_icons.py` (czysty Python, bez PIL; `build.ps1` go nie pakuje). Do podmiany na docelową grafikę później.
- Pak: 109 148 B, zainstalowany 21:17. Bez nowych UUID (rejestr bez zmian).

### Zasób Tricks: "not found" w nazwie/opisie. Przyczyna nieustalona (hipoteza)
Sprawdzone, **pewne**:
- `english.loca` w zainstalowanym paku (extract + `convert-loca` z powrotem do xml) zawiera oba uchwyty z poprawnym tekstem: `hcb16a4d5…` = "Tricks", `ha2870e3c…` = opis.
- Nasza definicja jest atrybut w atrybut zgodna z `MindSurge` Mind Weavera (Description, DiceType 0, DisplayName, MaxLevel 0, Name, ReplenishType Rest, ShowOnActionResourcePanel true, UUID; te same typy, wersja uchwytów 1). Vanilla `SorceryPoint` ma ten sam zestaw (bez DiceType). Nagłówek `<version>` 4.0.9.328 to dokładnie ten sam co w pliku MW; vanilla ma różne (4.0.9.323/326, 4.3.0.302, 4.8.0.0), więc nagłówek nie jest czynnikiem.
- Żadna inna definicja w vanilli ani w modach referencyjnych nie używa `Name="Tricks"` ani naszego UUID. W rozpakowanych danych nie ma innego pliku z tekstem zasobów (atrybuty występujące w ActionResourceDefinitions: tylko te powyżej + IsHidden, MaxValue, PartyActionResource, IsSpellResource, UpdatesSpellPowerLevel).
- Hotfix `Patch8_HotFix9.pak` nadpisuje `Mods/MainUI/GUI/Override/Clairmont/Pages/ActionResources_c.xaml`, czyli stronę UI panelu zasobów.

Wniosek: **w naszej definicji i loca nie ma błędu, nie zmieniałem jej.** Hipotezy (od najbardziej prawdopodobnej):
1. UI panelu zasobów (nadpisany w HotFix9) pobiera tekst inaczej niż z `DisplayName/Description` definicji dla zasobów spoza vanilli. Test rozstrzygający: czy tooltip `SoulEssence`/`MindSurge` (Mind Weaver) albo zasobu Duskblade pokazuje tekst poprawnie w tej samej wersji gry. Jeśli u nich też "not found", to ograniczenie gry, nie nasz błąd.
2. Tekst pochodzi z innego miejsca niż sam zasób (np. wiersz `ActionResource(Tricks,2,0)` w opisie poziomu). Nasze ProgressionDescriptions mają ten `ExactMatch` z poprawnymi uchwytami, więc mało prawdopodobne.
- Potrzebne od autora: screen tooltipa + wynik testu z MW/Duskblade.

### Longbow: brak w ekwipunku. Przyczyna nieustalona (hipoteza)
Sprawdzone, **pewne**:
- `EQP_CC_AT_ArrowTrickster` w zainstalowanym paku jest identyczny ze źródłem, czysty ASCII, LF, bez BOM.
- Struktura zgodna z `EQP_CC_Ranger` (`Shared/.../Equipment.txt:242-269`): `initialweaponset "Ranged"`, łuk jako pierwsza grupa, broń biała jako druga. Ranger nie ma niczego, czego brakuje nam w części broni (amunicja `OBJ_ArrowOfIce` i ubrania obozowe nie wpływają na łuk).
- **Rozbieżność z obserwacją:** wg danych gry (`Shared.pak` z instalacji, ten sam rozmiar co UnpackedData; hotfixy nie ruszają Equipment/Weapon) Ranger dostaje **`WPN_Shortbow` + `WPN_Shortsword`**, nie longbow. Żadna vanillowa lista `EQP_CC_*` nie zawiera `WPN_Longbow`.
- Kolejność "broń biała, potem łuk" też działa w vanilli (`EQ_Losiir`: Scimitar, potem Longbow), więc kolejność nie jest przyczyną.
- `WPN_Longbow` istnieje tylko w `Shared/.../Weapon.txt:282`, bez nadpisań; jego RootTemplate `86e3d864…` jest w `Shared/RootTemplates/_merged.lsf`.
- ClassDescription Rangera nie ma żadnego pola ekwipunku poza `ClassEquipment` (dodatkowe pola to tylko kolumny paska: ClassHotbarColumns, CommonHotbarColumns, ItemsHotbarColumns, MulticlassSpellcasterModifier). Biegłość Longbows mamy w obu wierszach poz. 1.
- Rapier aktywny mimo `"Ranged"` jest spójny z tym, że łuk w ogóle nie powstał: zestaw dystansowy był pusty, gra przełączyła na biały.

Hipotezy:
1. Problem dotyczy samego `WPN_Longbow` w ekwipunku CC (różnice wobec shortbow: właściwość `Heavy`, grupa MartialRanged). Wskazówka pośrednia: Mind Weaver (Strider) wpisuje swój łuk do listy **dwa razy**, co wygląda na obejście znikającego łuku.
2. Coś specyficznego dla postaci testowej (np. rasa Small i `Heavy`). Brak danych.
- **Proponowana poprawka (czeka na zgodę, bo zmienia projektowy ekwipunek):** wariant A, dokładnie wzór Rangera: `WPN_Shortbow` zamiast `WPN_Longbow`. Wariant B, diagnostyczny: zostawić longbow i dodać `WPN_Shortbow` jako osobną grupę. Jeśli pojawi się tylko shortbow, przyczyna to longbow; jeśli żaden, przyczyna jest w klasie. Wariant C: longbow wpisany dwa razy (jak MW).
- Do zgłoszenia przez autora: rasa postaci testowej i co dokładnie dostał vanillowy Ranger (shortbow czy longbow).

## 2026-11-25: poprawki warstwy 1 (metadane, ekwipunek) i warstwa 2a

### Decyzje autora (nowe)
- **Moc i Trick Shot działają tylko na trafienia skillami klasy (spelle `AT_`)**, nie na zwykły atak bronią.
- Ekwipunek: wariant A, `WPN_Shortbow` zamiast `WPN_Longbow` (wzór `EQP_CC_Ranger`). Longbow wraca do analizy później.
- Zasób Tricks "not found": bez zmian, autor sprawdza tooltip zasobu Duskblade'a.

### Część 1: poprawki warstwy 1
- **Metadane tekstur GUI.** Format potwierdzony na 3 wzorcach (Nightbringer, Duskblade, Mind Weaver; Death Archer też ma ten plik):
  - plik `Mods/<mod>/GUI/metadata.lsf` (binarny; źródło lsx konwertowane przez Divine),
  - `region config > node config > entries > Object` z `MapKey` = ścieżka **względem `GUI/`** z rozszerzeniem **`.png`** (mimo że plik to `.DDS`), w środku `entries` z `h` (int16), `mipcount` (int8), `w` (int16),
  - nagłówek `4.8.0.400`, `lslib_meta="v1,bswap_guids,lsf_keys_adjacency"`.
  - **Wzorce nie mają wpisów dla `GUI/AssetsLowRes/`** (wszystkie trzy mają tam pliki, ale nie w metadanych, i nie mają osobnego metadata.lsf w AssetsLowRes). Zrobiłem tak samo: 8 wpisów (2 ikony klasy + 6× Tricks), `AssetsLowRes/ClassIcons/AT_ArrowTrickster.DDS` bez wpisu.
  - Generowane w `build.ps1` (krok 2b) przez `tools/gen_gui_metadata.py` z nagłówków DDS, więc zawsze zgodne z plikami. Sprawdzone po buildzie: `metadata.lsf` jest w paku w `Mods/ArrowTrickster_…/GUI/`, round-trip do lsx daje 300/144 (mip 1) dla klasy, a wpisy Tricks są identyczne jak w MW dla SoulEssence (80/7, 128/8, 48/6, 48/1).
- **Rozmiar ikony klasy.** Bbox kanału alfa wzorców: MW 0,74×0,74 (pokrycie 43%), Nightbringer 0,99×0,76 (41%), Duskblade 0,97×0,85 (28%, ażurowa). Nasza była pełnym dyskiem 0,97×0,97 (74%). Przegenerowana na wzór MW: treść 0,74 płótna, wyśrodkowana, reszta przezroczysta (pokrycie 43%). Formaty wzorców: DXT5/BC7 z mipmapami albo bez; nasze zostają nieskompresowane (decyzja autora). Rozmiary hotbar we wzorcach: 112 (Duskblade, MW) lub 144 (NB); zostaje 144.
- **Ekwipunek:** `WPN_Longbow` → `WPN_Shortbow` w `EQP_CC_AT_ArrowTrickster`.

### Część 2: warstwa 2a
**Debuffy lekkie** (`Status_BOOST.txt`), 2 tury, 100%, bez rzutu:
| Status | I | II | Ikona / efekt z vanilli |
|---|---|---|---|
| `AT_BLEEDING_I/II` | 1k4 cięte/turę | 2k4 | `Status_Bleeding` |
| `AT_POISONED_I/II` | 1k4 trucizna/turę + utrudnienie na ataki | 2k4, utrudnienie bez zmian | `Status_Poisoned`, StatusEffect POISONED |
| `AT_BURNING_I/II` | 1k4 ogień/turę | 2k4 | `Status_Burning`, StatusEffect BURNING |
| `AT_BANE_I/II` | -1k4 ataki i rzuty obronne | **-1k6 (wartość robocza)** | `Spell_Enchantment_Bane`, StatusEffect BANE |
| `AT_SLOWED_I/II` | -3 m | -6 m | `statIcons_Hamstring` |
| `AT_EXPOSED` | AC -1 (= +1 do trafienia w cel dla wszystkich) | brak II | `Spell_Evocation_GuidingBolt` |
- Wartości robocze/interpretacje do potwierdzenia: typ krwawienia = cięte (jak vanilla BLEEDING); zatrucie daje utrudnienie tylko na ataki (vanilla POISONED ma też `Disadvantage(AllAbilities)`, czyli testy cech); zatrucie ma `SG_Poisoned` (odporność na truciznę i Lesser Restoration działają jak na vanillowe); odsłonięcie zrobione jako AC -1, więc działa dla **wszystkich** atakujących, nie tylko dla Ciebie; nazwy EN robocze: Bleeding, Poisoned, Ignited, Bane, Hobbled, Exposed (II w nazwie).
- Bez `SurfaceChange Ignite` (podpalenie nie zapala powierzchni) i bez `RemoveEvents OnHeal` przy krwawieniu.
- Poziom II: skill sprawdza `HasStatus('X_I'|'X_II', context.Target, context.Source)`; jeśli jest, nakłada II, inaczej I. Status II w `OnApplyFunctors` zdejmuje I (wzorzec: vanilla `RAY_OF_FROST` `OnApplyFunctors "RemoveStatus(BURNING)"`, `Status_BOOST.txt:4401`; idea poziomów: Duskblade `Passive.txt:311,318`).

**"Mój debuff" (wspólne sprawdzenie):** własna StatusGroup **niemożliwa** bez skryptów: `StatusGroupFlags` to zamknięta lista wartości silnika (`Shared/.../Structure/Base/ValueLists.txt:1501`). Zamiast tego jeden warunek, wklejany wszędzie:
`HasAnyStatus({'AT_BLEEDING_I','AT_BLEEDING_II','AT_POISONED_I','AT_POISONED_II','AT_BURNING_I','AT_BURNING_II','AT_BANE_I','AT_BANE_II','AT_SLOWED_I','AT_SLOWED_II','AT_EXPOSED'},{},{},context.Target,context.Source)`
Wzorzec dokładnie tej sygnatury ("mój status na celu"): vanilla `HasHexStatus()` w `Shared/Mods/Shared/Scripts/thoth/helpers/CommonConditions.khn:358`; użycie `IF(HasAnyStatus(...)):` w funktorach: `SharedDev/.../Spell_Target.txt:445`. Nowy debuff = dopisać go do tej listy we wszystkich miejscach (na razie: 6 wariantów Laceratinga).

**Lacerating Arrow I** (`Spell_Projectile.txt`), poz. 1, przez pasywkę `AT_Lacerating_I` (`UnlockSpell`, ukryta):
- `AT_Lacerating_Base` (`using Projectile_MainHandAttack`, jak Death Archer `Projectile_DRC_MH_Atk`) → kontener `AT_Lacerating` (`ContainerSpells`, `IsLinkedSpellContainer`, wzorzec Chromatic Orb `Spell_Projectile.txt:739-779`) → warianty `AT_Lacerating_Bleed/Poison/Burn/Bane/Slow/Expose` (`SpellContainerID`).
- Koszt `ActionPoint:1;Tricks:1` (także `DualWieldingUseCosts`, żeby ręczne kusze w dwóch rękach nie robiły z tego bonusowej akcji). Usunięta flaga `CanDualWield` i atak drugą ręką.
- Obrażenia `DealDamage(MainRangedWeapon, Piercing)`: `MainRangedWeapon` w vanilli to kość broni + modyfikator (tak liczy zwykły strzał). Wymaga broni z amunicją (dziedziczone `WeaponTypes "Ammunition"` = łuki i kusze) i `RequirementConditions` jak vanilla weapon actions (`Spell_Projectile.txt:592`).
- Animacja, trajektoria, efekty i dźwięk: vanilla `Projectile_PiercingShot` (`Spell_Projectile.txt:616-636`).
- **Kolejność w `SpellSuccess`** (funktory wykonywane od lewej): 1) `IF(mój debuff):RestoreResource(SELF,Tricks,1,0)`, 2) Moc, 3) obrażenia z broni + `ExecuteWeaponFunctors`, 4) nałożenie/wzmocnienie debuffa. Zwrot i Moc sprawdzają stan celu **przed** nałożeniem debuffa tym samym strzałem. Zwrot tylko przy trafieniu (pudło nic nie zwraca). `SELF` w funktorach spella = rzucający (vanilla `Projectile_MainHandAttack` `ApplyStatus(SELF,…)`, `Spell_Projectile.txt:4`).

**Moc** (`AT_Moc`, poz. 1): LevelMap `AT_Moc` (`Levelmaps/LevelMapValues.lsx`, nowy UUID, `PreferredClassUUID` = nasza klasa): 1–4: 1k4, 5–8: 2k4, 9–12: 3k4, 13–16: 4k4, 17–20: 5k4. Format jak Duskblade `ArcaneChanneling` (bez użycia ich nazwy).
- **Decyzja techniczna:** obrażenia Mocy siedzą w `SpellSuccess` każdego skilla `AT_` (`IF(HasPassive('AT_Moc',context.Source) and <mój debuff>):DealDamage(LevelMapValue(AT_Moc),Force,Magical)`), a pasywka `AT_Moc` jest znacznikiem i opisem. Powód: (a) "tylko skille AT_" wychodzi samo, (b) sprawdzenie idzie przed nałożeniem debuffa w tym samym strzale, czego pasywka `OnAttack`/`OnDamage` nie gwarantuje. Wzorce: `HasPassive` w `SpellSuccess` (vanilla `Spell_Projectile.txt:621`), `LevelMapValue` w `SpellSuccess` (`:131`, Sneak Attack). Koszt: każdy przyszły skill musi mieć tę linię.
- **Interpretacja do potwierdzenia:** Lacerating na czystym celu nie dostaje Mocy (debuff wchodzi dopiero tym strzałem).
- **Połowa kości przy AoE/łańcuchach:** nie dotyczy 2a. Notatka na 2b: osobna mapa `AT_Moc_Half` (1k2…, albo zaokrąglenie do ustalenia) w `SpellSuccess` AoE/Splittinga.

**Trick Shot** (`AT_TrickShot`, poz. 2, `UnlockInterrupt`) → `AT_Interrupt_TrickShot` (`Interrupt.txt`):
- `OnCastHit`, `Self`, `YesNoDecision`, `InterruptDefaultValue "Ask;Enabled"` (okienko, jak vanilla Counterspell), `Cost "Tricks:1"` bez `ReactionActionPoint` (wzorzec kosztu bez reakcji: vanilla `Interrupt_BardicInspiration_Attack`, `Interrupt.txt:41`), `Cooldown None`, bez limitu.
- Warunek: trafienie/krytyk, nie pudło, i `SpellId` jednego z 6 wariantów Laceratinga. **Każdy nowy skill `AT_` trzeba tu dopisać.**
- Efekt `DealDamage(1d6,Piercing)` (wzorzec: vanilla `Interrupt_CombatInspiration_Damage`, `Interrupt.txt:233`). Rangi k8/k10: warstwa 3.

**Progresja:** poz. 1 (oba wiersze, także multiclass): `+AT_Lacerating_I;AT_Moc`. Poz. 2: `PassivesAdded "AT_TrickShot"`. Multiclass dostaje Lacerating i Moc, bo bez skilla zasób nie ma sensu (do potwierdzenia przez autora).

**Lokalizacja:** 44 nowe uchwyty EN. Kontrola krzyżowa: 72 uchwyty użyte w `Public/` = 72 w `english.xml`, zero braków. Kolizje nazw `AT_*` i `AT_Moc` z vanillą i modami referencyjnymi: brak.

### Ryzyka (niesprawdzone w grze)
1. `DealDamage(MainRangedWeapon, Piercing)` z własnym typem (było już w koncepcie). Plan B: `MainRangedWeaponDamageType`.
2. Kolejność funktorów w `SpellSuccess`: zakładam wykonanie od lewej i natychmiastowe nałożenie statusu. Jeśli `ApplyStatus` byłby opóźniony, wynik i tak jest poprawny (sprawdzenia widzą stan sprzed strzału). Jeśli warunki byłyby liczone dopiero po wszystkich funktorach, zwrot i Moc odpalą też na czystym celu (test 7.2).
3. `OnCastHit` na spellu z `Attack(RangedWeaponAttack)`: Duskblade odpala go dla ataków bronią; dla spelli kontenerowych brak wzorca. Jeśli okienko się nie pojawi, plan B: kontekst `OnPostRoll` albo `IsSpellChildOrVariantFromContext('AT_Lacerating')` (wzorzec: vanilla `Status_BOOST.txt:4582`).
4. `HasAnyStatus` z 11 nazwami w `IF(...)`: wzorzec jest dla 2–11 nazw (`CommonConditions.khn:1687`), więc długość nie powinna przeszkadzać.
5. Wariant II nakładany, gdy cel ma I **od innego** Trickstera: liczy się tylko mój (`context.Source`), więc dostanie I obok cudzego I. W solo bez znaczenia.
6. `AC(-1)` jako "+1 do trafienia" działa na wszystkich atakujących (patrz wyżej).
7. Ikona `AssetsLowRes` bez metadanych, zgodnie z wzorcami. Jeśli gra zgłosi ją osobno, dopisać wpis `AssetsLowRes/ClassIcons/AT_ArrowTrickster.png` (bez wzorca).

### Instalacja
- Pak zbudowany (99 479 B, `%TEMP%\ArrowTrickster.pak`), **ale nie zainstalowany**: plik w `Mods\` był zablokowany przez uruchomioną grę (`bg3_dx11`). Po zamknięciu gry uruchom ponownie `build.ps1`.

## 2026-11-25: docelowa ikona klasy i decyzje do 2a

### Decyzje autora (odpowiedzi na pytania z warstwy 2a)
1. Lacerating na czystym celu nie dostaje Mocy: **OK**.
2. Odsłonięcie jako AC -1 dla wszystkich atakujących: **OK**.
3. Zatrucie: utrudnienie na ataki **i testy cech**, jak vanilla: **poprawione** (`AT_POISONED_I`: `Disadvantage(AttackRoll);Disadvantage(AllAbilities)`, wzorzec vanilla `POISONED`, `Shared/.../Status_BOOST.txt:828`; II dziedziczy przez `using`). Opisy EN zaktualizowane (3 teksty).
4. Krwawienie cięte i robocze nazwy EN (Ignited, Hobbled, Trickster's Edge): **OK**.
5. Multiclass dostaje Lacerating i Moc: **OK**.
6. Checklista nowego skilla: **dodana do `CLAUDE.md`** (sekcja "Checklista nowego skilla").

### Ikona klasy (zatwierdzona grafika autora)
- Źródła w `art/`: `ArrowTrickster_300px.png`, `_144px.png`, `_152px.png`, `_112px.png` (RGBA 8-bit). Uwaga: nazwy plików to `ArrowTrickster_<N>px.png`, nie `class_icon_<N>.png`.
- Kanał alfa: już poprawny (76–78% pikseli przezroczystych, rogi alfa 0, miękkie krawędzie: 300 px ma 10 860 pikseli półprzezroczystych). Wycinanie tła **nie było potrzebne**; skrypt robi je tylko przy jednolitym nieprzezroczystym tle w rogach.
- Konwersja bez skalowania do DDS w tym samym formacie co placeholdery (A8R8G8B8, bez mipmap): 300 → `GUI/Assets/ClassIcons/`, 144 → `.../ClassIcons/hotbar/`, 152 → `GUI/AssetsLowRes/ClassIcons/`. Wersja 112 zostaje w `art/` jako zapas, nie jest pakowana (`build.ps1` pakuje tylko `Mods` i `Public`).
- Skrypt: `tools/png_to_class_icons.py` (czysty Python; `--check` tylko analizuje). `tools/gen_class_icons.py` (placeholder) jest już nieużywany; zostaje tylko jako narzędzie, nie uruchamiać, bo nadpisze ikony autora.
- Metadane GUI: generowane w buildzie z nagłówków DDS, wymiary bez zmian (300/144). Zweryfikowane w zbudowanym paku.

### Stan buildu
- Pak zbudowany (189 144 B, `%TEMP%\ArrowTrickster.pak`) i sprawdzony po rozpakowaniu: nowa ikona identyczna ze źródłem, `GUI/metadata.lsf` z wpisami klasy, poprawka zatrucia, brak `art/`.
- **Zainstalowany 22:03** (189 144 B) po zamknięciu gry. W folderze `Mods\` jest pełna wersja: metadane GUI, shortbow, warstwa 2a, ikona autora, poprawka zatrucia.

## 2026-11-25: test w grze (poz. 1, gra PL) i lokalizacja PL

### Wyniki testu (nowa gra, poz. 1, włączony tylko ArrowTrickster, gra po polsku)
- **Działa:** Lacerating (koszt Tricks + akcja), nakładanie debuffów i poziomu II, zwrot Tricka.
- **"not found" wszędzie** (klasa, skille, zasób, statusy, teksty nad celem). Loca była poprawna (72 wpisy), ale istniała tylko `Localization/English/`, a gra jest po polsku. To wyjaśnia też wcześniejsze "not found" przy zasobie (hipoteza o UI z HotFix9 nieaktualna).
- Start z rapierem (nasz wpis `WPN_Rapier`).
- W kreatorze brak domyślnego wyboru 4 umiejętności.

### Zmiany (zbudowane, zainstalowane 22:33, pak 194 561 B)
1. **Lokalizacja EN:** `Localization/English/english.xml` → `ArrowTrickster.xml` (treść bez zmian). Usunięte `english.xml` i `english.loca`.
2. **Lokalizacja PL:** nowy `Localization/Polish/ArrowTrickster.xml`, 72 uchwyty, te same `contentuid` i `version` co EN.
   - Nazwa folderu **zweryfikowana** w instalacji: `G:\SteamLibrary\steamapps\common\Baldurs Gate 3\Data\Localization\Polish\Polish.pak`, wewnątrz `Localization/Polish/polish.loca`; `Data/Localization/language.lsx` ma `Language = Polish`.
   - Terminy ogólne wzięte z oficjalnej lokalizacji: `Polish.pak` i `English.pak` rozpakowane Divine do `BG3Reference\GameLoca\{PL,EN}\`, dopasowanie EN → PL po wspólnym uchwycie.
   - Mody referencyjne nie mają PL (wszystkie tylko `English/english.xml`, Duskblade dodatkowo Chinese/ChineseTraditional), więc brak wzorca nazwy pliku spoza `english`. Nazwa `ArrowTrickster.loca` to założenie (gra ładuje pliki `.loca` z folderu języka); do potwierdzenia testem.
3. **build.ps1:** konwersja obejmuje wszystkie `*.xml` w `Mods/` (już wcześniej, więc oba języki). Dodany krok 2a: build przerywa się, jeśli w stagingu brakuje `Localization/English/ArrowTrickster.loca` albo `Localization/Polish/ArrowTrickster.loca`.
4. **Weryfikacja paku po buildzie:** rozpakowany zainstalowany pak ma oba `.loca`; `convert-loca` z powrotem do xml daje 72/72 wpisy, zero różnic wobec źródeł (EN i PL), 270 polskich znaków zachowanych (UTF-8 OK).
5. **Kontrola krzyżowa:** uchwyty EN = PL = użyte w `Public/` (72 = 72 = 72), zero braków w obie strony; `version` identyczne; placeholdery `[1]` i tagi identyczne w EN i PL (nasze teksty nie mają LSTagów).
6. **Ekwipunek:** usunięty `WPN_Rapier` z `EQP_CC_AT_ArrowTrickster` (zostaje `WPN_Shortbow`, jak Ranger).
7. **Domyślne umiejętności:** nowy `Public/.../DefaultValues/Skills.lsx`, `TableUUID` `aab8e130-…`, `Level 1`, UUID `a1f9b9ad-b807-47cc-ab02-f1543326e6b9` (w `uuid_registry.md`). Format jak Duskblade `DefaultValues/Skills.lsx:8-11`.
   - `Add` = `SleightOfHand;Survival;Perception;Stealth;Deception;Persuasion;Insight;Investigation` (8 pozycji przy 4 wyborach; vanilla Ranger: 8 przy 3, `Shared/.../DefaultValues/Skills.lsx:8`).
   - **Akrobatyki pominięte:** `Acrobatics` nie ma w naszym `SkillLists.lsx` (zasada: tylko umiejętności z naszej listy). Jeśli ma być domyślna, trzeba ją najpierw dopisać do listy klasy (decyzja autora).
   - Nazwy wewnętrzne potwierdzone: vanilla `Shared/.../Lists/SkillLists.lsx:9`.
   - Liczba wyborów na poz. 1: `SelectSkills(210921ab-…,4)` (`Progressions.lsx:26`) = 4, zgodnie z oczekiwaniem. Wiersz multiclass: 1 (`:15`), bez zmian.
8. **CLAUDE.md:** checklista pkt 4 ("każdy nowy uchwyt w OBU xml (EN i PL)"), ścieżki do rozpakowanej lokalizacji gry.

### Słowniczek EN → PL (nazwy robocze moda, do zatwierdzenia przez autora)
| EN | PL (robocza) | Element |
|---|---|---|
| Arrow Trickster | Sztukmistrz łuku | klasa |
| Tricks | Triki | zasób (oraz opis progresji "Tricks") |
| Tempo | Tempo | pasywka |
| Tempo Tracker | Licznik tempa | pasywka ukryta |
| Trick Pool | Pula trików | pasywka ukryta |
| Catch Your Breath | Złap oddech | pasywka ukryta |
| Basic Attack Made | Wykonano zwykły atak | status `AT_TEMPO_ATTACKED` |
| Bleeding / Bleeding II | Krwawa rana / Krwawa rana II | `AT_BLEEDING_I/II` |
| Poisoned / Poisoned II | Toksyna / Toksyna II | `AT_POISONED_I/II` |
| Ignited / Ignited II | Rozżarzenie / Rozżarzenie II | `AT_BURNING_I/II` |
| Bane / Bane II | Niedola / Niedola II | `AT_BANE_I/II` |
| Hobbled / Hobbled II | Okulawienie / Okulawienie II | `AT_SLOWED_I/II` |
| Exposed | Odsłonięcie | `AT_EXPOSED` |
| Lacerating Arrow | Rozdzierająca strzała | kontener i pasywka odblokowująca |
| Lacerating Arrow: Bleed/Poison/Ignite/Bane/Hobble/Expose | Rozdzierająca strzała: Krwawa rana/Toksyna/Rozżarzenie/Niedola/Okulawienie/Odsłonięcie | warianty |
| Trickster's Edge | Atut sztukmistrza | `AT_Moc` |
| Trick Shot | Podstępny strzał | pasywka i interrupt |
| debuff (w opisach) | negatywny efekt | termin opisowy |
| skill (w opisach) | zdolność | termin opisowy ("umiejętność" w PL grze = Skill, np. Zwinne dłonie) |
| trick shots (opis zasobu/klasy) | trikowe strzały | termin opisowy |

Uzasadnienie wyborów (sprawdzone na pełnym `polish.xml`):
- **"Sztuczki" odpada:** w PL grze to *Cantrips* (Sztuczka/Sztuczki = Cantrip/Cantrips). Stąd "Triki" (brak w grze).
- Statusy vanilli w PL, od których nasze się różnią: Krwawienie (BLEEDING), Zatrucie (POISONED), Płonięcie (BURNING), Zguba (BANE), Spowolnienie (Slowed), Paraliż (Hamstrung), Osłabienie (Weakened), Naznaczenie (Marked), Rozprucie (Lacerate). Odrzucone, bo istnieją w grze: Krwotok, Żar, Klątwa, Zadra, Przyspieszenie.
- Żadna nazwa robocza (klasa, zasób, skille, pasywki, statusy) nie występuje jako tekst w lokalizacji gry; jedyne trafienia to oficjalne nazwy biegłości, użyte celowo.
- Wszystkie nazwy różne od siebie; powtórzenia tylko tam, gdzie EN też powtarza (spell i jego pasywka odblokowująca, interrupt i jego pasywka, zasób i opis progresji).

### Oficjalne terminy gry EN → PL (z `polish.loca`, ten sam uchwyt)
| EN | PL |
|---|---|
| Action / Bonus Action / Reaction | Akcja / Akcja dodatkowa / Reakcja |
| Advantage / Disadvantage | Ułatwienie / Utrudnienie |
| Saving Throw | Rzut obronny |
| Attack Roll / Ability Check | Test ataku / Test cechy |
| Long Rest / Short Rest | Długi odpoczynek / Krótki odpoczynek |
| Piercing / Slashing | Kłute / Cięte (w zdaniu: obrażenia kłute, obrażeń ciętych) |
| Fire / Poison / Force | Ogień / Trucizna / Moc (obrażenia od ognia / od trucizny / od mocy) |
| Armour Class | Klasa Pancerza |
| Movement Speed | Prędkość ruchu (gra używa też "Szybkość ruchu") |
| Proficiency Bonus | Premia z biegłości |
| Dexterity / Charisma | Zręczność / Charyzma |
| Dexterity / Charisma Saving Throw Proficiency | Biegłość w rzutach obronnych na Zręczność / na Charyzmę |
| Light / Medium Armour Proficiency | Biegłość w lekkim pancerzu / w średnim pancerzu |
| Crossbows / Rapiers / Longswords / Longbows / Shortbows | Kusze / Rapiery / Miecze długie / Długie łuki / Łuki krótkie |
| Weapon Damage | Obrażenia od broni |
| Class Resource | Zasób klasowy |
| Sleight of Hand / Survival / Acrobatics / Perception | Zwinne dłonie / Sztuka przetrwania / Akrobatyka / Percepcja |
| Stealth / Deception / Persuasion / Insight / Investigation | Skradanie się / Oszustwo / Perswazja / Intuicja / Śledztwo |
| kości | 1k4, 2k4, 1k6 (vanilla "Kara 1k4 do testów ataku…", BANE) |

Sformułowania przejęte z vanilli: "Otrzymuje [1] na początku każdej tury" (`h5066a4d4…`), "Kara 1k4 do testów ataku i rzutów obronnych" (BANE `h6eda3be8…`), "utrudnienie w testach ataku i testach cech" (POISONED `h0e3666fe…`), "na 2 tury", "Klasa Pancerza … o 1".

### Analiza (bez zmian w kodzie)
**4a. Ticki `StartTurn` w AT_BLEEDING/POISONED/BURNING: wzorzec 1:1 jest.**
- `POTION_OF_POISON` (`Shared/Public/Shared/Stats/Generated/Data/Status_BOOST.txt:6828-6841`): `StatusType BOOST`, `using "POISONED"` (:6831), `TickType "StartTurn"` (:6835), `TooltipDamage "DealDamage(3d6, Poison)"` (:6840), `TickFunctors "DealDamage(3d6, Poison)"` (:6841). To dokładnie nasz układ (BOOST + StartTurn + TooltipDamage + TickFunctors z kością i typem), łącznie z wariantem przez `using` jak nasze `_II`.
- Wspierające: `BURNING` (:691, `TickType StartTurn` :704, `TickFunctors "IF(not Tagged('TORCH')):DealDamage(1d4,Fire)"` :707), `BLEEDING` (:1434, StartTurn :1444, `DealDamage(2, Slashing)` :1448), `POISONED_CLOUD` (:845, `DealDamage(1d4,Poison)`).
- Uwaga: `StartTurn` liczy się na początku tury **nosiciela statusu** (celu), nie strzelca. Status 2-turowy da więc 2 ticki tylko wtedy, gdy cel ma 2 tury przed wygaśnięciem. Do sprawdzenia w logu.

**4b. Tempo +2 w jednej turze bez zwrotu z Laceratinga: w danych brak potwierdzonej ścieżki; jedna hipoteza.**
- `AT_Tempo` (`Passive.txt:1-8`): `OnTurn` + `Combat()` + `RestoreResource(Tricks, 1, 0)` i w tym samym funktorze `RemoveStatus`. Wzorzec 1:1 regeneracji co turę: Mind Weaver `Soul.txt:2481` (OnTurn, `Combat()`, `RestoreResource(SoulEssence, 5, 0)`, bez `OncePerTurn`/`OncePerCombat`). Vanilla ma tylko jedną pasywkę `OnTurn` (`Passive.txt:419`, `Assassinate_Resource`, z `OncePerCombat`), więc brak dowodu na podwójne odpalenie, ale też brak dowodu przeciw.
- Podwójne nadanie pasywki: poz. 1 i wiersz multiclass mają te same `AT_Tempo` (`Progressions.lsx:13,24`), ale postać dostaje tylko jeden z tych wierszy (pierwsza klasa albo multiclass), więc dubel niemożliwy.
- `AT_Tempo_Reset` (`OnCombatStarted`) tylko zdejmuje znacznik, niczego nie przywraca.
- **Hipoteza (niesprawdzona):** `AT_TricksPool` ma `BoostContext "OnCreate;OnEquip;OnLongRest;OnShortRest"` (`Passive.txt:23`). Przy zmianie ekwipunku w walce boosty `ActionResource(Tricks,1,0)` są przeliczane. Jeśli silnik przy ponownym dodaniu boosta podnosi też **bieżącą** wartość (a nie tylko maksimum), to przebranie się w turze da +1 obok +1 z Tempo. Brak wzorca rozstrzygającego. Test: w walce, przy Tricks < max, zmień zbroję/pierścień/zestaw broni i obserwuj licznik.

**4c. `DealDamage` w `Properties` `AT_Interrupt_TrickShot` trafia w cel ataku (wroga).**
- Wzorzec jednoznaczny: vanilla **Divine Smite** `Interrupt_Smite_Divine` (`Shared/Public/Shared/Stats/Generated/Data/Interrupt.txt:344-355`): `InterruptContext "OnCastHit"` (:351), `InterruptContextScope "Self"` (:352), `Container "YesNoDecision"` (:353), `Properties "IF(not UndeadOrFiend(context.Target)):DealDamage(2d8,Radiant,Magical);…"` (:355), bez jawnego celu. Smite w grze bije trafionego wroga, a warunek w `Properties` sprawdza `context.Target`, czyli celem funktorów jest trafiony.
- `Scope "Self"` oznacza tylko, że interrupt jest oferowany przy zdarzeniach, w których obserwator jest źródłem (własne trafienia), a nie, że obrażenia idą w siebie.
- Dodatkowe: `Interrupt_SneakAttack` (`SharedDev/.../Interrupt.txt:1036-1046`), Gathered Swarm GustavX `Interrupt.txt:165` (`DealDamage(...)` bez celu, a `ApplyStatus(OBSERVER_TARGET,…)` z jawnym celem, gdy ma trafić gdzie indziej).
- Obserwacja (bez zmian): Smite i Sneak Attack mają w `Conditions` też `not Self()` (cel ≠ rzucający); nasz warunek tego nie ma. Dla Laceratinga bez znaczenia (nie da się nim strzelić w siebie), notuję jako różnicę wobec wzorca.

### Niepewne, do sprawdzenia w grze
- Czy gra wczytuje `.loca` o nazwie innej niż `<język>.loca` (`ArrowTrickster.loca`). Jeśli PL lub EN pokaże "not found", plan B: zmienić nazwy na `polish.xml`/`english.xml` (wzór wszystkich modów referencyjnych).
- Ticki debuffów (4a) i ewentualne +2 Tricks (4b).

## 2026-11-25: test paku 22:33 i diagnoza (bez zmian w kodzie)

### Wyniki testu
- Teksty nadal "not found", także EN (PL też nie wszedł).
- Umiejętności w kreatorze zaznaczone od razu: **działa**.
- Postać startuje **bez łuku** (po usunięciu rapiera nie ma żadnej broni).
- Wcześniej przy modach referencyjnych w grze PL był mix języków, czyli gra pokazuje ich EN jako zapas.

### Diagnoza: lokalizacja
- Lista wszystkich paków w `Mods\` (Divine `list-package`): **Duskblade, Mind Weaver, Nightbringer, Death Archer, UnlockLevelCurve i większość pozostałych mają w paku sam `Localization/English/english.xml`, bez `.loca`.** Kilka ma `.loca` + `.xml` (BetterTooltips, ContainersExtended, VV_Rogue_Equipment). **Żaden poza naszym nie ma samego `.loca`.**
- Nasz `build.ps1` (krok 2) usuwa xml ze stagingu i pakuje tylko `.loca`. To jedyna różnica wobec działających modów, a teksty nie działają w żadnym języku. Wniosek: gra w tej wersji czyta xml, a naszego `.loca` (z tej wersji LSLib) nie przyjmuje albo nie znajduje.
- Proponowana poprawka: pakować xml jak Duskblade, z nazwami `english.xml` i `polish.xml` (wzór wszystkich modów referencyjnych).

### Diagnoza: łuk
- We wszystkich testach **pierwsza grupa** `EQP_CC_AT_ArrowTrickster` (najpierw longbow, potem shortbow) nie pojawiła się, a druga (rapier) tak. Teraz łuk jest jedyną bronią i znów go brak.
- Mind Weaver, jedyny wzorzec klasy łucznika z `initialweaponset "Ranged"`, wpisuje łuk **dwa razy** jako dwie pierwsze grupy (`EQP_MINDWEAVER_Strider`, MW `Equipment.txt:107-112`). To pasuje do hipotezy, że pierwsza grupa przepada.
- Proponowana poprawka: `WPN_Shortbow` dwa razy (wzór MW). Bez gwarancji: vanilla Ranger ma łuk jako pierwszą grupę i działa, więc mechanizm nie jest potwierdzony.

## 2026-11-25: poprawki lokalizacji i łuku (zgoda autora)

### Zmiany (zbudowane, zainstalowane 22:49, pak 194 441 B)
1. **Lokalizacja jako xml:** `Localization/English/ArrowTrickster.xml` → `english.xml`, `Localization/Polish/ArrowTrickster.xml` → `polish.xml` (treść bez zmian, 72 uchwyty). Usunięte wygenerowane `ArrowTrickster.loca` z obu folderów źródłowych.
2. **build.ps1:** usunięty krok konwersji xml → `.loca` i kasowanie xml w stagingu. Krok 2a sprawdza teraz w stagingu `Localization/English/english.xml` i `Localization/Polish/polish.xml` i przerywa build, jeśli w stagingu jest jakikolwiek `.loca`.
3. **Ekwipunek:** `WPN_Shortbow` dwa razy jako dwie pierwsze grupy `EQP_CC_AT_ArrowTrickster` (wzór MW `Equipment.txt:107-112`).
4. Odwołania do nazw plików lokalizacji poprawione w `CLAUDE.md` (checklista pkt 4), `uuid_registry.md` i liście "Do usunięcia przed wydaniem" (wpisy historyczne bez zmian).

### Weryfikacja paku (`list-package` na zainstalowanym paku)
- Jest `Mods/ArrowTrickster_…/Localization/English/english.xml` (9 994 B) i `Localization/Polish/polish.xml` (10 638 B), rozmiary równe źródłom. Brak plików `.loca`.
- `Equipment.txt` wyjęty z paku: `initialweaponset "Ranged"`, potem 2 grupy `WPN_Shortbow`.

### Do sprawdzenia w grze
1. Kreator (gra PL): nazwa klasy "Sztukmistrz łuku", skille i statusy po polsku. Jeśli zamiast PL pojawi się EN, to xml EN działa, a PL nie (zgłoś).
2. Ekwipunek startowy: krótki łuk w slocie dystansowym (zanotuj, czy jeden, czy dwa łuki: drugi może trafić do plecaka).

## 2026-11-25: test paku 22:49 i longbow

### Wyniki testu
- **Nazwy po polsku działają** (lokalizacja jako xml). Przyczyna "not found" potwierdzona: gra nie przyjmowała naszego `.loca`.
- **Łuk pojawił się**, jeden, w pierwszym slocie. Obejście z MW (łuk dwa razy) działa; potwierdza hipotezę, że pierwsza grupa ekwipunku przepada.

### Zmiana (decyzja autora, zainstalowane 22:54)
- `WPN_Shortbow` ×2 → `WPN_Longbow` ×2 w `EQP_CC_AT_ArrowTrickster` (to samo obejście). Sprawdzone w zainstalowanym paku.
- Do sprawdzenia w grze: longbow w slocie dystansowym. Jeśli go nie ma, a shortbow był, to problem dotyczy samego `WPN_Longbow` (hipoteza 1 z testu longbowa: właściwość `Heavy`, grupa MartialRanged).

## 2026-11-25: test paku 22:54 i poprawka kontenera Laceratinga

### Wyniki testu
- Warianty Laceratinga po wyborze efektu działają jak należy; zasoby Tricks rosną i nie rosną poprawnie.
- **Błąd:** bez wyboru wariantu da się strzelić samym kontenerem `AT_Lacerating` (zostaje "kontener wyboru"): obrażenia z broni, koszt, bez debuffa.
- Longbow: wynik nie zgłoszony.

### Przyczyna i poprawka (zainstalowane 23:02, pak 194 635 B)
- Kontener miał `using "AT_Lacerating_Base"` i dziedziczył `SpellRoll` (atak) i `SpellSuccess` (obrażenia). Vanilla `Projectile_ChromaticOrb` (`Shared/.../Spell_Projectile.txt:739-762`) nie ma w kontenerze ani `SpellRoll`, ani `SpellSuccess`.
- W `AT_Lacerating` dodane `SpellRoll ""`, `SpellSuccess ""`, `SpellFail ""`. Wzorzec czyszczenia pól przy `using`: vanilla `Projectile_PLA_FakeAlchemistFire` (`Gustav/.../Spell_Projectile.txt:124-131`). Reszta kontenera (koszt, ikona, wymaganie broni, flagi) bez zmian.
- **Ryzyko:** kontener nadal ma `UseCosts` (z bazy, jak vanilla Chromatic Orb `:759`). Jeśli gra mimo pustego `SpellRoll` pozwoli "strzelić" kontenerem, zabierze akcję i Trick bez efektu. Plan B: `UseCosts ""` w kontenerze albo kontener bez `using` (pełny wpis jak Chromatic Orb).

### Do sprawdzenia w grze
1. Kliknij Rozdzierającą strzałę na pasku, nie wybierając wariantu, i spróbuj strzelić. Poprawnie: otwiera się wybór 6 wariantów, strzał bez wariantu nie wychodzi (albo nic nie robi i nic nie kosztuje).
2. Po wyborze wariantu wszystko jak dotąd (debuff, zwrot, Moc).
3. Longbow w slocie dystansowym na starcie.

## 2026-11-25: kontener = domyślnie Krwawa rana (decyzja autora)

### Wynik testu paku 23:02
- Puste `SpellRoll/SpellSuccess/SpellFail` w kontenerze **nie pomogły**: bez wyboru wariantu nadal wychodzi zwykły strzał. Wzorzec czyszczenia z Gustav nie wystarcza dla kontenera (albo puste pole przy `using` jest traktowane jak "dziedzicz").

### Zmiana (zainstalowane 23:09, pak 194 633 B)
- **Decyzja autora:** strzał samym kontenerem ma działać jak pierwszy wariant. `AT_Lacerating` ma teraz własny `SpellSuccess` identyczny z `AT_Lacerating_Bleed` (zwrot, Moc, obrażenia, Krwawa rana I/II) oraz `TooltipStatusApply` Krwawej rany. `SpellRoll` znów dziedziczony z bazy (atak dystansowy bronią). Puste pola usunięte.
- **Utrzymanie:** zmiana w `AT_Lacerating_Bleed` wymaga tej samej zmiany w `AT_Lacerating` (komentarz w pliku). Sprawdzone w paku: oba `SpellSuccess` identyczne.
- **Trick Shot:** do `Conditions` w `AT_Interrupt_TrickShot` dopisane `SpellId('AT_Lacerating')`, bo kontener jest teraz osobnym skillem trafiającym (checklista pkt 2).
- Opis kontenera (`hcd5f6c2…`) uzupełniony w EN i PL: "Without choosing a debuff, applies Bleeding." / "Bez wyboru efektu nakłada Krwawą ranę." Wersja uchwytu bez zmian (pakujemy xml).

### Do sprawdzenia w grze
1. Strzał bez wyboru wariantu: obrażenia z łuku + Krwawa rana na celu, koszt akcja + 1 Trick, okienko Podstępnego strzału przy trafieniu.
2. Drugi taki strzał w ten sam cel: Krwawa rana II, zwrot Tricka, Moc w logu.
3. Wybrane warianty bez zmian.
4. Longbow na starcie (nadal niezgłoszone).

## 2026-11-25: kontener przez `using` domyślnego wariantu (wzorzec Ensnaring Strike)

### Wynik testu paku 23:09
- Strzał samym kontenerem nadal nie nakłada debuffa, dopóki nie wybierze się wariantu. Własny `SpellSuccess` w kontenerze (kopia z Bleed) nie zadziałał. **Przyczyna nieustalona**: dane były poprawne (sprawdzone w paku). Hipotezy: (a) gra przy strzale niewybranym kontenerem nie wykonuje jego `SpellSuccess` z kopii, (b) gra nie była w pełni zrestartowana i trzymała stare staty.

### Zmiana (zainstalowane 23:15, pak 194 697 B)
- Wzorzec vanilla 1:1: `Projectile_EnsnaringStrike_Container` (`Shared/.../Spell_Projectile.txt:440-451`) ma `using "Projectile_EnsnaringStrike"`, czyli dziedziczy z **domyślnego wariantu**, który sam jest pierwszy na liście `ContainerSpells` (:445), kasuje `SpellContainerID ""` (:444) i jest zdefiniowany **po** wariancie (402 → 440).
- `AT_Lacerating`: `using "AT_Lacerating_Bleed"` (zamiast `AT_Lacerating_Base` + kopii `SpellSuccess`), `SpellContainerID ""`, własne `Icon`/`DisplayName`/`Description` kontenera, `ContainerSpells` i flagi bez zmian. Wpis przeniesiony na koniec pliku, za warianty. Kopia `SpellSuccess` usunięta: efekty są tylko w `AT_Lacerating_Bleed` (koniec ryzyka rozjazdu).
- `SpellId('AT_Lacerating')` w Trick Shocie zostaje.

### Do sprawdzenia w grze (po PEŁNYM restarcie gry)
1. Kontrola wczytania paku: tooltip Rozdzierającej strzały kończy się zdaniem "Bez wyboru efektu nakłada Krwawą ranę." Jeśli go nie ma, gra wczytała stary pak.
2. Strzał bez wyboru: obrażenia + Krwawa rana na celu.
3. Wybrane warianty bez zmian.

## 2026-11-25: test paku 22:54/23:15 (longbow, kontener)

### Wyniki
- Longbow ×2: na starcie **jeden** longbow w plecaku, niezałożony (trzeba założyć ręcznie). Ranger zakłada łuk sam.
- Kontener: "dalej jest zwykła Rozdzierająca strzała, a nie Rozdzierająca strzała: Krwawa rana". Niejasne, czy chodzi o nazwę/ikonę na pasku, czy o brak debuffa (pytanie do autora).

### Analiza łuku (bez zmian w kodzie)
- `EQP_CC_Ranger` nie jest nadpisany poza `Shared` (Gustav/GustavX go nie mają). Nasz ClassDescription nie różni się od Rangera w niczym, co dotyczy ekwipunku (różnice: kolumny paska, SpellList, MulticlassSpellcasterModifier). Nazwy `Shortbows`/`Longbows` w `Proficiency(...)` są poprawne (`ValueLists.txt:1478,1490`; vanilla `Passive.txt:279`).
- Inne mody klas w folderze Mods (Blood Mage, dwa Dark Knighty, Test/Cambion) dają tylko broń białą, więc nie są wzorcem dla łuku.
- Wszystkie testy pasują do jednego obrazu: **przedmiot w slocie dystansowym znika po kreatorze** (jeden łuk: brak; dwa łuki: jedna kopia znika, druga ląduje w plecaku, bo przy rozdawaniu slot był zajęty). Rapier w slocie białym zostawał. Mechanizm nieznany; w danych nie widać przyczyny.
- Bez Script Extendera nie ma funktora "załóż przedmiot", więc wymusić założenia z danych się nie da.
- Pytanie do autora: czy Ranger zakłada łuk także przy **włączonym** Arrow Tricksterze. Jeśli nie, przyczyna jest w modzie globalnie, a nie w klasie.
- Autor: każdy test to nowa gra; łuk nigdy nie jest założony od startu.
- Znalezione obejście (nie wdrożone, czeka na decyzję): pasywka `OnCreate` (kontekst istnieje: `ValueLists.txt`, StatsFunctorContext `OnCreate : 28`) z `SummonInInventory(<szablon łuku>,…)`, jak vanilla Ostrze paktu (`GustavX/.../Spell_Shout.txt:232`, przedmiot od razu założony), z blokadą statusem-znacznikiem przed powtórzeniem. Ryzyka: znaczenie argumentów nieudokumentowane, przedmiot może być "przyzwany" (znika/niesprzedawalny), brak wzorca dla postaci gracza. Rekomendacja: na prototyp zostawić łuk w plecaku.

## 2026-11-25: kontener bez "zwykłej" strzały (decyzja autora)

### Decyzja
- W kontenerze ma nie być zwykłej Rozdzierającej strzały, tylko warianty z debuffami.

### Zmiana (zainstalowane 23:29, pak 194 761 B)
- `AT_Lacerating` nie nadpisuje już `Icon`, `DisplayName` ani `Description`: dziedziczy je razem z efektami z `AT_Lacerating_Bleed`. Na pasku zamiast ogólnej "Rozdzierającej strzały" (ikona Piercing Shot) jest "Rozdzierająca strzała: Krwawa rana" (ikona krwawienia), w środku 6 wariantów.
- Cofnięte zdanie "Without choosing a debuff, applies Bleeding." / "Bez wyboru efektu nakłada Krwawą ranę." z opisu `hcd5f6c2…` (EN i PL), bo kontener ma teraz opis wariantu Krwawa rana. Uchwyty `h4eb4d20f…` i `hcd5f6c2…` zostają, bo używa ich `AT_Lacerating_Base`.
- Kontrola uchwytów: EN = PL = Public (72 = 72 = 72), zero braków.
- **ZAMKNIĘTE (26.11, test paku 00:16): plan B niepotrzebny.** **Plan B**, jeśli "zwykła" strzała nadal się pokaże: zrezygnować z kontenera i dawać 6 osobnych spelli na pasek (`UnlockSpell` każdego wariantu w `AT_Lacerating_I`). Wariantów bez kontenera nie da się "strzelić na zwykło", ale zajmą 6 miejsc na pasku.

### Do sprawdzenia w grze
1. Na pasku: "Rozdzierająca strzała: Krwawa rana" z ikoną krwawienia; po rozwinięciu tylko 6 wariantów, bez zwykłej strzały.
2. Strzał bez rozwijania: Krwawa rana na celu.

## 2026-11-25: wybór łuku w kreatorze (decyzja autora)

### Decyzja
- Zamiast stałego łuku w ekwipunku: wybór w kreatorze, krótki albo długi łuk.

### Zmiana (zainstalowane 23:32, pak 195 619 B)
- Wzorce: vanilla Bard, wybór instrumentu (`Shared/.../Progressions.lsx:102` `SelectEquipment(aab8c5b5-…,1,BardInstrument)`, lista w `Shared/.../Lists/EquipmentLists.lsx`, opis z `SelectorId "BardInstrument"` w `ProgressionDescriptions.lsx`); Duskblade, wybór broni (`Progressions.lsx:13`, `Lists/EquipmentLists.lsx:7-11`, `ProgressionDescriptions.lsx:63-69`).
- Nowy `Public/.../Lists/EquipmentLists.lsx`: lista `WPN_Shortbow;WPN_Longbow`, UUID `b1613885-e2cf-4970-84c7-7a9058e9d565`.
- `Progressions.lsx`, poz. 1 (wiersz zwykły, nie multiclass, jak w vanilli): `;SelectEquipment(b1613885-…,1,AT_StartingBow)` po `SelectSkills`.
- `ProgressionDescriptions.lsx`: nowy wpis z `SelectorId "AT_StartingBow"`, `ProgressionTableId` naszej tabeli, UUID `5fcce273-4245-4c1e-84b2-f013fa4b2110`.
- Lokalizacja (EN/PL): `hf0b97730…` "Starting Bow" / "Łuk początkowy" (wzór vanilla "Starting Instrument" / "Instrument początkowy"), `hb37f18aa…` "Pick the bow you'd like to start with." / "Wybierz łuk, z którym chcesz zacząć.". Kontrola: 74 = 74 = 74.
- `EQP_CC_AT_ArrowTrickster`: usunięte oba `WPN_Longbow` (łuk przychodzi tylko z wyboru). `initialweaponset "Ranged"` zostaje. UUID w `uuid_registry.md`.
- **Ryzyko:** nie wiadomo, czy przedmiot z `SelectEquipment` jest zakładany. Wzorce to instrument (osobny slot) i broń biała Duskblade'a; dla broni dystansowej brak potwierdzenia. Druga uwaga: pierwsza grupa ekwipunku to teraz skórzana zbroja; jeśli hipoteza "pierwsza grupa przepada" dotyczy wszystkich slotów, zniknie zbroja.

### Do sprawdzenia w grze
1. W kreatorze, w kroku klasy: wybór "Łuk początkowy" (krótki/długi).
2. Po starcie: wybrany łuk założony w slocie dystansowym (albo w plecaku: zanotuj).
3. Skórzana zbroja i buty założone.

## 2026-11-25: wybór łuku cofnięty, rapier + łuk w plecaku (decyzja autora)

### Wynik testu paku 23:32
- Wybór łuku w kreatorze nie dał łuku na starcie.

### Zmiana (zainstalowane 23:37, pak 194 760 B)
- **Cofnięty cały wybór łuku:** `SelectEquipment` usunięty z poz. 1, usunięty `Lists/EquipmentLists.lsx`, wpis ProgressionDescription `AT_StartingBow`, 2 uchwyty lokalizacji (EN/PL) i 2 wpisy w `uuid_registry.md`. UUID `b1613885-…` i `5fcce273-…` są **wycofane** (nie używać ponownie). Kontrola: 72 = 72 = 72.
- `EQP_CC_AT_ArrowTrickster`: `WPN_Longbow`, `WPN_Longbow`, `WPN_Rapier`, potem reszta bez zmian. Układ złożony ze sprawdzonych wyników: longbow ×2 dawał jeden łuk w plecaku (test 22:54), rapier jako późniejsza grupa był zakładany (pierwszy test).
- Decyzja autora: start z rapierem w ręce, łuk w plecaku do ręcznego założenia. Sprawa automatycznego założenia łuku odłożona.

### Do sprawdzenia w grze
1. Rapier założony, longbow w plecaku.

## 2026-11-25: ikony skilli autora (tylko ikony)

Zakres: wyłącznie grafika i wpisy `Icon`. Efekty, mechanika i lokalizacja bez zmian.

### Źródła (`art/icons/`)
- Nazwy poprawione z `AT_Icon_*.png.png` na `AT_Icon_*.png` (10 plików).
- Kontrola rozmiarów: **wszystkie 10 to 2048×2048, RGB 8-bit, bez przeplotu, bez kanału alfa** (IHDR + Pillow). Nic nie przycinane. Pełnokadrowe ikony na ciemnym tle, jak źródła Blood Mage (ich PNG 64/144 są RGB, bez alfy).
- `AT_Icon_Tricks.png`: **brak**. Zasób Tricks bez zmian.

### Wzorzec: Blood Mage (analiza, nic nie skopiowane)
Rozpakowany Divine do `BG3Reference\BloodMage\` (`blood_mage_beef80a7-ba4c-c07b-gmzx.pak`).
- **Atlas** `Public/Blood_Mage_…/Assets/Textures/Icons/BloodMageAtlas.dds`: 512×512, DXT5, 10 mipmap, nagłówek bez DX10, flags 0xA1007, caps 0x401008, 349 680 B. Identyczny format: Death Archer `newAtlas.dds`, Nightbringer `newAtlas.dds`, vanilla `Icons_Skills.dds` (2048², DXT5, pełne mipmapy; `Data/Icons.pak`). Duskblade ma BC7 (640×320).
- **UV** (`BG3Reference/BloodMage/Public/…/GUI/BloodMageAtlas.lsx:9-12`): U1 = 0,0009765625 = 0,5/512, U2 = 0,12402344 = 63,5/512, czyli komórka 64 px, siatka 8×8, odsunięcie o pół teksela z każdej strony. `TextureAtlasInfo` (`:150-167`): IconSize 64, TextureSize 512, Path `Assets/Textures/Icons/<nazwa>.dds`, UUID.
- **Marginesy zweryfikowane na pikselach** (dekodowany atlas): ikona wypełnia całą komórkę 64×64 (bbox alfy 0..63, alfa 255 na krawędziach), komórka (0,0) = ich `64x PNG/BloodBolt.png` (średnia różnica 0,9 przy przesunięciu 0, 4,9–8,3 przy ±1 px). Puste komórki czarne, alfa 255. **Brak marginesu w komórce**; jedyny „margines” to pół teksela w UV.
- **Zasób TextureBank**: każdy mod z atlasem ma `Public/<mod>/Content/[PAK]_<x>/<UUID atlasu>.lsf` z `TextureBank > Resource` (ID = UUID z `TextureAtlasPath`, Name, SourceFile, Template, Streaming True, Type 1, SRGB False, Width, Height, Depth): BM `85d453f6….lsf`, DA `db14f698….lsf`, NB `a9c70d2e….lsf` (Duskblade starszy schemat, MW w `_merged`). **Spoza listy zadania, ale bez niego atlas nie ma zasobu tekstury**, więc dodany.
- **DDS per ikona** (nagłówki): `Assets/Tooltips/Icons` 380 BC7 (DXGI 98, nie sRGB), `AssetsLowRes/Tooltips/Icons` 192 BC7, `Assets/ControllerUIIcons/skills_png` 144 DXT1 (18) lub BC7 (2: BloodBulwark, Rend), `AssetsLowRes/ControllerUIIcons/skills_png` 72 DXT1 (18) lub BC7 (2). Wszystkie bez mipmap, flags 0xA1007, caps 0x1000, DX10 = (98, 3, 0, 1, 0).
- **metadata.lsf** BM: wpisy dla `Assets/Tooltips/Icons/*.png` i `Assets/ControllerUIIcons/skills_png/*.png`, **bez** `AssetsLowRes` (zgodne z naszym `gen_gui_metadata.py`).
- **Ikony w statach**: BM używa kluczy atlasu w spellach (`Spell_Projectile.txt:15`), pasywkach (`Passive.txt:5`), statusach (`Status_BOOST.txt:7`); interrupt z kluczem atlasu: Duskblade `Interrupt.txt:23`.

### Zbudowane
| Plik | Format |
|---|---|
| `Public/…/Assets/Textures/Icons/AT_Icons.dds` | 512×512, DXT5, 10 mipmap, 349 680 B (= BM) |
| `Public/…/GUI/AT_Icons.lsx` | IconUVList (10) + TextureAtlasInfo, nagłówek 4.7.1.3 jak BM |
| `Public/…/Content/[PAK]_ArrowTrickster/25fc6806-….lsx` → `.lsf` w buildzie | TextureBank, schemat 1:1 jak BM/DA/NB |
| `Mods/…/GUI/Assets/Tooltips/Icons/<MapKey>.DDS` ×10 | 380, BC7, 144 548 B (= BM) |
| `Mods/…/GUI/AssetsLowRes/Tooltips/Icons/<MapKey>.DDS` ×10 | 192, BC7, 37 012 B (= BM) |
| `Mods/…/GUI/Assets/ControllerUIIcons/skills_png/<MapKey>.DDS` ×10 | 144, BC7, 20 884 B (= BM BloodBulwark) |
| `Mods/…/GUI/AssetsLowRes/ControllerUIIcons/skills_png/<MapKey>.DDS` ×10 | 72, BC7, 5 332 B (= BM BloodBulwark) |
- UUID atlasu `25fc6806-1fbf-4c72-ac7f-dc37079120e9` w `uuid_registry.md`. Kolizje `AT_Icon*`/`AT_Icons` w BG3Reference: zero.
- Kolejność w atlasie: alfabetyczna po MapKey (komórki 0–9), generowana przy każdej zmianie, więc UV zawsze zgodne z plikiem.

### Decyzje techniczne (do ewentualnej zmiany przez autora)
1. **Kontroler 144/72 w BC7, nie DXT1.** BM ma oba formaty w tych folderach. BC7 wychodzi średnio ~4 dB PSNR lepiej niż DXT1 (ikony 64 px: 36,4 vs 32,5 dB). Powrót: jedna linia w tabeli `PER_ICON`.
2. **Atlas w DXT5 jak BM/vanilla, ale własnym koderem.** Koder Pillow dawał widoczne bloki na 64 px (czerwone smugi Laceratinga, złoty obrys Tempa): średnio 28,4 dB; własny (oś PCA + dopasowanie najmniejszych kwadratów, RGB565): 32,5 dB.
3. **Własny koder BC7** (tryb 6, numpy), bo Pillow 13 nie zapisuje BC7. Weryfikacja niezależnym dekoderem (Pillow): 33–41 dB, alfa nieprzezroczystych = 255, rozmiary plików co do bajta jak BM.
4. **Bez wyostrzenia 64/72 px.** Porównanie (Lanczos | USM 0,6/50/0 | USM 1,0/60/1, oraz po DXT5) na 5 ikonach w skali 1:1 i ×4. Ostrość (średni |laplasjan|, 64 px): obszar/box 16–48, Lanczos 17–53 (+5–10%), USM 0,6 +23%, USM 1,0 +48% (już halo). Sam Lanczos się nie rozmywa: łańcuchy (Slow), strzała na karcie (TrickShot), obrys pika (Tempo) czytelne. Reguła „tylko jeśli się rozmywa” → `SHARPEN = None`. Gdyby w grze ikony na pasku były miękkie: `{64: (0.6, 50, 0), 72: (0.6, 50, 0)}`. Podglądy porównania były w scratchpadzie (tymczasowe).
5. **Pillow 13 + numpy 2.5 zainstalowane** (`pip install --user`). Czysty Python dekodowałby i skalował 2048 px kilkadziesiąt minut; z numpy cała generacja trwa ~7 s. Narzędzie uruchamiane `python -P` (nie `-I`, bo `-I` wyłącza pakiety użytkownika).

### Narzędzie `tools/png_to_skill_icons.py`
- Wejście: wszystkie `art/icons/AT_Icon_*.png`. Odrzuca (błąd, build stop): nazwę spoza wzorca, nie-kwadrat, < 1024 px. Ostrzega, gdy ≠ 2048.
- Skalowanie Lanczos z oryginału bezpośrednio do 380/192/144/72/64 (bez kaskady). Mipmapy atlasu: Lanczos z poziomu 0.
- Usuwa stare `AT_Icon_*.DDS`, których nie ma już w `art/icons/`.
- Regeneruje tylko po zmianie: stempel SHA-1 źródeł i samego skryptu w `art/icons/.generated.json` (`--force` wymusza, `--check` tylko sprawdza źródła).
- **Tricks (pkt 4, przygotowane, nieaktywne):** gdy pojawi się `art/icons/AT_Icon_Tricks.png`, nadpisze 6 plików `Tricks.DDS` w tych samych ścieżkach, rozmiarach i formatach: `ActionResources_c/Icons` 80 DXT5 7 mip, `CC/icons_resources` 128 DXT5 8 mip, `Shared/Resources` i `Highlight` 48 DXT5 6 mip, `Missing` i `Used` 48 BC7_SRGB (DXGI 99) bez mip. AT_Icon_Tricks nie trafia do atlasu. Przetestowane na kopii moda w scratchpadzie: rozmiary plików i nagłówki identyczne z obecnymi. Ostrzega, gdy PNG nie ma przezroczystości.
- `build.ps1`: krok 0 (narzędzie), krok 2c (`Content/**/*.lsx` → `.lsf`, kontrola, że lsx nie zostaje). Poprawiony błąd w trakcie: `Remove-Item` bez `-LiteralPath` nie usuwał pliku z `[PAK]` w ścieżce (PowerShell traktuje `[...]` jako wzorzec), przez co pierwszy pak miał i lsx, i lsf.

### Wpisy `Icon` (pkt 5)
| MapKey | Staty (plik:linia) |
|---|---|
| `AT_Icon_Lacerating` | `AT_Lacerating_Base` (Spell_Projectile.txt:18), `AT_Lacerating_I` (Passive.txt:50) |
| `AT_Icon_Lacerating_Bleed` | `AT_Lacerating_Bleed` (Spell_Projectile.txt:41), kontener `AT_Lacerating` (dziedziczy, bez własnego Icon), `AT_BLEEDING_I` (Status_BOOST.txt:21), `AT_BLEEDING_II` (dziedziczy) |
| `AT_Icon_Lacerating_Poison` | `AT_Lacerating_Poison` (:52), `AT_POISONED_I` (Status_BOOST.txt:47), `_II` (dziedziczy) |
| `AT_Icon_Lacerating_Burn` | `AT_Lacerating_Burn` (:63), `AT_BURNING_I` (:78), `_II` (dziedziczy) |
| `AT_Icon_Lacerating_Bane` | `AT_Lacerating_Bane` (:74), `AT_BANE_I` (:106), `_II` (dziedziczy) |
| `AT_Icon_Lacerating_Slow` | `AT_Lacerating_Slow` (:85), `AT_SLOWED_I` (:129), `_II` (dziedziczy) |
| `AT_Icon_Lacerating_Expose` | `AT_Lacerating_Expose` (:96), `AT_EXPOSED` (:151) |
| `AT_Icon_Moc` | `AT_Moc` (Passive.txt:63) |
| `AT_Icon_TrickShot` | `AT_TrickShot` (Passive.txt:70), `AT_Interrupt_TrickShot` (Interrupt.txt:12) |
| `AT_Icon_Tempo` | `AT_Tempo` (Passive.txt:5) |
- Bez zmian (vanilla `Action_Dash`): `AT_TricksShortRest` (ukryta), `AT_Debug_SpendTrick`, `AT_Debug_Unlock`.
- Kontrola: 17 wpisów `AT_Icon_*` w statach, każdy ma klucz w `AT_Icons.lsx`; nieużytych kluczy 0.

### Build
- Zainstalowany 23:48, pak 1 832 372 B, 70 plików (`list-package`): atlas, `GUI/AT_Icons.lsx`, `Content/[PAK]_ArrowTrickster/25fc6806-….lsf` (bez lsx), 40 DDS ikon, 6× Tricks.DDS (bez zmian), `GUI/metadata.lsf`.
- `metadata.lsf` po konwersji zwrotnej: 28 wpisów (8 dotychczasowych + 20 nowych: Tooltips 380 i Controller 144). TextureBank po konwersji zwrotnej zgodny ze źródłem.

### Niezweryfikowane (tylko test w grze rozstrzygnie)
1. Czy gra wczytuje atlas z naszym TextureBankiem (schemat 1:1 jak BM/DA/NB, ale nazwa folderu `[PAK]_ArrowTrickster` jest nasza). Objaw błędu: puste/różowe kwadraty albo ikony z vanilli w miejscach `AT_Icon_*`.
2. BC7 w folderach kontrolera: BM ma tam BC7 tylko w 2 z 20 plików; działa u nich, ale nie sprawdzałem w grze na padzie.
3. Pliki `AssetsLowRes` (192, 72) bez wpisów w metadanych, jak w BM. Czy gra ich używa przy niskiej rozdzielczości UI: niesprawdzone.
4. Tricks: warianty `Missing`/`Used` w MW są inaczej podbarwione (ciemniejsze). Narzędzie wstawia tam ten sam obraz co w wersji podstawowej; jak gra je wyświetla (kolor zużytego/brakującego punktu) nieustalone. Do decyzji autora, gdy pojawi się `AT_Icon_Tricks.png`.
5. Ikona pasywki ukrytej `AT_Lacerating_I` raczej nigdzie się nie pokaże (IsHidden); ustawiona zgodnie z zadaniem.

## 2026-11-26: weryfikacja ikon (A1–F2) i decyzje autora

### Wynik weryfikacji
- 18 z 20 punktów PASS, bez zmian w kodzie. Podglądy w `tmp/` (atlas wycięty wg UV, porównany z miniaturami źródeł; 64/72 px).
- Czysty build od zera: wygenerowane pliki bit w bit identyczne. Pak różni się tylko binarnym zapisem `metadata.lsf` (treść po konwersji do lsx identyczna), czyli zapis Divine nie jest deterministyczny.
- UUID atlasu: 0 trafień w UnpackedData (161 997 plików) i BG3Reference.

### Decyzje autora (wariant A w obu punktach FAIL)
1. **C1:** ikony kontrolera 144/72 zostają w BC7 (Blood Mage ma ten format w tych folderach w 2 z 20 plików).
2. **E4:** `metadata.lsf` bez wpisów `AssetsLowRes`, jak we wszystkich wzorcach (BM, NB, Duskblade, MW). Kryterium kontroli: 20 wpisów z `Assets/` dla ikon.

## 2026-11-26: wygląd kontenera Laceratinga (decyzja autora)

### Wynik testu
- Kontener działa poprawnie: bez wyboru wariantu nie da się strzelić.
- Problem wizualny: kontener dziedziczył nazwę i ikonę z `AT_Lacerating_Bleed`, więc na pasku były dwie „Krwawe rany” (kontener i pierwszy wariant).

### Zmiana (zainstalowane 00:16, pak 1 832 438 B)
- `AT_Lacerating` dostał własne `Icon "AT_Icon_Lacerating"`, `DisplayName` `h4eb4d20f…` („Rozdzierająca strzała”) i `Description` `hcd5f6c2…` (opis ogólny z „wybrany negatywny efekt”). Uchwyty są już w EN i PL (używa ich `AT_Lacerating_Base`), lokalizacja bez zmian.
- Mechanika bez zmian: efekty i `SpellRoll` nadal dziedziczone z `AT_Lacerating_Bleed`.
- Wzorzec: vanilla `Projectile_EnsnaringStrike_Container` dziedziczy z wariantu, a ma własne `DisplayName` (`Shared/.../Spell_Projectile.txt:443,449`). Własnego `Icon` w kontenerze vanilla tam nie ma, ale ten sam układ działał u nas w paku 23:15.
- Pozostałość: `TooltipStatusApply` nadal pochodzi z Bleed, więc tooltip kontenera może pokazywać „nakłada Krwawą ranę”. Zostawione bez zmian.

### Do sprawdzenia w grze (pełny restart)
1. Na pasku „Rozdzierająca strzała” z ikoną `AT_Icon_Lacerating`, a po rozwinięciu 6 wariantów, w tym tylko jedna „Krwawa rana”.
2. Strzał bez wyboru wariantu nadal niemożliwy, warianty działają jak dotąd.

### Wynik testu (pak 00:16)
- Autor: „wszystko działa”. Kontener i ikony skilli potwierdzone w grze.
- **ZAMKNIĘTE:** kontener Laceratinga i ikony skilli (test paku 00:16). Plan B (6 osobnych skilli zamiast kontenera, wpis z 23:29) niepotrzebny.

## 2026-11-26: ikona Tricks i Tempo

Zakres: tylko grafika zasobu Tricks i ikona Tempo, porządki w planie testów. Mechanika, staty, lokalizacja i `ActionResourceDefinitions` bez zmian (ścieżki `Tricks.DDS` te same).

### Zmiany
- **Tempo:** `art/icons/AT_Icon_Tempo.png.png` → `AT_Icon_Tempo.png` (nowa grafika autora, klepsydra). 2048×2048, RGB, bez alfy, jak pozostałe 9 ikon skilli.
- **Źródło Tricks:** `art/icons/AT_Icon_Tricks.png`, 2048×2048 **RGBA** (pik, przezroczyste tło, krycie 24%; zasoby MW: 10–30%). Pierwsza wersja autora była RGB bez alfy; autor podmienił ją na wersję bez tła.
- **Parametry plików (pomiar nagłówków, identyczne z SoulEssence w MW i z poprzednimi kopiami):**

| Plik `GUI/…/Tricks.DDS` | Rozmiar | Format | Mipmapy | Bajty | Wariant |
|---|---|---|---|---|---|
| `Assets/Shared/Resources` | 48 | DXT5 | 6 | 3 248 | baza |
| `Assets/Shared/Resources/Highlight` | 48 | DXT5 | 6 | 3 248 | baza |
| `Assets/Shared/Resources/Used` | 48 | BC7 sRGB (DXGI 99) | brak | 2 452 | szarość |
| `Assets/Shared/Resources/Missing` | 48 | BC7 sRGB (DXGI 99) | brak | 2 452 | szarość |
| `Assets/CC/icons_resources` | 128 | DXT5 | 8 | 22 000 | baza |
| `Assets/ActionResources_c/Icons` | 80 | DXT5 | 7 | 8 768 | baza |

- **Relacja Used/Missing do bazy zmierzona na MW (14 zasobów, `Shared/Resources`):** Used i Missing zawsze bit w bit identyczne; nasycenie spada do ~0 (0,00–0,34, zwykle < 0,1); jasność **nie spada** (×0,8–×1,73, mediana ×1,18); alfa ta sama. Wniosek: w MW to odbarwiona kopia bazy, nie przyciemniona. Uwaga: dotychczasowa kopia `SoulEssence/Used` w MW to w ogóle plik `AetherCharge/Used` (ten sam hash), więc wcześniejsza notatka „MW Used/Missing ciemniejsze” (25.11, pkt 4 „Niezweryfikowane”) była błędna.
- **Decyzja autora:** Used = Missing = skala szarości (Rec.709), jasność ×1,0, alfa bez zmian. Pozostałe 4 pliki = obraz bazowy.
- **`tools/png_to_skill_icons.py`:** tabela `TRICKS` z kolumną wariantu (`base`/`gray`), `GRAY_GAIN = 1.0`. Skalowanie obrazów z alfą na alfie premultiplikowanej (pod przezroczystością źródło ma szary kolor ~140, bez tego byłaby szara obwódka); obrazy nieprzezroczyste skalowane jak dotąd. Hash źródła Tricks w `art/icons/.generated.json` (jak przy innych ikonach).
- **Koder BC7, opcja `alpha_aware` (tylko Tricks):** pierwszy build dał w Used/Missing ziarnistą krawędź (PSNR alfy 19 dB, max błąd 211/255, 129 pikseli z alfą poza kształtem). Przyczyna: tryb 6 pisany pod nieprzezroczyste ikony skilli. Poprawka: kolor pikseli prawie przezroczystych wypełniany średnią bloku, błąd koloru ważony alfą, waga alfy 16. Wynik: alfa 44,9 dB, max błąd 13, widoczny RGB 32,8 dB (baza DXT5: 40,1 / 30,0 dB); 101 pikseli poza kształtem z alfą ≤ 5/255 (niewidoczne). Ikony skilli i atlas idą starą ścieżką: po przebudowie 40 DDS skilli, atlas i 4 pliki Tricks DXT5 bit w bit bez zmian, zmieniły się tylko Used/Missing.
- **Lista „Przed wydaniem”:** punktu o kopii SoulEssence na niej nie było (listy: ta sekcja „Do usunięcia przed wydaniem” z 25.11 i `raport_warstwa1_playtest.md` pkt 7, obie tylko DEBUG). Zdanie w „Decyzjach” z 25.11 (ikony tymczasowe) zostawione jako historia; od tego wpisu `Tricks.DDS` to grafika autora.

### Build (zainstalowane 00:39, pak 1 838 070 B)
- `list-package`: 70 plików, nazwy i rozmiary identyczne z pakiem 00:16 (1 832 438 B; DDS mają stały rozmiar, różnica +5 632 B to kompresja nowej treści).
- 6× `Tricks.DDS` z nowymi hashami (SHA-1): Shared/Resources i Highlight `e7244fee7605…`, Used i Missing `52ced2aee0b2…`, CC `4c944acce738…`, ActionResources_c `aaaaf0a07ca9…` (wcześniej `887c1d…`, `a3e0b8…`, `95f842…`, `9e6f29…`). Sprawdzone na plikach wypakowanych z zainstalowanego paku.
- `AT_Icon_Tempo`: atlas `7a1c2a1f2418…` (wcześniej `0f681454d7b0…`), komórka 8 (0,1) vs źródło 64 px: średnia różnica 3,1 (sama kompresja); 4 DDS Tempo (380/192/144/72) z nowymi hashami. `AT_Icons.lsx` bez zmian (kolejność i UV te same).
- `metadata.lsf`: generowany z nagłówków DDS, które są identyczne jak wcześniej, więc wpisy Tricks się nie zmieniły (po konwersji do lsx: 10 linii z `Tricks`; liczby sprzed buildu nie porównywałem).
- Podglądy do kontroli: `tmp/tricks_baza_used_missing_x6.png` (baza / Used / Missing, na ciemnym i jasnym tle), `tmp/tricks_CC128_ActionRes80_x3.png`, `tmp/tempo_atlas_vs_zrodlo_x5.png` (komórka atlasu | źródło), `tmp/mw_wzorzec_ShadowguardCharge.png` (wzorzec MW), `tmp/tricks_prototyp_tlo_i_warianty.png` (prototyp z pierwszą wersją źródła, nieaktualny).

### Ryzyka
- Szary pik na ciemnym pasku ma niski kontrast (jasność 0,30, bo baza to ciemny fiolet). W MW zasoby są jaśniejsze (0,4–0,8). Jeśli zużyty punkt będzie słabo widoczny: `GRAY_GAIN` > 1 (jedna liczba w narzędziu).
- Used = Missing (jak w MW): rozróżnienie zużytego i brakującego punktu zależy od UI gry, nie od tekstury.

### Do sprawdzenia w grze (NOWA postać, pełny restart gry)
1. Rapier założony, longbow w plecaku.
2. Ticki Krwawej rany, Toksyny i Rozżarzenia na początku tury celu (I: 1k4, II: 2k4), ile ticków do wygaśnięcia.
3. Tricks między końcem mojej tury a początkiem następnej rośnie najwyżej o +1.
4. Podstępny strzał „Tak”: 1k6 kłute trafia wroga.
5. Ikona Tricks na pasku zasobów: pełny, zużyty i brakujący punkt są wizualnie rozróżnialne.
6. Ikona Tempo w karcie postaci = nowa grafika.

## 2026-11-26: warstwa 2b

Zakres: AoE (Trick Volley), Tarcza ze sztuczek, Sleight of Hand, Szybkie sztuczki I, Echo Arrow I, Ace, Splitting Shot, Aimed Shot. Bez zmian zachowania 2a. Praca: Faza 0 research (4 agentów; R4 przerwany limitem API, dokończony przez orkiestratora), Faza 1 infrastruktura, Faza 2 implementacja (4 agentów w `_staging/I1..I4`), integracja sekwencyjna, Faza 3 przegląd (2 agentów), Faza 4 build. Materiały robocze: `_staging/` (research, fragmenty, recenzje `review_P1.md`, `review_P2.md`).

### Infrastruktura (Faza 1)
- **Układ plików:** dopisywanie do plików wg typu + nowe `Spell_Target.txt` (Volley) i `Spell_Shout.txt` (Sleight, powrót Echa). Powód: w vanilli i modach referencyjnych 0 przypadków `using` do wpisu z innego pliku tego samego moda (skrypt na MW, NB, DA, vanilla Shared). Wpis z `using "AT_..."` zawsze w pliku rodzica.
- **LevelMap `AT_MocHalf`** (UUID w rejestrze): 1k4 (1–8), 2k4 (9–16), 3k4 (17–20).
- **„Wydano Tricka”** (koncept pkt 3): status zdarzenia `AT_TRICK_SPENT` (czas 0). Nakłada go ukryta `AT_TrickSpent_Track` (poz. 1, oba wiersze: `OnCast` + `HasUseCosts('Tricks', true)`, wzorzec MW `Passive.txt:289-291`) oraz Trick Shot (`ApplyStatus(OBSERVER_OBSERVER,AT_TRICK_SPENT,100,0)` w `Properties`, wzorzec GustavDev `Interrupt.txt:8`). Słuchacz: `OnApplyFunctors` (Tarcza). Odrzucone: `OnActionResourcesChanged` (odpala też przy przywracaniu), `OnInterruptUsed` (zero wzorców). Dopisek w Trick Shocie nie zmienia jego obrażeń ani kosztu.
- `AT_ACE_MARK` (wzorzec TRUE_STRIKE), `AT_AIMED_ROOTED` (wzorzec SENTINEL/RECKLESS_ATTACK, nazwa „Pewny cel”, bo „Unieruchomienie” = vanilla Restrained).
- **`tools/check_mod.py`** (nowe): loca EN = PL = Public; SpellId Trick Shota istnieją; spell AT_ z rzutem Attack poza listą = WARN; każdy `SpellId('AT_…')` istnieje; listy Ace = lista Trick Shota; Szybkie sztuczki obejmują każdy spell z listy z kosztem akcji (i tylko takie); ikony (atlas albo vanilla, cache `tools/.cache/vanilla_icons.txt`); UUID unikalne i w rejestrze; listy „mój debuff” identyczne; prefiksy; duplikaty; referencje AT_ (using, statusy, UnlockSpell, ContainerSpells, PassivesAdded, LevelMapValue); komentarz wewnątrz wpisu = FAIL. Uruchamianie: `python -I tools/check_mod.py`.
- Narzędzia orkiestratora: `tools/add_loca.py` (dopisuje uchwyty do EN i PL z TSV), `tools/integrate.py`, `tools/prog_add.py`, `tools/spellid_add.py`.

### Skille (wpis per skill, kolejność integracji)
Kolejność: Sleight, Aimed, Tarcza, AoE, Echo, Ace, Szybkie, Splitting (Aimed przed Tarczą, bo I2 wrócił później; skille niezależne). Po każdym: `check_mod.py` PASS + build kontrolny.
1. **Sleight of Hand** (`AT_Sleight`, Shout, poz. 3 przez `AT_Sleight_I`): akcja dodatkowa, `Cooldown OncePerCombat`, `Requirements "Combat"`, `RestoreResource(SELF,Tricks,max(1,CharismaModifier),0)`. Animacja/efekty Shout_ActionSurge. Plan B (progi Cha) zakomentowany w `Spell_Shout.txt`. Koszt 0 → nie wywołuje „wydano Tricka”.
2. **Aimed Shot** (`AT_Aimed`, poz. 5 przez `AT_Aimed_I`): `ActionPoint:1;Tricks:2;Movement:3`, `OncePerTurn`, `MainRangedWeapon+Level+DexterityModifier` Piercing, pełna Moc, kara `IF(SpellId('AT_Aimed')):RollBonus(RangedWeaponAttack,-2)` w pasywce rangi, `AT_AIMED_ROOTED` w `SpellProperties` (trafienie i pudło). Animacja/efekty vanilla Sneak Attack dystansowy.
3. **Tarcza ze sztuczek** (`AT_ShieldOfTricks` znacznik, poz. 2; `AT_SHIELD_TEMPHP`): `TemporaryHP(max(1,DexterityModifier))`, własny StackId, Overwrite, `RemoveConditions not HasTemporaryHP()`. Słuchacz w `AT_TRICK_SPENT`: `IF(HasPassive('AT_ShieldOfTricks')):ApplyStatus(AT_SHIELD_TEMPHP,100,-1)` (bez encji = właściciel; wzorzec TIDES_OF_CHAOS_TECHNICAL).
4. **Trick Volley** (`AT_Volley` kontener typu Target, warianty `AT_Volley_BloodMist` (domyślny), `AT_Volley_Rot`, baza `using "Target_Volley"`, poz. 2 przez `AT_Volley_I`): promień 4, Akcja + 1 Trick, `max(1,MainRangedWeapon-DexterityModifier)` Piercing, `AT_MocHalf`, debuffy I→II jak Lacerating, krytyk 19 przez `IF(SpellId(...)):ReduceCriticalAttackThreshold(1)` w pasywce rangi.
5. **Echo Arrow I** (`AT_Echo`, poz. 4 przez `AT_Echo_I`): strzał (pełna Moc) nakłada `AT_ECHO_MARK` (cel, TickingWithSource, czas 2) i `AT_ECHO_OWNER` (siebie, StartTurn, czas 1). Po TimeOut: `UseSpell(AT_Echo_Return,true,true,true)` (Shout, 30 m, cele z moim znacznikiem): `MainRangedWeapon/2`, odświeżenie/wzmocnienie moich debuffów, bez Mocy, bez rzutu, bez zwrotu.
6. **Ace** (`AT_Ace` widoczna, `AT_Ace_Miss` ukryta, `AT_ACE_PRIMED` ukryty, poz. 4): pudło skillem AT_ → znacznik (+PRIMED, gdy cel ma mój debuff); mój atak w oznaczony cel zdejmuje znacznik; zwrot 1 Tricka tylko przy trafieniu skillem AT_, z PRIMED i moim debuffem. Listy SpellId = lista Trick Shota (4 kopie).
7. **Szybkie sztuczki I** (`AT_QuickTricks`, przełącznik, poz. 3; `AT_QUICK_USED`): wzorzec MW AethericHaste, `UnlockSpellVariant(<lista 17 SpellId>, ModifyUseCosts(Add,Tricks,1,0), ModifyUseCosts(Replace,BonusActionPoint,1,0,ActionPoint), ...)`, raz na turę przez status w `EnabledConditions`, własny `ToggleGroup`.
8. **Splitting Shot** (`AT_Split` kontener, warianty `AT_Split_2..5` (domyślny 2), skoki `AT_Split_Hop1..4`, poz. 5 przez `AT_Split_I` + `AT_Split_Track`): łańcuch wzorem Honour EnnervationRay, spawn tylko w `SpellSuccess` (pudło przerywa), skok 9 m tylko na wrogów, znacznik `AT_SPLIT_HIT`, nośniki `AT_SPLIT_CARRY_*` (max 2, priorytet Krwawa rana > Toksyna > Rozżarzenie > Niedola > Okulawienie > Odsłonięcie), `AT_MocHalf` na każdym trafieniu.

### Przegląd (Faza 3) i co z nim zrobione
| ID | Znalezisko | Działanie |
|---|---|---|
| P1 F-01 | Splitting: przeniesiony debuff nie wzmacniał się I→II na celu, który już go miał (koncept pkt 4) | **Poprawione**: gałąź II przed I jak w Laceratingu (20 zamian w 4 skokach) + opisy EN/PL |
| P1 F-02 | Ace wymaga mojego debuffu też w chwili pudła (PRIMED) | **Do potwierdzenia**: pełna zgodność = zwrot w `SpellSuccess` skilli, czyli zmiana Laceratinga (2a, warunek STOP). Opis EN/PL opisuje obecną regułę |
| P1 F-13 | EN „Trick cost: costs N Tricks” | **Poprawione** |
| P1 F-03/04/10/14 i inne | poziom przenoszonego debuffu, Echo bez Mocy, `AT_SPLIT_HIT` do końca tury, Aimed Dex 2× i poziom postaci | Do potwierdzenia (tabela niżej) |
| P2-01 | `HasUseCosts('Tricks')` może nie widzieć dopłaty Szybkich sztuczek | **Poprawione**: `HasUseCosts('Tricks', true)` (wzorzec MW `Passive.txt:290`) |
| P2-02 | Ace zwraca za każdy cel Salwy / skok Splittinga; Splitting 2 (0 Tricks) daje darmowy znacznik | Do potwierdzenia (nie pętla nieskończona; ograniczają akcje i wymóg pudła). Gotowa poprawka „raz na turę” w `review_P2.md` |
| P2-03 | Zasób `Tricks` bez prefiksu `AT_` | **Bez zmian**: zasób z warstwy 1, rename = ryzyko dla save'a (warunek STOP). Żaden mod referencyjny nie używa „Trick” (koncept pkt 1). Do decyzji autora przed wydaniem |
| P2-04 | `MainRangedWeapon/2` w Shoucie z UseSpell może dać 0 | Test w grze; plan B w `_staging/I4/risks.md` |
| P2 drobne | Echo/Aimed/1. cel Splittinga celowalne w sojusznika (jak Lacerating), `AT_TEMPO_ATTACKED` bez `SG_RemoveOnRespec` (warstwa 1), przełącznik gaśnie po każdym rzucie, debug w progresji | Bez zmian, zgodne z 2a / warstwą 1 / znane |

### Decyzje robocze do potwierdzenia przez autora
| # | Temat | Robocze |
|---|---|---|
| 1 | Nazwy PL | Salwa sztuczek, Krwawa mgła, Zgnilizna, Strzała echa, Powrót echa, status „Echo”, Rozszczepiony strzał, Wymierzony strzał, status „Pewny cel”, **Szybka ręka** (Sleight; „Zwinne dłonie” = umiejętność gry), Szybkie sztuczki, Tarcza ze sztuczek, As w rękawie. Uwaga: „Sztuczka/Sztuczki” w grze = Cantrip; alternatywy „Salwa trików”, „Szybkie triki”, „Tarcza z trików” |
| 2 | EN „Sleight of Hand” | = nazwa umiejętności vanilli (2 wystąpienia w english.xml) |
| 3 | Aimed | Dex liczony 2× (wzór DA bez Str: `MainRangedWeapon` już zawiera mod); `Level` = poziom postaci, nie klasy |
| 4 | Volley | obrażenia `max(1,MainRangedWeapon-DexterityModifier)` (bez wzorca w vanilli); domyślny wariant Krwawa mgła; cele jak vanilla (wrogowie i neutralni) |
| 5 | Echo | powrót bez Mocy i bez efektów broni; pudło Echem = brak powrotu; dwa Echa w turze = jeden powrót; promień 30 m |
| 6 | Splitting | skok 9 m; domyślny wariant 2 cele; pełna kość broni + `ExecuteWeaponFunctors` na każdym skoku; Trick Shot i Ace na każdym skoku; przeniesienie na poziomie I (II, gdy cel już ma); priorytet 2 z wielu stały; drugi Splitting w tej samej turze omija cele pierwszego |
| 7 | Ace | znacznik znika po każdym moim ataku w cel (też zwykłym); pudło skillem odświeża; zwrot tylko za skille AT_; wymaga debuffu w chwili pudła (F-02); podwójny zwrot Lacerating + Ace (+1 na strzale, cykl bilans 0); zwrot za każdy cel AoE/skok (P2-02) |
| 8 | Sleight | tylko w walce |
| 9 | Szybkie sztuczki | dostępne przy ≥1 Tricku i wolnej akcji dodatkowej; własna grupa przełączników (nie wyłącza Metamagii) |
| 10 | Tarcza | minimum 1 temp HP przy modzie Zr ≤ 0; własny StackId (nie zdejmuje Armor of Agathys) |

### Ryzyka „tylko test w grze” (top)
1. Kolejność zdarzeń: Splitting (nośnik nałożony w `SpellSuccess` widoczny przy lądowaniu skoku, `context.Source` w skoku = strzelec), Ace (OnAttack vs SpellSuccess). Plan B Splitting: warianty skoku per kombinacja (~88 wpisów, generator `_staging/I3/gen_i3.py`).
2. Volley bez flagi `IsAttack` (jak vanilla): czy Trick Shot i Ace ją widzą; ile okienek Trick Shota na jeden rzut.
3. `UseSpell` z `OnRemoveFunctors` (Echo) i `MainRangedWeapon/2` w Shoucie bez broni w ręce animacji.
4. Tarcza: czy ponowne nałożenie (Overwrite) przywraca pełne temp HP; dwa źródła temp HP naraz.
5. `RestoreResource` z `max(1,CharismaModifier)` (Sleight), `ModifyUseCosts` a `DualWieldingUseCosts` (ręczne kusze), Szybkie sztuczki: blokada nakładana przy rzucie, przełącznik po zwykłym ataku.
6. Długość pola `SpellSuccess` wariantów Splittinga: 4717 znaków (najdłuższe w vanilli 4077).

### Ikony tymczasowe (vanilla) i brakujące grafiki autora
| Stat | Ikona vanilli | Docelowa grafika autora |
|---|---|---|
| Volley (kontener, baza, ranga) | `Action_Multiattack_Volley` | `AT_Icon_Volley` |
| Krwawa mgła / Zgnilizna | `Action_HamstringShot` / `Action_Mag_PoisonMist` | `AT_Icon_Volley_BloodMist` / `AT_Icon_Volley_Rot` |
| Echo, powrót, ranga | `Action_ArcaneArcher_SeekingArrow` | `AT_Icon_Echo` (opcjonalnie `AT_Icon_Echo_Return`) |
| status Echo | `Item_ARR_Arrow_Of_Ricochet` | `AT_Icon_Echo_Mark` |
| Splitting (wszystkie) | `Item_ARR_Arrow_Of_Ricochet` | `AT_Icon_Splitting` |
| Aimed | `PassiveFeature_Sharpshooter_AllIn` | `AT_Icon_Aimed` |
| Pewny cel | `PassiveFeature_Sentinel_ZeroSpeed` | (opcjonalnie) |
| Tarcza / status | `Spell_Abjuration_ArmorOfAgathys` / `statIcons_MAG_TemporaryHP` | `AT_Icon_ShieldOfTricks` |
| Ace / As w rękawie | `Spell_Divination_TrueStrike` | `AT_Icon_Ace` |
| Sleight | `PassiveFeature_FastHands` | `AT_Icon_Sleight` |
| Szybkie sztuczki / status | `Skill_Sorcerer_Passive_Metamagic_QuickenedSpell` | `AT_Icon_QuickTricks` |

### Build (zainstalowane 09:21, pak 1 866 661 B)
- `list-package`: 72 pliki (poprzednio 70: doszły `Stats/Generated/Data/Spell_Shout.txt` i `Spell_Target.txt`), 1 838 070 B → 1 866 661 B. `_staging/` nie trafia do paku (`build.ps1` kopiuje tylko `Mods` i `Public`).
- Pak rozpakowany po instalacji: poprawki P2-01, F-01 i opisy EN obecne.
- Stan: 75 wpisów stats, 133 uchwyty EN = PL = Public, 21 SpellId w Trick Shocie, `check_mod.py` PASS.

## 2026-11-26: zawieszenie wczytywania 2b, bisekcja

**Objaw (autor):** od buildu 2b gra zawiesza się na 80–90% wczytywania, 2 razy z rzędu (przy starcie i przy nowej grze). Logika 2a nietknięta we wszystkich krokach.

**Kopia:** `backup/ArrowTrickster_2b_broken.pak` (1 866 661 B, build 09:21) + źródła `backup/src_2b_broken/` (Public, Mods) do przywracania między krokami. Kopia poza folderem Mods gry, żeby gra nie wczytała dwóch paków o tym samym UUID.

**Podejrzani (kolejność bisekcji):**
- A) jedyny znak spoza ASCII w Stats: `ł` w komentarzu `Passive.txt:75`;
- B) Splitting: 4 hopy z `SpellSuccess` po 4718 znaków (`Spell_Projectile.txt:209/228/247/266`), jedyne linie > 4000;
- D) Volley, potem Echo.

`check_mod.py` dostał 2 kontrole: znak spoza ASCII w Stats = FAIL, linia > 4000 znaków = WARN.

| Krok | Zmiana | Build | Wynik w grze |
|---|---|---|---|
| A | `Passive.txt:75`: „dopłata” → „doplata” (Stats w 100% ASCII, sprawdzone w zainstalowanym paku) | 11:33, 1 866 661 B, check_mod PASS (4× WARN > 4000) | **nadal wisi** na 90% przy starcie gry → znak nie był przyczyną (poprawka zostaje) |
| B | A + wycięty cały Splitting (`tools/cut_feature.py '^AT_(Split\|SPLIT_)'`): 19 wpisów (AT_Split_Base/_2.._5/kontener/Hop1..4, AT_Split_I, AT_Split_Track, AT_SPLIT_HIT, 6× AT_SPLIT_CARRY_*), 9 SpellId z list Trick Shota / Ace ×3 / Ace_Miss / Szybkich sztuczek ×2, `AT_Split_I;AT_Split_Track` z poz. 5, 19 uchwytów EN+PL. Reszta bez zmian (diff z `backup/src_2b_broken/`). | 11:41, 1 860 327 B, 56 wpisów, 114 uchwytów, check_mod PASS (0× WARN), 0 wystąpień `AT_Split` w zainstalowanym paku | **działa**: gra się wczytuje → przyczyna w Splittingu |
| C | Splitting przywrócony z kopii, A ponowione. Logika nośników (6 segmentów, ok. 4270 znaków) wyjęta z `SpellSuccess` `AT_Split_2..5` do 2 ukrytych pasywek `AT_Split_Carry1` (Krwawa rana..Okulawienie, 2454 znaki) i `AT_Split_Carry2` (Odsłonięcie) w kontekście `OnAttack`, warunek: trafienie + `SpellId('AT_Split_2..5')`. Wzorzec kontekstu: `AT_Ace_Miss` (OnAttack, `HasAnyStatus(...,context.Target,context.Source)` w StatsFunctors, potwierdzony w grze). `SpellSuccess` wariantów: 4717 → 420 znaków. Obie pasywki w `PassivesAdded` poz. 5. Najdłuższa linia w Stats: 2605 znaków. | pak tylko z C: `backup/ArrowTrickster_C_only.pak` (1 866 851 B) + źródła `backup/src_C_only/`. Zainstalowany jest pełny build z poprawkami po teście (wpis niżej). | czeka na test |

**Hipoteza (do potwierdzenia testem C):** zbyt długa pojedyncza wartość `data` zawiesza wczytywanie (80–90%). Najdłuższa linia w vanilli ma 4078 znaków (`Shared/.../Spell_Target.txt:5493`, SpellProperties), w modach referencyjnych 3189 (MW `Passive.txt:1181`), nasze miały 4718. To pasuje do bufora 4096 znaków. `check_mod.py` ostrzega od 4000 (WARN, z zapasem). Jeśli C potwierdzi, podniosę to do FAIL.

**Jeśli pełny build zawiesza grę:** podmień pak na `backup/ArrowTrickster_C_only.pak` (skopiuj jako `ArrowTrickster.pak` do folderu Mods). Działa → winna jest któraś zmiana z wpisu poniżej, nie Splitting. Wisi → Splitting ma drugi problem poza długością (następny krok: wyciąć same skoki `AT_Split_Hop*`).

## 2026-11-26: decyzje autora po teście 2b (poz. 8) i zmiany

**Kontekst testu:** postać Zr 15 / Cha 12, czyli pula bez bonusu z modów i +2 do trafienia, do tego nadmierne obciążenie. Wnioski o ekonomii Tricków są z dolnej granicy.

**Potwierdzone w grze:**
- Salwa: sama kość broni, Moc połowiczna 1k4, debuffy I→II.
- Szybka ręka: zwrot, blokada w walce, zużywa akcję dodatkową.
- Ace: znika po trafieniu, nie nakłada się zwykłym atakiem.
- Echo odświeża debuffy.
- Tempo +1.
- Tarcza widoczna w stanach postaci.
- Awans do poz. 8.

**Do sprawdzenia w następnym teście:**
- Zgnilizna: zgłoszone 0 kłutych i 0 Mocy przy 4 obrażeniach od trucizny. Kod jest identyczny z Krwawą mgłą, więc prawdopodobnie było to pudło (trucizna z poprzedniego trafienia).
- Tarcza się nie sumuje.
- Wymierzony strzał: Pewny cel, raz na turę, Moc pełna.

### Zmiany w tym buildzie
| # | Decyzja autora | Wykonanie | Wzorzec / pewność |
|---|---|---|---|
| 1 | Bisekcja krok C | wyżej (tabela bisekcji) | `AT_Ace_Miss` (moda, potwierdzony w grze) |
| 2 | Echo: powrót zadaje 0 obrażeń | `AT_Echo_Return`: `DealDamage(MainRangedWeapon/2,MainRangedWeaponDamageType)` + `TooltipDamageList`. Opisy EN/PL bez „jako kłute”. | plan B R-E6 z `_staging/I4/risks.md`. **Jeśli dalej 0:** stała kość `1d6` Piercing (następny build). |
| 3 | Ekran awansu bez skilli 2b | **Robocza decyzja, do potwierdzenia przez autora:** zamiast wierszy ProgressionDescriptions skille idą przez `AddSpells(<SpellList>)` w `Selectors` poz. 2–5 (4 nowe SpellListy w `Lists/SpellLists.lsx`, UUID w rejestrze), a `UnlockSpell` usunięty z `AT_Volley_I`, `AT_Sleight_I`, `AT_Echo_I`, `AT_Aimed_I`, `AT_Split_I`. Pasywki rang zostają (Aimed: kara, Volley: próg krytyka, reszta: puste znaczniki pod rangi II/III). Lacerating (2a) bez zmian. | ProgressionDescription opisuje tylko **boosty z węzła progresji** (Type: ActionResource, Proficiency, UnlockSpellVariant…). W vanilli i 5 modach referencyjnych nie ma żadnego wiersza dla `UnlockSpell` z pasywki. Spelle na ekranie awansu we wszystkich modach referencyjnych idą przez `AddSpells` (Duskblade `Progressions.lsx`: `AddSpells(890c2089-…)`, MW 28×, NB 9×). Pewne. |
| 4 | Tarcza: bez DisableOverhead | `AT_SHIELD_TEMPHP` `StatusPropertyFlags "DisableCombatlog"` | — |
| 5 | Tempo +1 → +2 (pokrętło playtestu) | `AT_Tempo`: `RestoreResource(Tricks, 2, 0)`. Opis EN „regain 2 Tricks”, PL „odzyskujesz 2 triki”. | — |
| 6 | Aimed: kara −2 → −1 (rangi −1 / 0 / 0, III do ustalenia) | `AT_Aimed_I`: `RollBonus(RangedWeaponAttack,-1)`, opisy EN/PL „-1” | — |
| 7 | Szybkie sztuczki ranga I: bez akcji i bez akcji dodatkowej, tylko +1 Trick, raz na turę | `UnlockSpellVariant(<lista>, ModifyUseCosts(Add,Tricks,1,0), ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint), ModifyIconGlow(), ModifyTooltipDescription())`. Z `EnabledConditions` usunięty wymóg akcji dodatkowej. Blokada raz na turę (`AT_QUICK_USED`) bez zmian. Opis EN/PL nowy. Rangi II/III = warstwa 3. | **Pewny wzorzec vanilli:** darmowy atak z Extra Attack, `Shared/.../Status_BOOST.txt:2696` `UnlockSpellVariant(ExtraAttackCheck(),ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint),…)`, a także Hide `Status_SNEAKING.txt:9` i MW `Passive.txt:873`. Zamiana kosztu na 0 tego samego zasobu (12 użyć w vanilli i referencjach); „usunięcia” kosztu jako osobnej operacji nie ma. |
| 8 | Przełącznik poza kategorią „Metamagia” | Usunięta flaga `MetaMagic` (zostaje `IsToggled;ToggledDefaultAddToHotbar;Highlighted`, własny `ToggleGroup`). | `MetaMagic` **nie jest potrzebny** do `UnlockSpellVariant`: vanilla `TAD_Freecast` `SharedDev/.../Passive.txt:3340` i `Manifestation_of_*` (:1168) działają bez niego. `ToggleOffContext "OnCastResolved"` bez MetaMagic: `MAG_MagicItemPoweredCast_Passive` `GustavDev/.../Passive.txt:3077`. Ryzyko: w jakiej kategorii księgi wyląduje przełącznik, zobaczymy w grze. |
| 9 | Trick Shot bez Salwy | Usunięte `AT_Volley`, `AT_Volley_BloodMist`, `AT_Volley_Rot` z `AT_Interrupt_TrickShot` (21 → 18 SpellId). `check_mod.py`: `TRICKSHOT_EXEMPT` = 3× Volley. Nadal wymagane na listach Ace i Szybkich sztuczek, których autor nie kazał zmieniać. | — |
| 10 | Debug: przywróć pulę | `AT_Debug_RestoreTricks` (Shout, `RestoreResource(SELF,Tricks,100%,0)`, bez kosztu, w walce i poza nią), nadawany przez `AT_Debug_Unlock`. Dopisany do listy „Do usunięcia przed wydaniem”. | `RestoreResource(SELF, Movement, 100%, 0)` `GustavDev/.../Passive.txt:1871` |
| 11 | Widoczność pasywek w „Cechach charakterystycznych” | `Properties "Highlighted"` dla `AT_Tempo`, `AT_Moc`, `AT_TrickShot`, `AT_ShieldOfTricks`, `AT_Ace`. Ukryte bez zmian. | Tak: vanilla Alert `Shared/.../Passive.txt:1962` ma `Highlighted`, podobnie ExtraAttack :747, FastHands :762, FightingStyle_Archery :820 (410× w Shared). |

**check_mod.py (nowe kontrole):**
- znak spoza ASCII w Stats → FAIL,
- linia > 4000 znaków → WARN,
- spelle z `SpellLists.lsx` istnieją,
- wyjątki Trick Shota.

**Build (13:24, zainstalowany):**
- pak 1 866 851 → 1 868 476 B, 73 pliki (doszedł `Lists/SpellLists.lsx`),
- 78 wpisów, 135 uchwytów EN = PL = Public, 18 SpellId w Trick Shocie, 41 UUID,
- check_mod PASS, 0× WARN,
- pak rozpakowany po instalacji: wszystkie zmiany obecne.

### Ryzyka tego buildu
- **Save / obecna postać (ważne):** spelle 2b dawała pasywka (`UnlockSpell`), teraz daje progresja (`AddSpells`). Postać, która już ma poz. 2–8, może po wczytaniu **stracić skille 2b z paska**, bo gra nie dokłada `AddSpells` za już zdobyte poziomy. **Respec u Withersa przed testem.** Bez SE nie da się tego obejść danymi.
- **C / nośniki:** pasywka OnAttack może się wykonać po obrażeniach. Jeśli 1. cel zginie od trafienia, a jego debuffy znikną razem z nim, skok może nie dostać debuffów. Test: zabij 1. cel Splittingiem, gdy ma Krwawą ranę, i sprawdź, czy skok ją dostaje.
- **Szybkie sztuczki:** wariant z kosztem akcji 0 jest pewny (Extra Attack). Niepewne jest tylko to, czy ikona świeci i czy przełącznik gaśnie po rzucie bez MetaMagic. Wzorzec jest z przedmiotów vanilli, nie z przełącznika klasy.
- **Echo:** `MainRangedWeaponDamageType` w Shoucie rzucanym ze statusu. Jeśli 0, plan B to `1d6` Piercing.
- **Balans:** Szybkie sztuczki bez kosztu akcji to dodatkowy skill na turę za 1 Trick, niezależnie od akcji dodatkowej (Szybka ręka nadal działa w tej samej turze). Przy Tempo +2 ekonomia jest wyraźnie hojniejsza. Zostawiam na playtest.

### Notatka do balansu przed warstwą 3 (bez zmian teraz)
W jednej turze na jednym celu da się nałożyć do 6 debuffów, część na poziomie II. Koncept mówi „debuffy są dodatkiem, nie osią”. Do rozważenia przed warstwą 3: limit debuffów na cel, krótszy czas trwania na II albo debuffy tylko z części skilli.

### Lista zmian do konceptu v3 (do akceptacji autora, konceptu nie edytowałem)
1. **Pkt 3, Źródła Tricks:** „Tempo: +1 na początku tury…” → „+2 (wartość playtestowa, pokrętło)”. Pkt 16 „Tempo w pierwszej turze walki: daje +1” → +2.
2. **Pkt 5, Aimed Shot:** „Kara do trafienia -2 → -1 → 0 z ewolucją” → „Kara -1 (ranga I) → 0 (ranga II) → 0 (ranga III, efekt do ustalenia)”.
3. **Pkt 5, Reguły ogólne, Typ akcji:** „Jedyna inna droga do bonusowej akcji to Szybkie sztuczki” przestaje być prawdą. Propozycja: „Szybkie sztuczki zdejmują koszt akcji (ranga I) albo zamieniają go na akcję dodatkową (ranga II)”.
4. **Pkt 6, Szybkie sztuczki:**
   - Opis „Następny skill rzucasz za bonusową akcję zamiast akcji, za +1 Trick” zastąpić tekstem: ranga I (poz. 3) = przyspieszony skill nie kosztuje akcji ani akcji dodatkowej, tylko +1 Trick, raz na turę. Ranga II (poz. 8) = drugie użycie w turze za akcję dodatkową + 1 Trick. Ranga III (poz. 16) = trzecie użycie.
   - Linię „Technicznie:” zmienić na `ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)` + `ModifyUseCosts(Add,Tricks,1,0)` (ranga I, wzorzec Extra Attack) i `Replace,BonusActionPoint,1,0,ActionPoint` (ranga II).
   - Dopisać: przełącznik bez MetaMagic (własna kategoria).
5. **Pkt 7, Ekonomia akcji:**
   - Poz. 3 „+1 bonusowa akcja (cel: Szybkie sztuczki, Sleight, Step)”: ranga I Szybkich nie zużywa akcji dodatkowej, więc trzeba przemyśleć cel tej premii (zostaje Sleight, Step i ranga II Szybkich od poz. 8).
   - Krzywa Showmana „poz. 3: 2 skille na turę (akcja + Szybkie)” zostaje liczbowo, zmienia się tylko źródło.
6. **Pkt 6, Trick Shot:** „Okienko przy każdym trafieniu, bez limitu” uzupełnić o wyjątek: „bez Salwy (AoE) — w grze okienko na każdy trafiony cel”. Lista wyjątków Trick Shota: Detonator (brak rzutu), Salwa (decyzja 2026-11-26).
8. **Pkt 3 (tabela kosztów) i pkt 5 (Splitting Shot):** koszt „0 za 2 cele, +1 za każdy kolejny” → „akcja + 1 Trick, zawsze maks. cele (5)”. Do opisu dopisać: każdy trafiony cel dostaje Okulawienie (I→II), a przenosi się do 2 pozostałych debuffów (decyzja 2026-11-26, wpis niżej).
7. **Pkt 15/16 (technika, opcjonalnie):** skille przez `AddSpells` w progresji (ekran awansu), pasywki rang jako znaczniki; limit długości wartości `data` (podejrzenie: ok. 4000 znaków zawiesza wczytywanie).

### Test tego buildu (skrót)
0. **Respec u Withersa** (patrz ryzyko save). Pełny restart gry. Gra się wczytuje? Jeśli nie → `backup/ArrowTrickster_C_only.pak` (opis wyżej).
1. **Ekran awansu:** poz. 2 Salwa, poz. 3 Szybka ręka, poz. 4 Strzała echa, poz. 5 Wymierzony + Rozszczepiony. Każdy skill jest na pasku dokładnie raz.
2. **Karta postaci, „Cechy charakterystyczne”:** Tempo, Moc, Trick Shot, Tarcza ze sztuczek, As w rękawie, Szybkie sztuczki.
3. **Splitting:** 3 cele, 1. cel z Krwawą raną i Toksyną → skoki dostają obie. Wariant z zabiciem 1. celu (ryzyko C).
4. **Echo:** powrót zadaje obrażenia (w logu typ broni, połowa).
5. **Szybkie sztuczki:**
   - przełącznik poza „Metamagią”;
   - włączony Lacerating zużywa 0 akcji i 0 akcji dodatkowej, Tricks −2;
   - drugi raz w turze szary;
   - przełącznik gaśnie po rzucie.
6. **Tarcza:** napis nad głową. Tempo +2. Aimed: szansa trafienia o ok. 5 pp niższa niż Lacerating.
7. **Trick Shot:** brak okienka po Salwie, nadal po Laceratingu, Echo, Aimed i Splittingu.
8. **Debug:** `[DEBUG] Restore Tricks` w walce i poza nią wypełnia pulę.
9. Zaległe: Zgnilizna (trafienie: kłute + Moc), Tarcza bez sumowania, Aimed (Pewny cel, raz na turę, Moc pełna).

## 2026-11-26: Splitting bez wariantów (decyzja autora) i zgłoszenia z gry

**Zgłoszenia:**
1. Wymierzonego strzału nie da się użyć.
2. Stopnie Splittinga są niepotrzebne: ma trafiać jak najwięcej wrogów.
3. Skok nie zawsze przechodzi na drugą osobę (wariant 2 cele).
4. Splitting „nakłada tylko wyssanie cechy: Zręczność”.

**Decyzje autora:**
- Splitting to jeden skill za akcję + 1 Trick, zawsze do 5 celów (1 + 4 skoki).
- Każdy trafiony cel dostaje własne Okulawienie (I, a II, jeśli już ma moje), a dodatkowo przenoszą się debuffy z 1. celu.

**Wykonanie:**
- Usunięte: kontener i warianty `AT_Split_2..4`.
- `AT_Split_5` → `AT_Split`: `ActionPoint:1;Tricks:1`, nazwa i opis główny, `TooltipStatusApply` Okulawienie, spawn `AT_Split_Hop4` → … → `Hop1`.
- Własne Okulawienie (wzorzec `AT_Lacerating_Slow`, gałąź II przed I) w `SpellSuccess` `AT_Split` i 4 skoków, po Mocy i obrażeniach. Moc połowiczna nadal liczy tylko debuffy sprzed trafienia.
- Przenoszenie: Okulawienie wypada z priorytetu, bo każdy cel i tak je dostaje. 2 przenoszone sloty idą na Krwawa rana > Toksyna > Rozżarzenie > Niedola > Odsłonięcie. Usunięty status `AT_SPLIT_CARRY_SLOW`.
- `AT_Split_Carry1/2` i `AT_Split_Track` mają warunek `SpellId('AT_Split')`.
- Listy Trick Shota / Ace / Szybkich sztuczek: usunięte `SpellId('AT_Split_2..5')`.
- 9 nieużywanych uchwytów usuniętych w EN i PL. Opis Splittinga EN/PL przepisany.
- Najdłuższa linia 2499 znaków. check_mod PASS, 73 wpisy, 126 uchwytów, 14 SpellId w Trick Shocie.

**Build:** 14:11, 1 866 940 B, zainstalowany. W rozpakowanym paku: 0× `AT_Split_5`, 0× `AT_SPLIT_CARRY_SLOW`.

**Diagnoza zgłoszeń:**
- **„Wyssanie cechy: Zręczność” nie pochodzi z moda.** To vanilla `TAD_DRAIN_ABILITY_DEXTERITY` (`SharedDev/.../Status_BOOST.txt`, moc kijanki Drain Ability), który postać nakłada przy trafieniu. Wcześniej Splitting nie miał własnego debuffu i tylko przenosił moje debuffy z 1. celu, więc na czystym celu nie nakładał niczego z moda. Od tego buildu nakłada Okulawienie.
- **Aimed nieużywalny:** koszt to `ActionPoint:1;Tricks:2;Movement:3` (Movement poprawny: vanilla 6× `Movement:3`, Death Archer `ActionPoint:1;Movement:3;`). Najbardziej prawdopodobne przyczyny:
  - (a) nadmierne obciążenie postaci testowej: brak ruchu, więc nie da się zapłacić 3 m;
  - (b) ruch już wydany w tej turze;
  - (c) mniej niż 2 Tricki;
  - (d) Aimed użyty w tej turze (raz na turę, a „Pewny cel” blokuje ruch, więc też kolejny Aimed).

  **Do sprawdzenia:** powód w tooltipie po najechaniu na szarą ikonę i pasek ruchu. Jeśli to obciążenie, a autor chce Aimeda bez ruchu, opcją jest usunięcie `Movement:3` (decyzja autora).
- **Skok nie zawsze przeskakuje:** kod skoku jest jak w Ennervation Ray (Honour) i Ricochet (vanilla). Możliwe przyczyny:
  - (a) skok rzuca na trafienie, a pudło przerywa łańcuch (decyzja robocza „pudło przerywa”; vanilla Ricochet przy pudle skacze dalej);
  - (b) brak innego wroga w promieniu 9 m od trafionego celu albo brak linii strzału z niego;
  - (c) cel nie jest `Enemy()` (neutralny);
  - (d) cel trafiony już w tej turze innym Splittingiem (`AT_SPLIT_HIT` do końca tury).

  **Do sprawdzenia w logu walki:** czy jest pudło skoku. Jeśli autor chce pewnych skoków, opcja to wzorzec Ricochet: `SpellFail` też spawnuje następny skok.

### Aktualizacja (14:20): łańcuch → rozszczepienie
**Zgłoszenie autora:** skok nie pudłował, a wróg stał tuż za celem, mimo to skoku nie było. Przyczyna jest więc w definicji skoku, nie w trafieniu ani w zasięgu.

**Różnice z działającymi łańcuchami:**
- Vanilla `Projectile_ArrowOfRicochet_*` (`Shared/.../Spell_Projectile.txt:2446-2486`), Honour `Projectile_EnnervationRay_*` (:20-74) i Death Archer `Projectile_DRC_Ricochet(_Splode)` (DA `Spell_Projectile.txt:160-200`) **nie mają flagi `IsAttack`**. Nasze skoki dziedziczyły ją z `AT_Lacerating_Base`.
- Death Archer nie robi łańcucha. Pierwszy strzał spawnuje 1 spell z `ProjectileCount "5"` (wiele strzał naraz z 1. celu) i ma flagę `IgnorePreviouslyPickedEntities` (DA :197).

**Robocza decyzja (do potwierdzenia przez autora):** wzorzec Death Archera.
- `AT_Split` po trafieniu spawnuje `AT_Split_Hop` z `ProjectileCount "4"`, czyli naraz do 4 innych wrogów w promieniu 9 m od 1. celu (razem do 5).
- Skok ma flagi `HasHighGroundRangeExtension;RangeIgnoreVerticalThreshold;IsHarmful;IgnorePreviouslyPickedEntities`, bez `IsAttack`.
- `AT_Split` ma te flagi + `IsAttack`.
- `AT_Split_Hop1..4` usunięte, `AT_Split_Hop` zastępuje je na listach Trick Shota, Ace i Szybkich sztuczek.
- Opis EN/PL: „po trafieniu rozszczepia się na maks. 4 innych wrogów w promieniu 9 m od 1. celu”.
- Liczba celów bez zmian (5), działa jak „jak najwięcej wrogów”. Pudło w 1. cel = brak rozszczepienia. Pudło jednej strzały rozszczepienia nie przerywa pozostałych.

**Ryzyka:**
- (a) Przy mniej niż 4 innych wrogach w zasięgu kilka strzał może trafić ten sam cel. Ma to blokować `IgnorePreviouslyPickedEntities` (wzorzec DA), nie mam potwierdzenia.
- (b) Ace działa w OnAttack z warunkiem `IsAttack()`, więc strzały rozszczepienia mogą nie liczyć się do Ace. Przy okazji zamyka to P2-02, czyli zwrot Ace za każdy skok.
- (c) Trick Shot przy strzałach rozszczepienia: do sprawdzenia.

**Build:** 14:20, 1 866 811 B, zainstalowany. check_mod PASS, 70 wpisów, 11 SpellId w Trick Shocie.

**Plan B, jeśli nadal nie rozszczepia:** spawn także w `SpellFail` (vanilla Ricochet) i `WeaponTypes "None"` jak w DA. Ostatecznie łańcuch wg vanilla Ricochet 1:1, bez statusu `AT_SPLIT_HIT` w warunku.

## 2026-11-26: zamknięcie 2b, przerwanie L3 w danych, decyzja o przejściu na Data + BG3SE

**Decyzja autora:** warstwy 3 w samych danych nie kończymy i nie integrujemy. Projekt przechodzi na architekturę Data + BG3SE (Lua). Showman, drabinka zwrotów i rangi II/III powstaną w Lua, a w danych zostają tylko elementy oznaczone jako DANE w `docs/raport_zamkniecia_2b.md` pkt 1c. To zadanie nie zawiera kodu Lua.

**Stan L3 w chwili przerwania:**
- research R1–R4 i `ROZSTRZYGNIECIA_F1.md` gotowe;
- I2 (drabinka) częściowy: 12 wpisów bez integration/risks/test;
- I1 pusty, I3 i I4 nie powstały (agenci zatrzymani limitem API ok. 16:00);
- przegląd P1/P2 nie wystartował.

Do modu nic z L3 nie trafiło.

### Poprawka 2b
- `Passive.txt:236` (`AT_Split_Track`): `"SpellId('AT_Split')\"` → `"SpellId('AT_Split')"`. Backslash przed zamykającym cudzysłowem mógł zepsuć parsowanie kolejnych wpisów (`AT_Split_Carry1/2`, `AT_Split_I`). Możliwe, że to część przyczyny „skok nie przechodzi” po 14:11, do sprawdzenia testem.
- Przeszukane wszystkie `Stats/*.txt`: innych uszkodzonych cudzysłowów brak.
- `tools/check_mod.py`: nowa kontrola FAIL, czyli backslash przed cudzysłowem i nieparzysta liczba cudzysłowów w linii `data`. Sprawdzona na kopii ze starym błędem.
- check_mod PASS (69 wpisów, 125 uchwytów, 11 SpellId w Trick Shocie, 41 UUID).

**Build:** 17:41, 1 866 491 B, zainstalowany. W rozpakowanym paku: poprawiona linia obecna, 0× `\"` w Stats.

### Archiwizacja
- `_staging/L3` → `_archive/L3_data_research/` (README: nie integrować, referencja dla Lua i elementów DANE).
- Pliki 2b ze `_staging` → `_archive/2b_staging/`. Stare kopie narzędzi (`integrate.py`, `prog_add.py`, `spellid_add.py`) → `_archive/2b_staging/tools_old/`; różnią się od `tools/` tylko docstringiem i końcami linii.
- Nic nie usunięte. `backup/` i `tmp/` bez zmian.

### Decyzje autora (architektura hybrydowa)
1. **Koszt widoczny i blokada kosztu zostają w danych** (`UseCosts`, `ModifyUseCosts`, `Cooldown`, warunki dostępności). Lua tylko zwraca zasób po fakcie.
2. **Migracja logiki do Lua po jednej mechanice na build**, każda z testem.
3. **Synchronizacja save'a:** automatycznie tylko dodaje brakujące elementy `AT_` (pasywki, spelle, zasób). Usuwanie tylko komendą.
4. **Runner testów na 4 poziomach:**
   - static: dane, listy, loca;
   - state: stan postaci po wczytaniu;
   - live: pojedyncza mechanika w walce;
   - combo: interakcje między mechanikami.

### Dokumenty
- `docs/raport_zamkniecia_2b.md`: stan mechanik, inwentarz L3, klasyfikacja DANE/LOGIKA, błędy i ryzyka z plik:linią, ręczne listy SpellId/HasAnyStatus.
- `docs/koncept_v4_zmiany.md`: zmiany konceptu v3 oczekujące na akceptację.
- `docs/STAN_PROJEKTU.md`: notatka przekazania.
- `CLAUDE.md`: dodane ostrzeżenie w 1. linii.

## 2026-11-26: zasób Tricks → AT_Tricks (prefiks)

**Decyzja autora:** zasób dostaje prefiks `AT_` zgodnie z zasadą z CLAUDE.md. UUID `11b8b6ea-c002-4264-87d5-fa6f119879d8` bez zmian. Nazwa wyświetlana (loca EN „Tricks”, PL „Triki”) bez zmian. Zamyka P2-03 z przeglądu 2b i E14 z raportu zamknięcia.

### Wiązanie ikon zasobu
- Plik ikony nazywa się tak jak `Name` zasobu. W definicji zasobu nie ma pola ikony.
- Wzorzec: Mind Weaver, zasób `MW_ArcanePool` (`BG3Reference/MindWeaver/Public/.../ActionResourceDefinitions/ActionResourceDefinitions.lsx:98`) ma pliki `GUI/Assets/{ActionResources_c/Icons, CC/icons_resources, Shared/Resources, Shared/Resources/Highlight, Shared/Resources/Missing, Shared/Resources/Used}/MW_ArcanePool.DDS`. Tak samo `SoulEssence` (:90) ↔ `SoulEssence.DDS`.
- Vanilla trzyma ikony GUI w Game.pak, którego nie ma w UnpackedData. Jedyny wzorzec pochodzi więc z moda.
- Wykonanie: 6 plików `Tricks.DDS` → `AT_Tricks.DDS`, bajtowo bez zmian. `GUI/metadata.lsf` generuje `build.ps1` (`tools/gen_gui_metadata.py`) z nazw plików, ręcznych wpisów w lsx nie było.

### Zamiany (41)
| Plik | Zamian |
|---|---|
| `ActionResourceDefinitions.lsx` | 1 (`Name`) |
| `Progressions.lsx` | 5 (`ActionResource`) |
| `ProgressionDescriptions.lsx` | 1 (`ExactMatch`) |
| `Passive.txt` | 12 |
| `Spell_Projectile.txt` | 12 |
| `Spell_Shout.txt` | 6, w tym 5 w zakomentowanym planie B `//data` |
| `AT_DEBUG.txt` | 2 |
| `Interrupt.txt` | 1 |
| `Spell_Target.txt` | 1 |

- Pola, w których były zamiany: `UseCosts`, `TooltipUseCosts`, `RestoreResource`, `ActionResource`, `ModifyUseCosts`, `HasActionResource`, `HasUseCosts`.
- Opisowe komentarze i loca bez zmian.

### Narzędzia
- `tools/png_to_skill_icons.py`: stała `RESOURCE_NAME = "AT_Tricks"`, zapis `AT_Tricks.DDS`, usuwanie starych `Tricks.DDS`.
- `tools/check_mod.py`:
  - `NAME_WHITELIST` jest pusty;
  - nowa kontrola 6b, każdy z warunków daje FAIL:
    - goły identyfikator `Tricks` w Stats/lsx (także w `//data`);
    - `Name` zasobu ≠ `AT_Tricks`;
    - brak któregoś z 6 plików `AT_Tricks.DDS`;
    - stary `Tricks.DDS`.
  - Na starych źródłach: FAIL (33 linie + Name + ikony).
- Kopia przed zmianą: `backup/ArrowTrickster_pre_AT_Tricks.pak` (build 17:41) i `backup/src_pre_AT_Tricks/` (Public, Mods, 2 narzędzia).

**check_mod:** PASS.

**Build:** 17:49, 1 866 491 B, zainstalowany. W rozpakowanym paku:
- 0 gołych identyfikatorów `Tricks` w Stats/lsx;
- `Name="AT_Tricks"`;
- 6× `AT_Tricks.DDS`, 0× `Tricks.DDS`;
- `GUI/metadata.lsf` wskazuje `AT_Tricks.png`.

### Ryzyko save'a (do sprawdzenia w teście)
- **Brak wzorca.** W danych gry i w modach referencyjnych nie ma przypadku zmiany `Name` zasobu przy tym samym UUID.
- Stats odwołują się do zasobu po nazwie (`ActionResource(AT_Tricks,…)`), a definicja ma UUID.
- Nie wiadomo, czy save trzyma stan zasobu postaci po UUID (wtedy pula przetrwa), czy po nazwie, ani czy boosty `ActionResource` zapisane w save (z progresji) odtwarzają się z nowych danych.
- Możliwe skutki na istniejącej postaci:
  - pula 0 albo brak paska do odpoczynku/respecu;
  - podwójna pula;
  - brak puli do respecu.
- **Test:**
  1. Wczytaj istniejący save z postacią AT **przed** respecem. Zapisz, czy pasek Trików jest, jaka jest pula i czy skille są rzucalne.
  2. Długi odpoczynek, sprawdź znowu.
  3. Respec u Withersa (i tak obowiązkowy) i sprawdzenie maksimum `M`.
- **Wycofanie:** `backup/ArrowTrickster_pre_AT_Tricks.pak`.

### Do poprawienia w następnym zadaniu
`CLAUDE.md` (checklista pkt 1 i 2) nadal ma przykłady `RestoreResource(SELF,Tricks,1,0)` i „Tricks”. Sekcja zostanie przepisana przy zasadach Data + BG3SE.

## 2026-11-26: bonus cech +2/+1 w kreatorze i respecu

**Zgłoszenie autora:** w respecu i kreatorze nie ma wyboru bonusu cech +2/+1 dla `AT_ArrowTrickster`.

**Przyczyna:** wiersz progresji poz. 1 (single-class, UUID `e8366331-…`) miał w `Selectors` tylko `SelectSkills(…,4)`, bez `SelectAbilityBonus`.

**Wzorzec (vanilla, dosłownie):**
- `UnpackedData/Shared/Public/SharedDev/Progressions/Progressions.lsx:1169` (Fighter poz. 1):
  `value="SelectSkills(6a4f8598-3a17-42d1-beac-d7ced582bafa,2);AddSpells(9e32fc2b-ce4f-47aa-b113-25cbdc025123);SelectPassives(da3203d8-750a-4de1-b8eb-1eccfccddf46,1,FightingStyle);SelectAbilityBonus(b9149c8e-52c8-46e5-9cb6-fc39301c05fe,AbilityBonus,2,1)"`
- Tak samo Ranger (:1861) i Rogue (:2059).
- Selektor stoi **na końcu** `Selectors` we wszystkich 12 grywalnych klasach poz. 1. Brak go tylko w NPC_*, Origin_Karlach i MulticlassSpellSlots.
- GustavX (`GustavX/.../Progressions.lsx`): 5× ten sam selektor.
- Wiersze multiclass vanilli **nie mają** go: Fighter :1180 `AddSpells(9e32fc2b-…);SelectPassives(da3203d8-…,1,FightingStyle)`, Ranger :1871, Rogue :2071.
- Mody referencyjne: Mind Weaver, Nightbringer, Duskblade i Blood Mage mają go na poz. 1.

**Zmiana:** `Progressions.lsx`, wiersz poz. 1 single-class:
`SelectSkills(210921ab-7c7f-43b6-9875-8d685f7dd837,4)` → `SelectSkills(210921ab-7c7f-43b6-9875-8d685f7dd837,4);SelectAbilityBonus(b9149c8e-52c8-46e5-9cb6-fc39301c05fe,AbilityBonus,2,1)`.
- UUID `b9149c8e-…` to lista vanilli. Nie trafia do `uuid_registry.md`, bo to nie nasze UUID.
- Wiersz multiclass bez zmian.

**Inne braki względem vanilli (tylko zgłoszone, niedodane):**
- Wiersze poz. 1: zestaw atrybutów jak w vanilli (`AllowImprovement`, `Boosts`, `PassivesAdded`, `Selectors`…). Selektory w vanilli (`AddSpells`, `SelectPassives`, `SelectSpells`, `SelectSkillsExpertise`, `SelectEquipment`) dotyczą konkretnych klas, poza bonusem cech nic wspólnego nam nie brakuje.
- `ClassDescriptions.lsx`: brak `ClassHotbarColumns`, `CommonHotbarColumns` i `ItemsHotbarColumns`, które mają Fighter, Ranger i Rogue (układ paska, wpływ tylko na UI). `SpellList` i `MulticlassSpellcasterModifier` są tylko u klas czarujących, nas nie dotyczą.

**check_mod:** PASS.

**Build:** 17:58, 1 866 555 B, zainstalowany. W rozpakowanym paku wiersz poz. 1 ma selektor, multiclass nie.

**Test:**
1. Kreator nowej postaci, klasa Sztukmistrz łuku: ekran bonusu cech +2/+1.
2. Respec u Withersa: ten sam ekran.
3. Bonus działa na cechy, a `AT_TricksPool` przelicza pulę po Zr/Cha z bonusem.

## 2026-11-26: test autora (build 17:58) i poprawki warstwy UI

**Zasada (decyzja autora):** logiki warunkowej w danych już nie poprawiamy, przechodzi do Lua. W danych poprawiamy tylko warstwę UI i definicje.

### Wyniki testu (build 17:58)
**Potwierdzone:**
- bonus cech +2/+1 w respecu;
- gra się wczytuje;
- skille 2b na ekranie awansu (`AddSpells`);
- Wymierzony strzał rzucalny, wchodzi As w rękawie;
- Rozszczepiony strzał trafia wszystkich i nakłada Okulawienie;
- Szybkie sztuczki I działają;
- Tempo odnawia zasób.

**Błędy:**
- (a) kontenery Laceratinga i Salwy dają się rzucić bez wyboru wariantu; Salwa trafia wtedy pojedynczy cel;
- (b) skoki Splittinga bez wpisów w dzienniku walki;
- (c) przenoszenie debuffów Splittinga zawodne: raz nic, raz Toksyna od razu na II (autor nie jest pewien, czy cel miał już Toksynę).

**Niesprawdzone (do runnera `!at_test`):**
- Echo: powrót, brak logów;
- Tarcza bez sumowania;
- Zgnilizna;
- Moc na poz. 13.

### (a) Kontenery: tylko wybór wariantu (decyzja autora)
Zastępuje decyzję z 2026-11-25 „kontener przez `using` domyślnego wariantu”.

**Wzorce:**
- Vanilla `Projectile_ChromaticOrb`, `Shared/Public/Shared/Stats/Generated/Data/Spell_Projectile.txt:739-762`:
  - samodzielny wpis bez `using`;
  - bez `SpellRoll`, `SpellSuccess`, `SpellFail`;
  - ma `ContainerSpells` (:744), `TargetRadius "18"` (:747), `TargetConditions` (:748), tooltipy (:754-756), `UseCosts "ActionPoint:1;SpellSlotsGroup:1:1:1"` (:759) i `SpellFlags "…;IsHarmful;IsLinkedSpellContainer"` (:762).
- Dla typu Target: `Target_EnhanceAbility`, `Shared/.../Spell_Target.txt:1622-1641`.
- Przegląd vanilli: 96 kontenerów, z tego 49 z `IsLinkedSpellContainer`. 34 z tych 49 to wpisy bez `using` i bez `SpellRoll`/`SpellSuccess`. `using` wariantu ma 9 (np. Ensnaring Strike :440, Branding Smite `Spell_Target.txt:664`), to był nasz poprzedni układ.
- **Wniosek, którego nie potwierdza żaden wpis w danych:** kontener bez efektu i z kosztem (Chromatic Orb zabiera slot czaru) nie jest rzucany samodzielnie, inaczej gracz traciłby slot. Rozstrzygnie test w grze.

**Zmiany:**
- `Spell_Projectile.txt` `AT_Lacerating`:
  - usunięte `using "AT_Lacerating_Bleed"` i `SpellContainerID ""`;
  - dopisane z `AT_Lacerating_Base` / `Projectile_MainHandAttack`: `TargetFloor`, `TargetRadius "RangedMainWeaponRange"`, `TargetConditions`, `ProjectileCount`, `TooltipDamageList`, `TooltipAttackSave`, `PreviewCursor`, `CastTextEvent`, `CycleConditions`, `UseCosts`, `DualWieldingUseCosts`, `WeaponTypes`, `RequirementConditions`;
  - nazwa, opis, ikona, `ContainerSpells`, `SpellFlags` bez zmian;
  - przestaje dziedziczyć: `SpellRoll`, `SpellSuccess` (zwrot, Moc, Krwawa rana), `TooltipStatusApply` (Krwawa rana), animacje i efekty.
- `Spell_Target.txt` `AT_Volley`:
  - usunięte `using "AT_Volley_BloodMist"` i `SpellContainerID ""`;
  - dopisane z `AT_Volley_Base` / `Target_Volley`: `TargetRadius`, `TargetConditions`, `TooltipDamageList`, `TooltipAttackSave`, `PreviewCursor`, `CastTextEvent`, `CycleConditions`, `UseCosts`, `WeaponTypes`, `RequirementConditions`;
  - bez `AreaRadius` (strefa zostaje w wariantach przez `AT_Volley_Base`).
- Warianty bez zmian. Listy SpellId (Trick Shot, Ace, Szybkie sztuczki, próg krytyka Salwy) nadal zawierają kontenery. To nieszkodliwe, bo kontener nie jest rzucany.

### (b) Dziennik walki skoków Splittinga
**Porównanie z DA i vanillą:**

| Element | `AT_Split_Hop` (`Spell_Projectile.txt:236-247`) | DA `Projectile_DRC_Ricochet_Splode` (DA `Spell_Projectile.txt:197-204`) | vanilla `Projectile_ArrowOfRicochet_Ricochet` (`Shared/.../Spell_Projectile.txt:2464-2471`) |
|---|---|---|---|
| `IsAttack` | brak | brak (:191 rodzica) | brak (:2459 rodzica) |
| `SpellRoll` | Attack, z `AT_Lacerating_Base` | Attack, z rodzica (:170) | Attack, z `Projectile_MainHandAttack` |
| `TargetRadius` | 18 (zasięg od 1. celu) | dziedziczony `RangedMainWeaponRange` | dziedziczony |
| `UseCosts` / `RequirementConditions` | `""` / `""` | dziedziczone `ActionPoint:1;Movement:3;` (:187) | dziedziczone `ActionPoint:1` |
| `DisplayName` | dziedziczona z `AT_Split_Base` | dziedziczona | dziedziczona |

- W vanilli nie ma flagi wyłączającej dziennik dla spelli. Jedyna flaga z „CombatLog” to `CombatLogSetSingleLineRoll` (`Shared/.../Spell_Projectile.txt:1603`, 7× w Shared), a ona **łączy** rzut w jedną linię.
- Po stronie skoku nie widać w danych przyczyny braku wpisów. Jedyne różnice to puste `UseCosts`/`RequirementConditions` i `TargetRadius 18`, a żadne z tych pól nie ma znanego związku z dziennikiem.
- **Wniosek:** wpisuję to jako ograniczenie (prawdopodobnie silnik nie loguje osobno pocisków z `SpawnExtraProjectiles`, bez dowodu). Bez zmian w danych.
- **Opcja Lua:** własny wpis do dziennika albo powiadomienie przy trafieniu skokiem.
- **Test różnicowy bez zmian w modzie:** czy w dzienniku widać skoki vanilla Strzały rykoszetu (Arrow of Ricochet). Jeśli tak, przyczyna jest w naszym spellu.

### (c) Przenoszenie debuffów
Bez zmian w danych. Analiza w `docs/raport_zamkniecia_2b.md`, E17. Przenoszenie jest drugie w kolejce migracji do Lua (po Tempo).

**check_mod:** PASS (69 wpisów, 125 uchwytów).

**Build:** 18:56, 1 866 940 B, zainstalowany. W rozpakowanym paku `AT_Lacerating` i `AT_Volley` nie mają `using`, `SpellRoll` ani `SpellSuccess`, a mają `ContainerSpells` i `IsLinkedSpellContainer`.

**Do sprawdzenia w grze:**
1. Kliknięcie Rozdzierającej strzały i Salwy otwiera tylko wybór wariantu. Nie da się rzucić samego kontenera, ikona i tooltip zostają.
2. Warianty Salwy celują strefą 4 m.
3. Szybkie sztuczki nadal działają na warianty.

## 2026-11-26: szkielet BG3SE, rejestr, QoL i runner `!at_test`

**Zakres:** infrastruktura Data + BG3SE bez migracji mechanik (Tempo osobno), bez warstwy 3, bez zmian UUID i konceptu. Dane moda (Stats, lsx, loca) bez zmian.

### Środowisko
- BG3SE **v33.0.0.0** (commit `1fa0e10e`, 24.10.2026): loader `G:\...\Baldurs Gate 3\bin\DWrite.dll`, pakiet `%LocalAppData%\BG3ScriptExtender\ScriptExtender\33.0.0.0_*`.
- `bin\ScriptExtenderSettings.json` **brak** → konsola wyłączona. Wzór: `tools/se/ScriptExtenderSettings.json` (`CreateConsole: true`), do skopiowania przez autora do `bin\`.
- Potwierdzone w DLL SE (wbudowane skrypty Lua): `Ext.Require` cache'uje pliki (`FileLoader:Require`, `LoadedFiles`), `Mods[modTable].PersistentVars` zapisywane/przywracane przez `_I._GetModPersistentVars`/`_RestoreModPersistentVars`; v33 loguje „PersistentVars is deprecated; consider using ModVars/UserVars”. Istnieją: `Ext.RegisterConsoleCommand`, `Ext.IO.SaveFile`, `Ext.Timer` (`WaitFor`), `Ext.Json.Stringify`, `Ext.Osiris.RegisterListener`, `Osi.GetHostCharacter`, `Osi.GetEquippedWeapon`. Komunikat „Specifying RequiredVersion in ScriptExtender/Config.json is mandatory”.
- Nazwy zdarzeń i sygnatury `Osi.*` nie są w UnpackedData (brak story header) → `-- VERIFY:` w kodzie. *(Korekta 21:48: skrypty Story są w `Gustav\Mods\*\Story\RawFiles\Goals`; wzorce we wpisie „1. przebieg `!at_test`”.)*

### Pliki
- `Mods/.../ScriptExtender/Config.json` (`RequiredVersion 33`, `ModTable ArrowTrickster`, `FeatureFlags [Lua]`).
- `Lua/BootstrapServer.lua` (tylko `Ext.Require`), `Core/Constants.lua`, `Log.lua`, `Util.lua`, `Events.lua` (jedyna rejestracja listenerów i komend), generowane `Core/BuildInfo.lua`, `Registry.lua`, `ProgressionData.lua`.
- `Mechanics/QoL_AutoEquip.lua` (`-- OWNS: QoL_AutoEquip`), `QoL_ProgressionSync.lua` (`-- OWNS: QoL_ProgressionSync`).
- `Tests/TestRunner.lua`, `Tests/Cases/Static.lua`, `State.lua`, `Live.lua`, `Combo.lua`.
- `tools/at_registry.json`, `tools/gen_registry.py`, `tools/gen_progression_lua.py`, `tools/gen_buildinfo.py`, `tools/se/ScriptExtenderSettings.json`; zmienione `tools/check_mod.py` (sekcja 10), `build.ps1` (krok 0b, 3b), `CLAUDE.md`.

### Wzorce (vanilla, z grepa)
- Łuk startowy: `WPN_Longbow` RootTemplate `86e3d864-309c-4c17-ba38-877ce487d481` (`UnpackedData/Shared/Public/Shared/Stats/Generated/Data/Weapon.txt:285`), slot `Ranged Main Weapon` (:292).
- Manekin: `Humans_Female_Teaser`, MapKey `dc0bfbbe-1c25-49d0-8959-0796073be777`, Stats `Commoner` (`Shared/Public/Shared/RootTemplates/_merged.lsf`; po konwersji Divine do lsx GameObjects w linii 638836; `Commoner`: `Shared/.../Character.txt:1648`). Manekiny treningowe vanilli (`BASE_DEC_Training_Dummy` itd.) to przedmioty (`OBJ_GenericImmutableAttackableObject`), więc odpadły.
- `ActionPoint` `734cbcfb-…` i `BonusActionPoint` `420c8df5-…`: `Shared/Public/Shared/ActionResourceDefinitions/ActionResourceDefinitions.lsx:15,24`.
- Zwykłe ataki (Tempo): `Projectile_MainHandAttack` `Spell_Projectile.txt:1`, `Projectile_OffhandAttack` :43, `Target_MainHandAttack` `Spell_Target.txt:1`, `Target_OffhandAttack` :206.

### Rejestr (tryb weryfikacji)
`gen_registry --verify`: **33 listy, 0 różnic** (Trick Shot 1, Ace 3+1, Szybkie 2, próg krytyka Salwy 1, Tempo 1, „mój debuff” 21 kopii w 14 polach, odświeżanie Echa 1, nośniki Splittinga 1, pasywki 1). Koszty 10 spelli + Trick Shot = rejestr. Dane nie są nadpisywane; `build.ps1` daje WARN przy różnicy, `check_mod` WARN „legacy — do migracji” per lista.

### Decyzje techniczne (do ewentualnej zmiany przez autora)
1. `RequiredVersion 33` = wykryta wersja (starsze SE odmówią wczytania skryptów).
2. PersistentVars mimo deprecjacji w v33 (zgodnie z zadaniem); alternatywa: `Ext.Vars.RegisterUserVariable` na postaci.
3. AutoEquip raz na postać łącznie (kreator albo respec, co pierwsze). Slot zajęty czymkolwiek = flaga ustawiona, nic nie zmieniam.
4. ProgressionSync: spelle z `UnlockSpell` pasywek (Lacerating, debug) i warianty kontenerów są „dozwolone”, nie „nadmiarowe”. Pula zasobu: tylko log/raport.
5. Runner: pierwszy test live zaczyna walkę z manekinem; testy zależne od tury (Echo w walce, Aimed raz na turę poza walką, Szybka ręka poza walką) dają SKIP z powodem. Trick Shot (okienko Tak/Nie) poza runnerem.
6. `luac` brak w systemie → kontrola składni Lua w `check_mod` heurystyczna (bloki, nawiasy) + WARN.

### Testy regresji z id E#
`S.E1.SPLIT_TRACK_CONDITIONS`, `S.E5.SPLIT_CARRY_PASSIVES`, `S.LISTS.E8…VOLLEY_CRIT`, `S.E12…`/`S.E13…` (SKIP: znane), `S.E14.RESOURCE_DEFINITION`, `S.E16.CHAR.*`, `L2.E2.AIMED_CASTABLE`, `L2.E4.ECHO_RETURN_DAMAGE`, `L2.E7.SHIELD_TEMPHP`, `L2.E17.SPLIT_CARRY.*` (regresja przed migracją przenoszenia), `C.E10.SLEIGHT_RESTORE`. Bez testu automatycznego: E3/E6/E9/E11/E15/E18 (tura, decyzja autora, UI, multiclass).

**check_mod:** PASS (WARN: brak luac, DUMMY bez kontroli, 10× legacy). **Build:** 19:23 (BuildInfo `2026-11-26 19:23:04`), 1 902 344 B, zainstalowany; pak zawiera 16 plików `ScriptExtender/`. Poprzedni pak (18:56) nadpisany: dane bez zmian, więc odtwarzalny bez `ScriptExtender/`.

## 2026-11-26: 1. przebieg `!at_test` (raport 21:25) i poprawki runnera

**Wynik 21:25** (build 19:23, AT poz. 8): 164 PASS, 25 FAIL, 17 SKIP. Static 115/115 i state 24/24 bez FAIL. Wszystkie 25 FAIL w live/combo (flaky), zgłoszone autorowi przed poprawkami. Przyczyny po stronie runnera, nie moda:
1. Tricks zawsze 6/6 po rzucie, choć debuff się nakładał → `Osi.UseSpell` najpewniej nie pobiera kosztu (poza walką).
2. Zwrot ponad pulę niemożliwy (start z pełnej puli).
3. Wymuszone pudło (`RollBonus(Attack,-50)` + Utrudnienie) nie działało.
4. Splitting 1/3: skoki mają `Enemy()` (`Spell_Projectile.txt:242`, baza `ExtraProjectileTargetConditions "Enemy();"` :197), a manekin Commoner nie był wrogi → artefakt testu, nie E17.
5. Cały przebieg poza walką → testy „bez kosztu akcji” przechodziły trywialnie.

**Poziom:** raport podawał poprawnie AT 8 (`Classes`). „13” pochodziło z `CLAUDE.md` („postać poz. 13, respec u Withersa”), nie z gry; odczyt bez zmian.

**Zgoda autora (21:30):** zmiany tylko w runnerze; dane moda bez zmian. Pliki: `Tests/TestRunner.lua`, `Tests/Cases/Live.lua`, `Combo.lua`, `Core/Util.lua`, a także `Core/Events.lua` (2 nowe zdarzenia: reguła „listenery tylko w Events.lua”) i `tools/check_mod.py`.

### Wzorce Osiris (nowe: `UnpackedData\Gustav\Mods\<mod>\Story\RawFiles\Goals\*.txt`)
Skrypty Story są rozpakowane (wcześniej uznane za brak). Potwierdzone (plik:linia):
- **Walka i tura:** `EnterCombat(_Skeleton, _Player)` Gustav `Act1_CHA_Chapel.txt:2106`, `SetRelationTemporaryHostile(_Spotter, _Player)` `Act1_GOB_SpiderNest.txt:979`, `IsEnemy(a, b, 1)` `Act1_CHA_LaezelRecruit.txt:2474`, `EndTurn(x)` `Act1_FOR_ThayanCellar.txt:321`.
- **Rzut i przestrzeń:** `UseSpell(caster, "spell", target)` `Act1_DEN_HarpyMeal.txt:444`, `GetDistanceTo(a, b, _Dist)` `Act1a_FOR_Courier.txt:58`, `GetPosition(_Char, _X, _Y, _Z)` `Act1a_Camp.txt:1729`, `CreateAt(tpl, x, y, z, 0, 0, "", _Out)` `Act1_DEN_Apprentice.txt:1220`, `SetHitpointsPercentage(x, 100.0)` :283.
- **Statusy:** `ApplyStatus(_Victim, "…", -1.0, 1, src)` `Act1_CAMP_GoblinHuntCelebration`, `RemoveStatus` :1266, `RequestDeleteTemporary` GustavDev `Act3c_END_HighHallInterior.txt:2506`.
- **Zdarzenia:** `TurnStarted(char)` `Act1_CHA_LaezelRecruit.txt:1016`, `UsingSpellOnTarget` (6 argumentów) `Act1_DEN_HarpyMeal.txt:555`, `LevelGameplayStarted` (2) `Act1_CRA_Escape_IntellectDevourers.txt:228`, `RespecCompleted` (1) GustavDev `GLO_Achievements_Gustav.txt:440`, `LeveledUp` (1) GustavDev `GLO_Spells_PostEA.txt:461`, `CombatStarted` (1) `Act1_DEN_AttackOnDen.txt:2914`. `CharacterCreationFinished`: brak wzorca (nadal VERIFY).
- **Inne:** slot `"Ranged Main Weapon"` `TUT_Start.txt:237`. Boost `AC(x)`: Shared `Passive.txt:836`. Frakcja `Evil` `4be9261a-e481-8d9d-3528-f36956a19b17` (Shared `Factions.lsx:190`) nieużyta: wrogość przez relację tymczasową, bez zmiany frakcji manekina.

### Zmiany runnera
1. **Walka:** manekiny wrogie (`SetRelationTemporaryHostile` w obie strony) i `EnterCombat`. live/combo mają `needsCombat` (domyślnie tak). Gdy nie uda się wejść w walkę albo doczekać tury postaci: SKIP z powodem; nieudany start zapamiętany na cały przebieg. Wyjątki poza walką (Echo przez TimeOut, Tarcza+Trick Shot) idą pierwsze. Tura: `TurnStarted` + `entity.TurnBased.IsActiveCombatTurn` (VERIFY). Tury towarzyszy kończy `EndTurn`. Drugi Aimed (OncePerTurn) dostaje nową turę przez `EndTurn` postaci.
2. **Koszt:** pierwszy rzut w walce (`L2.COST_PROBE`: Lacerating w czysty cel) mierzy Tricks i akcję. Jeśli gra pobrała koszt: `cost=game`; jeśli nie: `cost=runner` (runner odejmuje koszt z rejestru przed `UseSpell`). Każdy wynik live/combo ma pola `cost` i `combat`. Przy `cost=runner` czyste pomiary kosztu (`L2.SPLIT.COST`, `L2.AIMED.COST`, `*.TRICKS` Szybkich sztuczek) dają SKIP, a bilans ze zwrotem (zwrot robią dane) jest mierzony nadal. „Bez kosztu akcji” tylko w walce i tylko gdy `UseSpell` pobiera akcję. Blokady (raz na turę, raz na walkę) liczone po zdarzeniu `UsingSpellOnTarget`, nie po Trickach.
3. **Pula:** start z `max - 2` (`ctx:PrepTricks`).
4. **Pudło:** boost `AC(100)` na manekinie, sprawdzony odczytem KP (`entity.Stats.ArmorClass`, VERIFY). Nieczytelne KP, brak wzrostu albo trafienie mimo boosta (spadek HP lub status) = SKIP z powodem.
5. **Splitting:** manekiny co 2,5 m (promień skoku 18 m: `Spell_Projectile.txt:240`). Log pozycji, odległości, `IsEnemy` i każdego `UsingSpellOnTarget AT_Split_Hop` (w raporcie: `diagnostics`). Niewrogi albo za daleko = SKIP „artefakt testu”. Nowy `L2.SPLIT.HOPS_FIRED`. `HITS_COUNT` z opisem „błąd skoków (nie E17)”. `L2.E17.SPLIT_CARRY.*` oceniane tylko na celach faktycznie trafionych, inaczej SKIP „E17 nieoceniane”.
6. **Poziom:** `minLevel` przypadku (z rejestru: `T.Lvl`) i `ctx:Gate` dla podtestów (Tarcza poz. 2, Ace poz. 4). Funkcja powyżej poziomu = SKIP „wymaga poz. X (postać AT Y)”.
7. **ModVars:** stan w save'ie w `Ext.Vars.RegisterModVariable(MOD_UUID, "AT_State", {Server, WriteableOnServer, Persistent, …})` (opcje z DLL v33; VERIFY). Jednorazowe przeniesienie kluczy `AT_` z PersistentVars starego buildu przy pierwszym odczycie. Moduł nie tworzy już PersistentVars. `CLAUDE.md` zaktualizowany.
8. **Składnia Lua:** `check_mod` kompiluje Lua 5.4 przez `lupa` (`load()` bez uruchamiania, jak `luac -p`) w podprocesie `python -P`; zainstalowane `pip install --user lupa`. Heurystyka tylko jako zapas. Sprawdzone na celowo zepsutym pliku. Dodatkowo test dymny w scratchpadzie (atrapa `Ext`/`Osi`): ładowanie wszystkich plików, `!at_test all` na AT 4 i 8, bez walki i w walce. Bez błędów Lua; bramki poziomu i SKIP „brak walki” działają.

### Ryzyka (VERIFY, rozstrzygnie 2. przebieg)
- Czy `UsingSpellOnTarget` odpala dla pocisków z `SpawnExtraProjectiles` (skoki).
- Czy relacja tymczasowa spełnia `Enemy()`.
- `IsActiveCombatTurn`, `Stats.ArmorClass`, opcje ModVars.
- AI manekina (Commoner) może atakować postać w swojej turze.
- Towarzysze w pobliżu dołączą do walki (runner kończy ich tury).
- `AT_ACE_MARK` może wygasnąć przy zmianie tury (`C.ACE_AIMED.REFUND` raportuje stan znacznika).

**check_mod:** PASS (WARN: DUMMY bez kontroli, 10× legacy; WARN o luac zniknął). **Build:** 21:48, 1 912 266 B, zainstalowany; pak zawiera 16 plików `ScriptExtender/`.

## 2026-11-26: 2. przebieg `!at_test` (raport 21:59), poprawki runnera i `!at_watch`

**Wynik 21:59** (build 21:48, czysty AT 12; UnlockLevelCurve wyłączony, więc testy do poz. 12): 153 PASS, 3 FAIL, 50 SKIP.
- **Static i state:** bez FAIL. Pula 8 (poziom 6 + mody 2). Save zgodny z progresją.
- **Walka:** manekin wrogi (`IsEnemy = true`), walka startuje, tura postaci się doczekuje.
- **E17 w teście działa:** Splitting 3/3 trafione, Krwawa rana i Toksyna przeniesione na cel 2 i 3.
- **Ustalone fakty:** `Osi.UseSpell` nie pobiera Tricków ani akcji (w walce) i nie przestrzega `Cooldown` (drugi Aimed w turze i druga Szybka ręka w walce poszły). `UsingSpellOnTarget` nie odpala dla pocisków z `SpawnExtraProjectiles` (skoki).
- **FAIL-e (flaky, zgłoszone przed poprawkami):** `L2.AIMED.ONCE_PER_TURN`, `C.SLEIGHT_TWICE.BLOCKED` (UseSpell omija Cooldown), `L2.SPLIT.HOPS_FIRED` (brak zdarzenia dla skoków). Mod bez błędu.
- **Błędy runnera (dały SKIP):**
  - Echo i Tarcza+Trick Shot pominięte: manekin z testów state był od razu wrogi i zaczął walkę.
  - KP nieczytelne (`Stats.ArmorClass`).
  - `EndTurn` bez nowej tury w 90 s.

**Zgoda autora (22:05), dane moda bez zmian.** Pliki:
- `Tests/TestRunner.lua`, `Tests/Cases/Live.lua`, `Combo.lua`, `Static.lua`;
- nowy `Tests/Watch.lua`, `BootstrapServer.lua` (Require);
- `Core/Util.lua`, `Core/Events.lua` (nowe zdarzenia);
- `tools/at_registry.json` (pole `cooldown`), `tools/gen_registry.py` (weryfikacja `Cooldown`).

### Zmiany
1. **Cooldowny:**
   - Rejestr: `AT_Aimed` `OncePerTurn`, `AT_Sleight` `OncePerCombat`, `AT_Interrupt_TrickShot` `None`. Nazwy wartości z vanilli: `OncePerTurn` Shared `Spell_Projectile.txt:128`, `OncePerCombat` Shared `Spell_Projectile.txt:4155`; zestaw wartości w vanilli: `OncePerTurn`, `OncePerCombat`, `OncePerShortRest`, `OncePerRest`, `OncePerRestPerItem`, `OncePerShortRestPerItem`, `OncePerTurnNoRealtime`, `None`.
   - `gen_registry --verify` sprawdza `Cooldown`: 33 listy, 0 różnic.
   - Nowy static `S.COOLDOWN.*` porównuje rejestr z danymi wczytanymi w grze.
   - Live `L2.AIMED.ONCE_PER_TURN` i `C.SLEIGHT_TWICE.BLOCKED` dają SKIP z powodem i wskazaniem na `S.COOLDOWN.*` i `!at_watch`.
2. **Skoki:** `L2.SPLIT.HOPS_FIRED` = SKIP z wyjaśnieniem, trafienia liczone po skutkach (`HITS_COUNT`). Lista mechanik zależnych od zdarzeń rzutu przy skokach z oceną: `docs/STAN_PROJEKTU.md`, „Ryzyko: mechaniki zależne…”. Danych nie zmieniam, decyzja autora.
3. **Ace + Aimed:** dwa przypadki.
   - `C.ACE_AIMED_SAME`: ta sama tura (UseSpell omija OncePerTurn).
   - `C.ACE_AIMED_TURN`: między turami, `EndTurn`.
   - `NextTurn`:
     - sygnał: `TurnStarted` postaci, nowa runda (`CombatRoundStarted`) albo inna tura, potem znów ta postać;
     - jedna ponowna próba `EndTurn`, gdy po 5 s brak `TurnEnded` postaci;
     - po timeoucie SKIP ze śladem zdarzeń tury (`TurnStarted`/`TurnEnded`/runda) w powodzie i `diagnostics`.
   - Pozostałe przypadki nie czekają na nową turę (UseSpell omija Cooldown).
4. **Wrogość dopiero do walki:** `ctx.hostile` ustawia `EnsureCombat`. Wcześniejsze manekiny stają się wrogie dopiero wtedy.
5. **Pudło:** KP z `entity.Armor.ArmorClass` (VERIFY), zapas `Stats.ArmorClass`, potem wzrost liczby boostów typu `AC` w `BoostsContainer` (VERIFY). Gdy nic nieczytelne: zrzut komponentów manekina (`GetAllComponentNames`, `Ext.DumpExport` dla Armor/Stats/BoostsContainer; VERIFY) do `diagnostics` i SKIP.
6. **N/A:** nowy status raportu, liczony osobno (`summary.na`). Czyste koszty i akcje przy `cost=runner` / `ap=runner` (z założenia niesprawdzalne przez UseSpell) nie mieszają się ze zwykłymi SKIP.
7. **`!at_watch on|off|clear|status`** (`Tests/Watch.lua`): dziennik prawdziwych rzutów spelli AT_ w normalnej grze, zapis do `AT_WatchLog.json`.
   - **Na rzut:** Tricki, akcja i bonusowa przed / minimum / po (próbki co 100 ms; „przed” = maksimum z ostatniej próbki i odczytu przy `UsingSpell`), koszt oczekiwany z rejestru (Szybkie sztuczki: +1 Trick, akcja 0), werdykt OK / ZŁY KOSZT, zwrot (po - minimum).
   - **Statusy:** nałożone AT_ (`StatusApplied`), skoki Splittinga (statusy na celach innych niż pierwszy).
   - **Cooldown:** liczba rzutów w turze / walce (2. rzut = ZŁA BLOKADA), stan `SpellBookCooldowns` (VERIFY).
   - **Pomijane:** akcja poza walką = n/d.
   - **Zdarzenia** (Gustav Goals): `UsingSpell` (5) `Act1_FOR_BottomlessWell_Combat.txt:39`, `CastedSpell` (5) `Act1_DEN_AttackOnDen_Combat.txt:595`, `StatusApplied` (4) `Act1_CHA_Chapel.txt:2357`, `TurnEnded` (1) `Act1_CHA_LaezelRecruit.txt:1000`, `CombatRoundStarted` (2) `Act1_DEN_AttackOnDen.txt:1901`, `CombatEnded` (1) `Act1_CHA_Chapel.txt:1238`.
8. **Test dymny** (lupa, atrapa `Ext`/`Osi`, scratchpad): runner w walce i poza walką na AT 12 bez błędów Lua. Scenariusz watch: Lacerating ze zwrotem → OK, zwrot +1; dwa Aimedy w turze (drugi z kosztem 1) → ZŁY KOSZT + ZŁA BLOKADA; Splitting z 2 skokami → skoki 2.

### Scenariusz jednej walki z `!at_watch` (wszystkie koszty i oba cooldowny)
Walka z co najmniej 3 wrogami blisko siebie, start z pełną pulą. Tura 1: Aimed (akcja, 2 Tricki, ruch 3) → próba drugiego Aimed (przycisk ma być nieaktywny) → Szybka ręka (bonus). Tura 2: próba Szybkiej ręki (nieaktywna: raz na walkę) → Szybkie sztuczki włączone + Lacerating (+1 Trick, bez akcji) → zwykły Lacerating w ten sam cel (zwrot). Tura 3: Splitting w grupę (skoki). Tura 4: Salwa albo Echo. Okienko Trick Shot: „Tak” przy pierwszej okazji. Oczekiwane: każdy wpis OK, brak „ZŁA BLOKADA”.

### Ryzyka (VERIFY)
- `Armor.ArmorClass`, `BoostsContainer`, `DumpExport`, `GetAllComponentNames`, `SpellBookCooldowns`.
- Czy `UsingSpell` przychodzi przed pobraniem kosztu (watch to obchodzi próbką sprzed rzutu).
- Czy `CastedSpell` przychodzi dla rzutów przerwanych (watch zamyka wpis po 10 s z notatką).
- Czy interrupt Trick Shot wywołuje `UsingSpell`.

**check_mod:** PASS (WARN: DUMMY, 10× legacy). **Build:** 22:36, 1 920 801 B, zainstalowany; pak zawiera 17 plików `ScriptExtender/`.

## 2026-11-26: 3. przebieg (22:44), walka z `!at_watch` (23:01), Trick Shot nie działa

**`!at_test all` 22:44** (build 22:36; raport podaje AT 8, a nie 12): 161 PASS, **0 FAIL**, 28 SKIP, 26 N/A.
- `S.COOLDOWN.*` PASS: Aimed `OncePerTurn`, Szybka ręka `OncePerCombat`, Trick Shot `None`.
- Echo i Tarcza+Trick Shot znów idą poza walką.
- Pudło: boost `AC(100)` jest na manekinie (`BoostsContainer`: 0 → 1; komponentu `Armor` brak, `Stats` bez KP), a strzał i tak trafia. Razem z 21:25 (`RollBonus -50`) to mocna przesłanka, że `Osi.UseSpell` pomija rzut na trafienie → kandydat do N/A (do decyzji autora).

**Walka z `!at_watch` 23:01** (11 rzutów, `!at_spawn`):
- **Koszty Tricków:** wszystkie OK (Aimed 2, Split 1, Lacerating 1, Szybkie sztuczki +1, Salwa, Echo).
- **Akcje:** OK; wyjątek: Szybka ręka „ZŁY KOSZT” akcji. To błąd watcha (wzorzec `ActionPoint` trafiał w `BonusActionPoint`), poprawiony `%f[%w]`.
- **Cooldown:** `SpellBookCooldowns` czytelny (`OncePerTurn 6.0`, `OncePerCombat 1.0`). Brak drugiego Aimed w turze w logu (UI zablokował albo nie było próby). Szybka ręka 2× = dwie osobne walki (walka skończyła się po turze 1, `combat=False` przy 2 Splittingach), więc to nie błąd blokady.
- **Zwroty:** Lacerating +1 przy moim debuffie; Lacerating ze Szybkimi sztuczkami +2 = Lacerating + Ace (znacznik z wcześniejszego Splittinga).
- **Splitting w walce:** 4 i 3 skoki (statusy na celach 2+). Poza walką 0 skoków. `AT_ACE_MARK` + `PRIMED` na celu skoku w oknie Splittinga → możliwe, że skok liczy się jako pudło dla `AT_Ace_Miss` (sprzeczne z oceną „martwy wpis” w STAN; do sprawdzenia).
- **Trick Shot (Podstępny strzał):** okienko nie pojawiło się ani razu (zgłoszenie autora). Ostatnio działał przy 2a (25.11), z kosztem `Tricks:1`. Jedyna zmiana w danych interruptu od tamtej pory: `Cost "AT_Tricks:1"` (zmiana nazwy zasobu 17:47; diff z `backup/src_pre_AT_Tricks`). Po zmianie nazwy nietestowany. Hipotezy: ustawienie w panelu reakcji, koszt po zmianie nazwy, stan interruptu w save. Diagnostyka: nowa komenda `!at_diag trickshot` (`Tests/Diag.lua`, tylko odczyt, zapis `AT_Diag.json`).

**Build:** 23:10, 1 924 176 B, 19 plików `ScriptExtender/`, `check_mod` PASS.

## 2026-11-27: koncept v4 i Trick Shot jako przełącznik (Lua)

**Organizacja:** koordynator + agenci.
- Koncept v4: Opus.
- Rozpoznanie API Trick Shota: Sonnet, tylko odczyt.
- Rozpoznanie rzutu skoków Splittinga: Opus, tylko odczyt.
- Implementacja Trick Shota: Opus.

Wyniki sprawdzał koordynator: diff konceptu, grep wzorców vanilli, `check_mod`, `gen_registry --verify`, przegląd `TrickShot.lua` i nowych wpisów w danych.

### Krok 1: koncept v4
- `Arrow_Trickster_koncept_v4.md`; v3 → `_archive/Arrow_Trickster_koncept_v3.md`; `CLAUDE.md` i `docs/STAN_PROJEKTU.md` wskazują v4; `docs/koncept_v4_zmiany.md` z dopiskiem o wprowadzeniu.
- Wprowadzone: pkt 1, 3–9, 13–15 tabeli zmian z doprecyzowaniami autora:
  - Tempo: 1. tura +1; po turze z 0 Tricków +2, inaczej +1;
  - Szybkie sztuczki do 3× na turę;
  - jedna akcja bonusowa (wycięte poz. 3 i 15, przeliczona krzywa Showmana);
  - nowy Splitting (Lua);
  - Trick Shot jako przełącznik;
  - poziomy: do 12 bez UnlockLevelCurve, do 20 z nim;
  - tabela stanu warstw na początku dokumentu.
- **UnlockLevelCurve:** UUID `a2ffd0e4-c407-8642-2611-c934ea0b0a77` z jego `meta.lsx` (`BG3Reference/UnlockLevelCurve/Mods/.../meta.lsx:42`). `modsettings.lsx` profilu gry (18:50) nie zawiera tego moda (tylko GustavX, ArrowTrickster).
- **Do decyzji autora (oznaczone w v4):**
  - poziomy rang Trick Shota (k8/k10);
  - koszt Szybkich III przy jednej akcji bonusowej;
  - Moc na 1. celu Splittinga (dane: połowa, `Spell_Projectile.txt:222`);
  - zawartość wiersza „poziomy 13–20 (zwykłe)” w tabeli stanu.
- **Rozbieżności kod – v4 (do kolejnych kroków):**
  - Tempo w danych zawsze +2 (`Passive.txt:9`), także w 1. turze (`AT_Tempo_Reset`, `Passive.txt:36–41`);
  - stary Splitting wg DA (`Spell_Projectile.txt:225–247`, koszt 1 Trick, 18 m, `ProjectileCount 4`, przenoszenie 2 debuffów `AT_Split_Carry1/2`);
  - listy Ace z `AT_Split_Hop`;
  - Szybkie sztuczki tylko ranga I.

### Krok 2: Trick Shot jako przełącznik (`-- OWNS: TrickShot`)
- **Dane:**
  - `AT_TrickShot_I` (przełącznik; wzorzec vanilla `NonLethal`, Shared `Passive.txt:90–100`; `ToggleOnFunctors ApplyStatus(AT_TRICKSHOT_ON,100,-1)`, bez `ToggleOffContext` i bez `EnabledConditions` z zasobem);
  - `AT_TrickShot_Hit` (ukryta, `OnAttack`, trafienie + `AT_TRICKSHOT_ON` + lista SpellId z rejestru bez `AT_Split_Hop` i Salwy → `AT_TRICKSHOT_MARK` na cel);
  - statusy `AT_TRICKSHOT_ON`, `AT_TRICKSHOT_MARK` (czas 0), `AT_TRICKSHOT_DMG_I` (`OnApplyFunctors DealDamage(1d6,Piercing)`; wzorzec Gustav `Status_BOOST.txt:724`; widoczny w dzienniku walki).
- **Progresja i save:**
  - Poz. 2: `AT_TrickShot_I;AT_TrickShot_Hit;AT_ShieldOfTricks;AT_Volley_I`.
  - `AT_TrickShot` zostaje jako pusty ukryty wpis (DEPRECATED, żeby nie psuć save'a). Poza progresją = nadmiar w `!at_sync`, usuwa `!at_sync apply`.
  - Wpis interruptu `AT_Interrupt_TrickShot` usunięty (`Interrupt.txt` skasowany, bo pusty).
  - Loca: opis przełącznika (EN/PL, `version 2`), uchwyty interruptu usunięte.
- **Lua `Mechanics/TrickShot.lua`:**
  - `StatusApplied(cel, AT_TRICKSHOT_MARK, strzelec)`: przy Trickach ≥ 1: −1 Trick, `AT_TRICK_SPENT` na strzelca (Tarcza), `AT_TRICKSHOT_DMG_I` na cel ze źródłem = strzelec. Przy 0: nic, przełącznik zostaje.
  - Rangi: tabela `RANKS`, tylko I (k6, poz. 2). II/III: **blokada (poziomy do ustalenia przez autora)**.
  - Glyph (nie liczy) i Showman (neutralny): komentarze, bo mechanik jeszcze nie ma.
- **Narzędzia:**
  - rejestr: `interrupts: []`, `AT_Split_Hop` `trickshot_exempt`, pasywki `AT_TrickShot_I`/`_Hit`;
  - `gen_registry --verify`: lista TRICKSHOT względem `AT_TrickShot_Hit.Conditions` (33 listy, 0 różnic);
  - `check_mod`: sekcja 2 przerobiona na hook i przełącznik, `OWNS_DATA['TrickShot']` (FAIL przy interrupcie / `UnlockInterrupt` / `DealDamage`, koszcie albo `AT_TRICK_SPENT` w hooku; sprawdzone celowym zepsuciem).
- **Testy:**
  - static `S.TRICKSHOT.*`;
  - live `L2.TRICKSHOT.*` (ON, SPEND, DMG, SHIELD, NO_TRICKS, SPENT, NOT_VOLLEY, OFF);
  - combo `C.SHIELD_TRICKSHOT.NO_STACK` (teraz w walce);
  - `!at_watch` liczy +1 Trick za każde `AT_TRICKSHOT_DMG_*` w oknie rzutu;
  - `!at_diag trickshot` pokazuje przełącznik, flagę, hook, starą pasywkę i liczniki Lua.
- **Odstępstwo:** runner wyłącza włączony przełącznik na czas `!at_test` i włącza go po sprzątaniu, inaczej Trick Shot zjadałby Tricki w innych testach.
- **VERIFY:**
  - 5. argument `Osi.ApplyStatus` jako źródło obrażeń statusu;
  - puste `causee` w `StatusApplied` (zapas: jedyna postać AT z `AT_TRICKSHOT_ON` w 40 m);
  - `Ext.Stats.Get` dla nieistniejącego wpisu.
- **Ryzyka w grze:**
  - czy status z czasem 0 zadaje 1k6 i komu przypisuje obrażenia;
  - czy `AT_TRICKSHOT_ON` przetrwa wczytanie save'a i odpoczynek;
  - co gra zrobi z interruptem odblokowanym w starym save'ie (wpisu już nie ma);
  - `!at_watch` może dać fałszywy „ZŁY KOSZT”, gdy w jednym rzucie jest zwrot i Trick Shot (kolejność zdarzeń).
- **Test dymny** (atrapa, scratchpad): `smoke_trickshot.py` 15/15, `smoke_combat_ts.py` (wszystkie `L2.TRICKSHOT.*` PASS; 2 FAIL-e = atrapa), `smoke.py`/`smoke_combat.py`/`smoke_watch.py` bez błędów Lua.
- **check_mod:** PASS (73 wpisy, loca 123/123/123). **Build:** 2026-11-27 00:07, 1 931 024 B, 20 plików `ScriptExtender/`, zainstalowany.

### Krok 3 (Splitting): wstrzymany do decyzji autora
Rozpoznanie rzutu skoków (szczegóły w raporcie dla autora 2026-11-27):
- **Silnik daje prawdziwy rzut skoku przez `SpawnExtraProjectiles`.** Strzała rykoszetu vanilli (Shared `Spell_Projectile.txt:2446–2486`) dziedziczy `SpellRoll Attack(AttackType.RangedWeaponAttack)` (:7) i ma `SpellFail` na skokach.
- **Ułatwienie warunkowe:** drugi argument `Attack(...)` (`Spell_Target.txt:3141`).
- **Brak krytyka:** `DISABLE_CRITICALHITS` (`Status_BOOST.txt:314`).
- **Cel z Lua:** status-znacznik w `ExtraProjectileTargetConditions` (NIEPOTWIERDZONE, brak wzorca).
- **Rzut liczony w Lua (wersja autora):** KP i premia w SE v33 zawodne (manekin bez komponentu `Armor`); pudło nie trafia do `OnAttack`.

## 2026-11-27 01:31: build próbny skoków Splittinga (wybór autora: A)

**Decyzja autora:** cel skoku nie musi być wskazany przez Lua. Wystarczy zwykły rykoszet na więcej celów, byle w inny cel. Wariant z znacznikiem `AT_PROBE_NEXT_k` wycięty.

- **Dane** (`Stats/Generated/Data/AT_PROBE.txt`, do usunięcia po próbie):
  - `AT_Probe_Ctrl` + `AT_Probe_Ctrl_Hop1..4` (do 5 celów);
    - baza: `using "Projectile_MainHandAttack"`, bez `IsAttack`, jak vanilla Ricochet (Shared `Spell_Projectile.txt:2446-2486`);
    - skok: 9 m, spawn tylko w `SpellSuccess` (pudło przerywa);
    - wykluczenie trafionych: `AT_PROBE_HIT` w `SpellProperties` i `not HasStatus('AT_PROBE_HIT')` w `TargetConditions` skoków (wzorzec Honour EnnervationRay `Spell_Projectile.txt:24, :56`) plus `IgnorePreviouslyPickedEntities` (DA `:191`);
  - `AT_PROBE_NOCRIT` na strzelcu w `SpellSuccess` startera: skoki bez krytyka;
  - `AT_PROBE_AC100` (wymuszone pudło), `AT_PROBE_CRIT` (próg krytyka 1);
  - ukryta `AT_Probe_Watch` (OnAttack → `AT_PROBE_SAW_HIT/MISS/CRIT`): czy skoki docierają do OnAttack (warunek dla Asa).
- **Lua:**
  - `Tests/Probe.lua`: `!at_probe give|remove|spawn|clear|ac on/off|crit on/off|log|status`, log `AT_ProbeLog.json`, werdykt po 4 s;
  - `Tests/Spawn.lua`: wspólne `S.CreateHostiles` i `S.Delete`;
  - `QoL_ProgressionSync`: wpisy próby nie są nadmiarem.
- **Narzędzia:** rejestr z flagą `probe`, `check_mod` pilnuje, żeby próba nie trafiła do list ani progresji. Test `S.PROBE.STATS`.
- **Pobieranie dopłat:** w Lua po trafieniu, jak w Trick Shocie. Danych (`UseActionResource`) nie sprawdzano.
- **Do sprawdzenia w grze:**
  - czy skoki w ogóle lecą;
  - prawdziwy rzut i pudło;
  - OnAttack na skokach;
  - brak krytyka na skokach przy krytyku startera;
  - brak powtórek celu.
- **Wyniki:** `check_mod` PASS, `gen_registry --verify` 34 list, 0 różnic. Build 1 947 064 B zainstalowany.

## 2026-11-27: sesja projektowa autora, zmiany w koncepcie (bez kodu i danych)

**Zakres:** tylko `Arrow_Trickster_koncept_v4.md`, ten log i `docs/STAN_PROJEKTU.md`. Kod, dane moda i rejestr bez zmian. Kopia konceptu sprzed zmian: `_archive/Arrow_Trickster_koncept_v4_przed_2026-11-27.md`.

**Wstrzymane:** prace nad Trick Shotem (`Mechanics/TrickShot.lua`, `!at_diag trickshot`, testy `S.TRICKSHOT.*`, `L2.TRICKSHOT.*`, `C.SHIELD_TRICKSHOT.NO_STACK`). Mechanika usunięta z konceptu. Z kodu i danych nic nie skasowano; usunięcie osobnym zadaniem.

### Decyzje autora (wprowadzone do konceptu)
- **Bilans (pkt 2, 3):** cel 2–3 pełne tury na walkę, potem floor = Tempo (start tury z min. 2 Tricków po turze z 0 lub 1) + Splitting bez skoków + Detonator.
- **Zasób (pkt 3):** pula i odnowa bez zmian.
  - Ciemność: −1 do kosztu końcowego, min. 1, nie podnosi kosztu 0, nie obejmuje dopłat za skoki Splittinga.
  - Tabela kosztów:
    - usunięte Trick Shot i Odpowiedź ogniem;
    - Detonator 0 bez opcji +1;
    - Szybkie sztuczki 1/2/4/8…;
    - Sentinel I 2 / II 4 / III w rundzie 2/3/6/10/15;
    - Umbral Step wg rang;
    - Znikający łucznik: reakcja + 1.
  - „Wydano Tricka” słucha tylko Tarcza.
  - Tempo kasują zwykły atak i Sentinel I/II. Zdanie „reakcje nie zabierają Tempo” usunięte.
- **Debuffy (pkt 4):** lekkie wchodzą rzutem k20 z ułatwieniem (Lua), sukces od 7 (91%), także przy wzmocnieniu I → II. „Wchodzą w 100%” usunięte. Ciężkie bez zmian, źródła: tylko Piercing.
- **Skille (pkt 5):**
  - Lacerating: 1 debuff, bez par; II od razu poziom II na celu z innym twoim debuffem; III +1 tura wszystkim twoim debuffom.
  - Salwa: I 4 m / 2 zestawy / pół Mocy, II pełna Moc, III 6 m + 3. zestaw, bez obniżonego progu krytyka.
  - Echo: I 50%, II 100%, III wybuch 4 m, czyszczenie, 150%; bez przeskoku.
  - Splitting: bez ewolucji, Moc pełna na 1. celu, pół na skokach.
  - Aimed III: −50% ruchu zamiast unieruchomienia, Step dozwolony.
  - Umbral Step: poz. 2, I / II za 2 / III za 3 + 24 m.
  - Glyph: bez ewolucji, od 2. rundy walki (Lua), koszt 3.
  - Piercing: I 1,5 m + lekki debuff, II 2 m + przewrócenie, III 2,5 m + przewrócenie z dłuższym leżeniem; poz. 8 = ranga II.
  - Teleporting: raz na turę, także na sojusznika, bez obrażeń, bez ewolucji.
  - Detonator: czyści twoje debuffy, bez opcji „nie schodzą”.
  - Umbral Sentinel: poz. 1, bez reakcji, I/II/III (III na 13, własna ranga).
- **Pasywki (pkt 6):**
  - Moc 1k4–4k4 (1/5/9/13), maks. 4k4.
  - Trick Shot usunięty.
  - Tarcza: tymczasowe HP = Dex + Cha za każdy Trick, sumowanie do 3 × poziom (Lua).
  - Showman: pełny mod Cha od 2. skilla, neutralne Step i Szybka ręka.
  - Szybkie sztuczki: jedna pasywka od 3, bez rang, 1/2/4/8, bez limitu.
  - Drabinka: krytyk dowolnego skilla, zabójstwo, 4. skill w Showmanie.
  - Znikający łucznik: poz. 9, zwykła pasywka.
  - Usunięte: Krytyk Salwy, przełącznik obrony, Odpowiedź ogniem, przeginki ze wspólnej puli.
  - Nowe stałe pasywki 14–18 (Przepływ, Długi pokaz, Rozpęd, Ostatni trik, Wielki pokaz) i capstone Wielki finał (20).
- **Ekonomia (pkt 7):** jedna akcja bonusowa, +1 akcja na 10 i 20, raz na turę także Teleporting, nowa krzywa Showmana (3 / 5 / 10 / 20).
- **Obrona (pkt 8):** Tarcza, Evasion, Znikający łucznik, Sentinel. **Biegłości (pkt 9):** featy 4/8/12/16.
- **Progresja (pkt 11):** nowe tabele 1–20; Umbral Step w Akcie 1.
- **Otwarte (pkt 13):** usunięte X Glypha, próg krytyka AoE, koszty Odpowiedzi/Znikającego, rangi Splitting/Teleporting/Glyph/AoE III, przeginki i capstone, zaokrąglenie Mocy; dodane wartości debuffów i dip Sentinela.
- **Prototyp (pkt 16):** wartości robocze i zakres poprawione; ryzyko tymczasowego HP przez BG3SE i rosnącej dopłaty Szybkich.
- **Odrzucone (pkt 14):** nowa pozycja „Sesja 2026-11-27”.

### Ryzyka (nowe)
- BG3SE: czy da się ustawić tymczasowe HP z Lua (Tarcza, sumowanie z limitem).
- Rosnąca dopłata Szybkich sztuczek (1/2/4/8) przy decyzji 1 (koszt widoczny i blokada w danych).

### Do decyzji autora
Lista [Q1]–[Q12] w koncepcie, pkt 13 „Do decyzji autora (sesja 2026-11-27)”.

## 2026-11-27: odpowiedzi [Q1]–[Q12], koncept v5

**Zakres:** tylko dokumenty. Kod, dane moda i rejestr bez zmian.

**Pliki:**
- `Arrow_Trickster_koncept_v4.md` → `Arrow_Trickster_koncept_v5.md`; v4 po zmianach z 27.11 → `_archive/Arrow_Trickster_koncept_v4.md`.
- Nagłówek: „Wersja 5, 2026-11-27. Poprzednia: `_archive/Arrow_Trickster_koncept_v4.md`”.
- `CLAUDE.md`:
  - odwołania do v5;
  - 13–20 jako stałe pasywki (rdzeń zamknięty na 12);
  - checklista pkt 2 bez Trick Shota (zostają listy Ace i `AT_QuickTricks`);
  - pkt 1: zakres `AT_MocHalf` wg v5.
- `docs/STAN_PROJEKTU.md`:
  - sekcja „Koncept v5”;
  - zatwierdzona kolejność migracji: 0 Trick Shot, 1 Tempo, 2 rzut k20, 3 Splitting, 4 Tarcza, 5 dalej;
  - odwołania do v5.

**Odpowiedzi autora → zmienione punkty v5:**
- **[Q1] pkt 3, pkt 16:** Tempo +2 przy 0, +1 przy 1+ (bez zmian od v4). „Min. 2 na start tury” to skutek, nie osobna reguła.
- **[Q2] pkt 4, pkt 15 (mechanizmy):** k20 przy każdym nowym nałożeniu lekkiego debuffa:
  - Lacerating (także II): jeden rzut;
  - Salwa: jeden rzut na cel na zestaw;
  - Splitting: jeden rzut na skok, obejmuje przenoszenie i Okulawienie;
  - bez rzutu: Echo (odświeża i wzmacnia) i Piercing (tylko rzut na Siłę).
- **[Q3] pkt 5 Echo, pkt 6 Moc:** III to wybuch 4 m, 150% obrażeń powrotu wszystkim w strefie; Moc pełna na głównym, połowa na pozostałych. Wybuch zastępuje odświeżenie i czyści tylko twoje debuffy, tylko na celu głównym.
- **[Q4] pkt 5 Splitting:** krytyk 1. celu liczy się do drabinki. Skoki bez krytyka.
- **[Q5] pkt 5 Umbral Step:** 18 / 21 / 24 m.
- **[Q6] pkt 5 Piercing:** lekki debuff na każdej randze; przewrócenie z tym samym rzutem na Siłę (jeden rzut na oba efekty).
- **[Q7] pkt 4, pkt 14:** unieruchomienie wypada z ciężkich debuffów (dopisane do Odrzuconych). Zostaje przewrócenie (liczy się do Detonatora). „Pewny cel” z Aimeda (status strzelca) bez zmian.
- **[Q8] pkt 5 Detonator:** czyści wszystkie twoje debuffy na celu; limit 2/3/4 = limit detonowanych kości (obrażeń); przeskok rangi III też czyści.
- **[Q9] pkt 5 Sentinel:** nie buduje Show; postawa włączana za darmo, koszt schodzi przy każdym przechwyceniu.
- **[Q10] pkt 6 Moc:** połowa = max(1, n/2 w dół): 1k4/1k4/1k4/2k4 (zgodnie z `AT_MocHalf`).
- **[Q11] pkt 5:** Szybka ręka III bez zmian.
- **[Q12]:** koncept v5.
- **pkt 13:** sekcja pytań usunięta, znaczniki [Q#] usunięte.

## 2026-11-27: krok 0, usunięcie Trick Shota

**Zadanie:** krok 0 kolejki migracji (zatwierdzony przez autora). Trick Shot usunięty z konceptu (v5 pkt 14), więc znika też z moda. Odwraca krok 2 wpisu „koncept v4 i Trick Shot jako przełącznik (Lua)”.

### Usunięte
- **Lua:**
  - `Mechanics/TrickShot.lua` (`-- OWNS: TrickShot`, jedyny listener `StatusApplied` dla `AT_TRICKSHOT_MARK`, przez `Events.On`; `Core/Events.lua` bez zmian, bo `StatusApplied` nadal słucha `!at_watch`);
  - `Tests/Diag.lua` w całości (`!at_diag` miał tylko temat `trickshot`);
  - oba `Ext.Require` w `BootstrapServer.lua`.
- **Testy:**
  - `S.TRICKSHOT.*` i wiersz `TRICKSHOT` w `S.LISTS` (`Tests/Cases/Static.lua`);
  - `L2.TRICKSHOT.*` razem z licznikiem `AT_TRICK_SPENT` i importami `Events`/`TS` (`Tests/Cases/Live.lua`);
  - `C.SHIELD_TRICKSHOT.NO_STACK` (`Tests/Cases/Combo.lua`). Bez Trick Shota nie ma drugiego `AT_TRICK_SPENT` w jednym rzucie. Sumowanie Tarczy przy kolejnych wydanych Trickach sprawdza już `L2.SHIELD.NO_STACK` (Live), więc wariant bez TS byłby duplikatem;
  - wyłączanie przełącznika przed `!at_test` (`Tests/TestRunner.lua`);
  - liczenie `AT_TRICKSHOT_DMG_*` w oczekiwanym koszcie `!at_watch` (`Tests/Watch.lua`).
- **Dane:**
  - statusy `AT_TRICKSHOT_ON`, `AT_TRICKSHOT_MARK`, `AT_TRICKSHOT_DMG_I` (`Status_BOOST.txt`);
  - logika pasywek `AT_TrickShot_I` (przełącznik) i `AT_TrickShot_Hit` (hook `OnAttack`);
  - poz. 2 w `Progressions.lsx`: `AT_ShieldOfTricks;AT_Volley_I`.
- **Ikona:** `art/icons/AT_Icon_TrickShot.png` przeniesiona do `_archive/icons/` (grafika autora, nie skasowana). Build usunął ją z atlasu (9 ikon) i skasował 4 DDS.
- **Loca (EN i PL):**
  - uchwyt opisu `he160290…` usunięty;
  - opis Tarczy `hab94abc2…` bez zdania o Trick Shocie, `version 2` w obu xml i w `Passive.txt`;
  - nazwa `h334c9cc0…` („Trick Shot” / „Podstępny strzał”) zostaje dla pustych wpisów (niżej).
- **Rejestr i narzędzia:**
  - `tools/at_registry.json`: flaga `trickshot_exempt` (opis + 15 spelli), pasywki `AT_TrickShot_I/_Hit`;
  - `gen_registry.py`: lista `TRICKSHOT` i jej porównanie z hookiem;
  - `check_mod.py`: `TRICKSHOT_EXEMPT`, `TRICKSHOT_HOOK/_TOGGLE`, sekcja 2, `OWNS_DATA['TrickShot']`, wyjątek literału `AT_Interrupt_TrickShot`.
- **Komentarze w danych:** `Spell_Shout.txt` (Szybka ręka, powrót Echa), `Status_BOOST.txt` (`AT_TRICK_SPENT`), `Passive.txt` (nagłówek 2a, `AT_TrickSpent_Track`, `AT_Volley_I`). Komentarze `R.interrupts` w Static/TestRunner i nagłówek `Tests/Probe.lua` poprawione.
- **UUID:** Trick Shot nie miał własnych UUID (spelle, pasywki i statusy ich nie mają), więc `uuid_registry.md` bez zmian.

### `check_mod` sekcja 2 bez Trick Shota
- **Lista bazowa = Ace** (`AT_Ace_Miss.Conditions`):
  - każde `SpellId` istnieje i jest `SpellData`;
  - WARN: spell `AT_` z rzutem `Attack(...)` spoza listy (kontrola z hooka TS, ten sam zbiór, bo dotąd Ace = TS + wyjątki).
- **Listy pochodne:** `AT_Ace` (StatsFunctors) = baza; Szybkie sztuczki = każdy spell z bazy kosztujący akcję.
- **Nowa kontrola `DEPRECATED_STUBS`:**
  - wpis tylko z `DisplayName` i `Properties "IsHidden"`;
  - zero odwołań z danych;
  - nigdy w `PassivesAdded/Removed`.
  - Wpis skasowany całkiem przechodzi.
- **Sprawdzone celowym zepsuciem** (kopie w scratchpadzie, przywrócone): 3 FAIL-e (pasywka w progresji, dodatkowe pole, odwołanie z `AT_Split_Track`).

### Co zostało i dlaczego (decyzja: puste wpisy DEPRECATED)
- `AT_TrickShot`, `AT_TrickShot_I`, `AT_TrickShot_Hit` = puste ukryte `PassiveData`:
  - tylko nazwa i `IsHidden`;
  - bez ikony, opisu i logiki;
  - poza progresją.
- **Powód:** save `AT_TEST_13` (i AT 8) może mieć te pasywki z buildów 00:07–01:31 (`QoL_ProgressionSync` dodawał je automatycznie na poz. 2).
  - Gdy stat istnieje, pasywka zostaje w `PassiveContainer`. Wtedy `!at_sync` pokaże ją jako nadmiar, a `!at_sync apply` zdejmie ją przez `Osi.RemovePassive` (decyzja 3).
  - Bez statu nie wiadomo, czy silnik ją po cichu porzuci, czy zostawi wiszące odwołanie, którego sync może nie usunąć.
- **Dlaczego nie skasowane:** z logów tego nie da się rozstrzygnąć.
  - Jedyny ślad to `AT_ProbeLog.json` 01:49: save wczytał się po skasowaniu `AT_Interrupt_TrickShot`.
  - To dotyczy interruptu, nie pasywek. Logi SE i gry (`bin/gold.*.log`) nie mają wpisów o brakujących statach.
- Kod sync bez zmian: pasywki spoza progresji są nadmiarem z definicji.
- Przy pustych wpisach w `Passive.txt` stoi komentarz `DEPRECATED (krok 0, 2026-11-27)`.

### Ryzyka save'a
- **`AT_TRICKSHOT_ON`** (czas −1, `IgnoreResting`):
  - jeśli przełącznik był włączony w save, status jest na postaci, a jego stat już nie istnieje;
  - oczekiwane: silnik porzuca status bez statu przy wczytaniu. Niepotwierdzone;
  - status nic nie robił (zero Boosts), a Lua, która go czytała, już nie ma.
- **Przełącznik na pasku skrótów:** po wczytaniu `AT_TrickShot_I` jest ukryty i bez `IsToggled`. Na pasku może zostać pusty lub martwy slot do czasu `!at_sync apply`.
- **`MARK` i `DMG_I`:** czas 0, w save ich nie ma.

### Wynik
- `check_mod`: **PASS** (86 wpisów, loca 137/137/137, Ace 14 SpellId, DEPRECATED 3, atlas 9 ikon). WARN tylko DUMMY i legacy.
- `gen_registry --verify`: 33 listy, 0 różnic (było 34 z `TRICKSHOT`).
- `trickshot` w kodzie i danych zostaje tylko w:
  - trzech pustych wpisach i komentarzu DEPRECATED (`Passive.txt`);
  - `DEPRECATED_STUBS` w `check_mod.py`;
  - komentarzach `AT_PROBE.txt` (próba, nie ruszana; odwołują się do wzorców, których już nie ma).
- „trick shots” w opisie klasy i zasobu (EN, uchwyty `h9e54ad66…`, `ha2870e3c…`) to ogólne określenie strzałów, nie nazwa mechaniki. Bez zmian.
- **Build:** 2026-11-27 11:33, 1 770 569 B, 19 plików `ScriptExtender/` (18 Lua + `Config.json`; −`TrickShot.lua`, −`Diag.lua`), zainstalowany. `ProgressionData.lua` poz. 2: `AT_ShieldOfTricks`, `AT_Volley_I`.

### Test (autor)
1. Save `AT_TEST_13`, konsola SE: `!at_sync` (suchy przebieg). Oczekiwane w „nadmiar pasywek” te z `AT_TrickShot`, `AT_TrickShot_I` i `AT_TrickShot_Hit`, które postać ma. Brak = silnik je porzucił, też OK.
2. `!at_sync apply`, potem znów `!at_sync`: nadmiar pusty. Sprawdzić pasek (brak przełącznika Podstępnego strzału) i panel pasywek.
3. `!at_test all`: brak przypadków `*TRICKSHOT*`, reszta jak w 3. przebiegu.
4. Po potwierdzeniu, że save jest czysty, puste wpisy można skasować (pytanie do autora).

## 2026-11-27: odpowiedzi autora na pytania o rzut k20 i Tarczę

**Zakres:** dokumenty (koncept v5 pkt 4 i pkt 6, ten log). Kod i dane bez zmian. Pytania z raportu `_staging/Research_k20_Tarcza/RAPORT.md`.

- **Q-A1:** wynik rzutu pokazywany z wartością; komunikat wymyśla Claude (propozycja EN/PL do akceptacji przy integracji).
- **Q-A2:** nieudane wzmocnienie I → II: I zostaje bez odświeżenia czasu.
- **Q-A3:** ponowne nałożenie Odsłonięcia bez rzutu.
- **Q-A4:** Salwa: 1 rzut na przeciwnika (porażka = brak zestawu na tym celu).
- **Q-A5:** kolejność buildów: Lacerating, potem Salwa, Splitting w migracji 3.
- **Q-B1:** limit 3 × poziom = suma nadana w walce.
- **Q-B2:** minimum 1 za Trick.
- **Q-B3:** Tarcza dokłada się do innych źródeł tymczasowego HP → backend „health” (zapis wprost) jako podstawowy.
- **Q-B4:** po walce tymczasowe HP z Tarczy znika (nie przechodzi między walkami). Interpretacja Claude'a odpowiedzi „całe tymczasowe hp, nie można stakować”; do potwierdzenia, czy zdejmować też tymczasowe HP z innych źródeł.
- **Q-B5:** poza walką brak Tarczy.
- **Q-B6:** zgoda na 60 statusów-progów jako plan zapasowy. Uwaga: w tym wariancie silnik bierze większą wartość, więc dokładanie do innych źródeł (Q-B3) nie zadziała.

## 2026-11-27: test kroku 0, odpowiedzi autora, migracja 1 (Tempo) wpięta

**Test kroku 0** (`AT_TestReport.json` 12:22, build 11:33, AT 8): 191 PASS, 0 FAIL, 27 SKIP, 26 N/A; `S.CHAR.PASSIVES_EXTRA` i `S.CHAR.SPELLS_EXTRA` puste (save czysty po `!at_sync apply`). Runda 2 próby Splittinga: `AT_ProbeLog.json` bez nowego zapisu (ostatni 01:49).

**Odpowiedzi autora:**
- Tempo [1]–[9], Tarcza (pakiet `_staging/Shield`) [1]–[7], krok 0 [1]–[3]: **wartości domyślne** z pakietów.
- k20 (`_staging/DebuffRoll`): domyślne, w tym komunikat W1, napis też przy sukcesie; Salwa II/III: domyślne; **dopisać rzut do opisów Laceratinga i Salwy**; **cel zabity tym samym strzałem: bez rzutu, z napisem**.
- Splitting (`_staging/Splitting`): P1 cel wybiera **silnik** (nie „najbliższy”), P2 krytyki skoków **zostawić**, P3 Okulawienie na 1. celu przez k20 **tak**, P4 przenoszony debuff **wchodzi** na I (II, gdy cel już go ma), P5 dopłaty po łańcuchu **OK**, P6 cel zabity skokiem: dopłata tak, debuffy nie **OK**.
- Do wprowadzenia w koncepcie przy integracji Splittinga: pkt 5 „najbliższy wróg” → „cel wybiera silnik”, „skoki nie mogą być krytyczne” → skoki mogą krytykować.

**Migracja 1, Tempo (`-- OWNS: Tempo`), wg `_staging/Tempo/INTEGRACJA.md`:**
- Lua: `Mechanics/Tempo.lua`, `Tests/Cases/Tempo.lua`, 2× `Ext.Require`; `Core/Events.lua`: `EnteredCombat = 2`, `LeftCombat = 2`.
- Dane: `AT_Tempo` bez `StatsFunctorContext`/`Conditions`/`StatsFunctors` (opis `;2`), `AT_Tempo_Reset` pusta, `AT_Tempo_Track` bez zmian (hook), `AT_TEMPO_ATTACKED` opis `;2` (status dalej niewidoczny, domyślne pytania 5).
- Loca EN/PL v2: opis Tempo (+2 / +1 / 1. tura +1) i znacznika.
- `check_mod.py`: `_tempo_logic_in_data` w `OWNS_DATA['Tempo']`. `at_registry.json`: tylko opisy.
- Poprawka: etykieta testu `AT_MAX` → `EQ_MAX` (check_mod traktował ją jak literał statu).
- `check_mod` PASS, `gen_registry --verify` 33 list / 0 różnic. **Build 12:27, 1 783 283 B**, 21 plików `ScriptExtender/`, zainstalowany.
- Scenariusz testu: `_staging/Tempo/INTEGRACJA.md`, sekcja „Scenariusz testu w grze”. VERIFY tamże.

## 2026-11-27 13:30: Tempo potwierdzone w grze, runda 2 próby Splittinga, decyzja A

**Tempo (`AT_TempoLog.json` 13:17, build z dziennikiem do pliku):** zgodne z regułą:
- 1. tura +1 (`first`), po turze z 0 Tricków +2 (`zero`), z 1+ +1 (`some`), po zwykłym ataku +0 (`attack`); pula nie przekracza maksimum; `dup` = 0 (E11 nie wystąpiło w Osiris).
- Wykrycie ataku: hook w danych (`atkStatus`) i Osiris (`CastedSpell`/`UsingSpell`, `Projectile_MainHandAttack`) zgodne w 2/2 turach z atakiem. Kandydat do `DETECT = "osiris"` (decyzja później).
- Dziennik: `Mechanics/Tempo.lua` zapisuje `AT_TempoLog.json` (konsola SE nie jest zapisywana).
- Na save'ie dwie postacie z Tempo (maks. 5 i 6).

**Runda 2 próby Splittinga (build 11:33):**
- Skok na cel z `AT_PROBE_AC100`: OnAttack zgłasza pudło (`SAW_MISS`), ale wykonuje się `SpellSuccess` skoku i cel traci pełne obrażenia (-9). `SpellFail` się nie wykonuje. Pudło skoku **nie blokuje** `SpellSuccess` ani obrażeń z danych.
- Łańcuch zatrzymał się po 1 skoku mimo celu w zasięgu (przyczyna niewyjaśniona; w innym logu doszedł do 5 celów).
- Statusy próbne zaśmiecały dziennik walki (brak flag): dodane `DisableOverhead;DisableCombatlog;DisablePortraitIndicator;IgnoreResting` (build 12:5x). Zasada: wszystkie ukryte znaczniki mają te flagi.
- **Decyzja autora: wariant A.** Skok w danych bez obrażeń i efektów; obrażenia, Moc, debuffy, Ace nakłada Lua po zdarzeniu trafienia. Pakiet `_staging/Splitting` w przeróbce.

## 2026-11-27 13:50: migracja 2 (build 1): rzut k20 Laceratinga wpięty

Wg `_staging/DebuffRoll/build1_Lacerating/INTEGRACJA.md` (`-- OWNS: DebuffRoll`).
- Dane: 6 wariantów Laceratinga nakłada zadanie `AT_DREQ_*` (SpellSuccess 9xx -> 66x znaków), +26 statusów (zadania, `AT_DROLL_OK_07..20`, `AT_DROLL_FAIL_01..06`), +22 uchwyty loca EN/PL. Komunikat: wariant 1 („Trick landed (14)” / „Trik udany (14)”), napis także przy sukcesie.
- Opis Laceratinga (uchwyt `hcd5f6c2a…`) v2: dopisane zdanie o rzucie k20 (odpowiedź autora „dopisać”); `;2` w `AT_Lacerating` i `AT_Lacerating_Base`.
- Lua: `Mechanics/DebuffRoll.lua`, `Tests/Cases/DebuffRoll.lua`, `Ext.Require` x2; testy: wymuszony sukces rzutu w `ProbeCost`, `L2.LACERATING` (2 miejsca), sprzątanie RNG w `cleanup` (TestRunner.lua, Live.lua).
- `check_mod.py`: `OWNS_DATA['DebuffRoll']` i `_debuffroll_hooks`. `check_mod` PASS (112 wpisów, loca 159/159/159), `gen_registry --verify` bez zmian.
- Otwarte: odpowiedź autora na P8 „bez rzutu z napisem” (cel zabity tym samym strzałem) jest niejednoznaczna; w kodzie: brak rzutu i brak napisu. Do wyjaśnienia.
- Scenariusz testu: `_staging/DebuffRoll/build1_Lacerating/INTEGRACJA.md`, sekcja „Scenariusz testu w grze”; kluczowe VERIFY: V2 (`StatusApplied` dla statusu o czasie 0), V5 (napis nad celem i w dzienniku).

## 2026-11-28: build zbiorczy (decyzja autora: zamknięcie etapu jednym buildem)

**Odstępstwo od decyzji 2 (jedna mechanika na build):** autor zażądał jednego zbiorczego buildu i testów próbnych. Każda mechanika ma własny log i przełącznik (`M.BACKEND`, `M.DETECT`, `M.SHOW`, `DMG_MODE`/`MOC_MODE`), więc regresję da się przypisać; kopia drzewa sprzed integracji: `backup/pre_integration_2026-11-28/`.
- **Wpięte:** DebuffRoll build 2 (Salwa, 1 rzut na przeciwnika), Splitting wariant A (`-- OWNS: SplitCarry/SplitSurcharge/SplitHopDamage`; obrażenia, Moc, debuffy skoku nakłada Lua po zdarzeniu trafienia; skok w danych bez obrażeń), Tarcza (`-- OWNS: Shield`, backend `health`, `END_POLICY shield_last`, `Events.OnComponent`), próba rundy 3 (`AT_PROBE_DMG.txt`, `Tests/Probe_Dmg.lua`, `AttackedBy = 7`).
- **Logi:** `Core/Log.lua` zapisuje każdą linię `[AT]` do `AT_ScriptLog.txt` (bufor 8000 linii, zapis z opóźnieniem 1 s, dołącza poprzedni plik po wczytaniu save'a, znacznik „NOWA SESJA LUA”); `Log.File` tylko do pliku.
- **Decyzje autora:** Splitting wariant A; reszta pytań Splittingu Q1–Q5 jako wartości domyślne (Q1 opcja B, jeśli status nie bierze broni strzelca; Q2 przybliżony krytyk; Q3 nazwa robocza; Q4 pocisk po pudle bez obrażeń; Q5 skok bez efektów broni). P8 DebuffRoll („bez rzutu z napisem”) nadal niejednoznaczne: w kodzie bez rzutu i bez napisu.
- **check_mod PASS** (140 wpisów, loca 159/159/159, 28 plików Lua), `gen_registry --verify` 33/0. **Build 13:30, 1 865 853 B**, 29 plików `ScriptExtender/`.
- Lista testów dla autora: `docs/TESTY_ZBIORCZE.md`.

## 2026-11-28 15:20: wyniki testów zbiorczych i poprawki

**Z logów (`AT_ScriptLog.txt`, `AT_ShieldProbe.json`, `AT_ProbeDmgLog.json`, `AT_TestReport.json`) i obserwacji autora:**
- **Rzut k20 (Lacerating, Salwa): logika działa** (32 rzuty w logu; force 1 1 = porażka bez debuffa, I zostaje bez odświeżenia; II po sukcesie; Odsłonięcie ponownie bez rzutu; Salwa: osobny rzut na każdy cel, porażka = brak zestawu). **Napis wyniku niewidoczny**: status `AT_DROLL_*` z czasem 0 znika od razu (napis przekreślony nad celem). Poprawka: `M.SHOW_SEC = 6.0` (plan B).
- **Splitting: debuffy nie wchodziły** (Okulawienie, przenoszenie). Przyczyna: `pcall(Ext.Require, ...)` w trakcie gry zawodzi (Ext.Require działa tylko przy ładowaniu plików); log: `split: brak Mechanics/DebuffRoll.lua`. Ten sam wzorzec w `TestRunner.lua` (SH.Rebase) i `Watch.lua` (dopłaty Splittinga): wszystkie zamienione na `Ext.Require` przy ładowaniu. Łańcuch: dopłaty 0/1/3/5/5 zgodne, stop przy braku Tricków i braku celu, obrażenia skoków w dzienniku (bez nazwy źródła).
- **Tarcza działa**: probe zapisu wprost OK (5 → 65, trzyma się po czasie, zmianie zbroi, save/load, pochłania obrażenia). `FALSE_LIFE` nałożone po Tarczy nadpisuje temp HP (65 → 7), nie dokłada. W walce: +7 za Trick do limitu 39/39 (AT 13 × 3); „brak zmian” po Laceratingu i Aimedzie u autora = osiągnięty limit (zgodnie z regułą sumy). Po walce znika.
- **Tempo**: bez regresji (log).
- **Próba rundy 3**: tryby obrażeń nie zostały przetestowane (wpisano dosłownie `s|x2|f|...`; instrukcja była niejednoznaczna). Poprawka: `!at_pdmg mode` odrzuca nieznany tryb. Hook B (`AT_Probe_DmgH`) potwierdzony: obrażenia kłute z broni + Moc (Force), źródło = strzelec, przyczyna `Passive`.
- `L2.SPLIT.MISS_NODMG` FAIL (HP 489/510 przy pudle skoku w teście z `UseSpell`): do sprawdzenia w normalnej walce.
- Otwarte: brak tooltipów (zgłoszenie autora, do doprecyzowania), Salwa w dzienniku jako „Atak ręką główną”, nad celem tylko Krwawa rana bez Okulawienia (kosmetyka).
- check_mod PASS. Build wymaga zamknięcia gry (pak zablokowany przez `bg3_dx11.exe`).

## 2026-11-28 15:06: znacznik Tarczy, odstęp napisów, build

- **Tarcza (zgłoszenie autora: nie widać, skąd temp HP):** nowy status `AT_SHIELD_MARK` (ikona i nazwa Tarczy, opis uchwyt `he8cc5ddc…` EN/PL, bez Boosts, `RemoveConditions not HasTemporaryHP()` / `RemoveEvents OnDamage`, bez napisu i wpisu w dzienniku). `Shield.lua` nakłada go przy każdym nadaniu (`env.mark`), zdejmuje na końcu walki.
- **Napisy nad głową:** `DebuffRoll` nakłada kolejne statusy co `M.STAGGER_MS = 350` ms (wynik rzutu pierwszy), bo gra łączy napisy z jednej klatki (Okulawienie bez napisu w Krwawej mgle).
- Wcześniejsze poprawki 15:04: `Ext.Require` przy ładowaniu (Splitting, TestRunner, Watch), `M.SHOW_SEC = 6.0`, walidacja `!at_pdmg mode`.
- check_mod PASS (141 wpisów, loca 160/160/160), verify 33/0. **Build 15:06, 1 866 936 B.** Dogrywka: `docs/TESTY_ZBIORCZE.md`.
- Do sprawdzenia: wpis Salwy w dzienniku („Atak ręką główną”?) — potrzebny screen.

## 2026-11-28 16:19: dogrywka, wybór wariantu A, puste wpisy w dzienniku

**Dogrywka (autor + `AT_ScriptLog.txt`):**
- Napis rzutu nad celem: działa (nieprzekreślony). Znacznik Tarczy na portrecie: działa.
- **Splitting: debuffy wchodzą** (log `debuffroll[split#1..3]`: Okulawienie na 1. celu, Krwawa rana + Okulawienie na skokach). Łańcuch 3 celów, dopłata 3/3.
- **Próba obrażeń (`AT_Probe_Dmg0`):** tryb `s` (status `DealDamage(MainRangedWeapon, ...)` z Lua) zadaje 6–7 przy trafieniu, 0 przy pudle (natywne `DmgN` 7–8): **status bierze broń strzelca → wariant A zostaje** (Q1). Tryb `moc` 3–4 (`LevelMapValue` w statusie działa). Tryb `f` 1–5 (1d8). Krytyk w trybie `s` (ten sam status 2×) daje 6–8, czyli bez podwojenia: drugi status z tej samej klatki się nie sumuje. Splitting używa osobnego `AT_SPLIT_DMG_CRIT` (2× `DealDamage` w jednym statusie, tryb `x2` próby) – do potwierdzenia.
- `AttackedBy` nie łapie obrażeń ze statusu (amount 0 tylko dla pocisku); pomiar przez HP.
- **Puste przerwy w dzienniku:** wpis statusu bez `DisableCombatlog` jest w dzienniku pusty. Vanilla `BARBED_ARROW_DAMAGE` (Shared `Status_BOOST.txt:1780`) ma `DisableCombatlog`, a obrażenia i tak są w dzienniku. Dodane `DisableCombatlog` do `AT_SPLIT_DMG` (+`_CRIT`, `_MOC_HALF` przez `using`), `AT_PROBE_DMG_*`, `AT_DROLL_*` (napis nad głową zostaje, w dzienniku i tak był pusty). Reguła w `check_mod` i test `S.SPLIT.FLAGS.*` odwrócone (wymagają `DisableCombatlog`).
- Do sprawdzenia: czy debuffy (`AT_BLEEDING_I` itd., bez flag jak vanilla `BLEEDING`) też dają puste wpisy; krytyk Splittinga (`x2`).
- check_mod PASS. **Build 16:19, 1 867 834 B.**

## 2026-11-28 16:55: `!at_test all` (520 PASS / 16 FAIL) i poprawki testów

- Dziennik walki w normalnej walce: OK („otrzymuje Stan: Krwawa rana / Okulawienie”, „traci Stan”). Przerwy były tylko przy manekinach (brak nazw).
- FAIL-e `!at_test all` (build 16:19) to artefakty testów, nie mechanik:
  - `S.SPLIT.HOP_STOPGATE.*`, `HOOK.EVENTS`, `DMG.*` (7): SE v33 zwraca pola funktorów jako `Array<stats::FunctorGroup>` (jak Static.lua:154). Teraz N/A (`fcheck`), pola sprawdza `check_mod` offline.
  - `ST.DROLL.*` (6), `L2.SPLIT.CARRY.4/5` (Okulawienie): odstęp napisów (`STAGGER_MS`) nakładał statusy po czasie, a testy sprawdzają od razu. `DR.NO_STAGGER = true` na czas każdego przypadku (`TestRunner.start`), `false` w `cleanup`.
  - `L2.SPLIT.HITS` (5 zamiast 3, flaky): do obserwacji.
- Próba `x2` (krytyk): manekiny z `!at_probe spawn` zamiast `!at_pdmg spawn`, pomiar pusty. Krytyk skoku zostaje przybliżeniem (Q2, wartość domyślna).
- check_mod PASS. **Build 16:55, 1 868 220 B.**

## 2026-11-28 16:59: zamknięcie etapu (decyzja autora), build porządkowy

- **Decyzja autora:** testy etapu uznane za zamknięte; zgoda na sprzątanie.
- Usunięte: `AT_PROBE.txt`, `AT_PROBE_DMG.txt`, `Tests/Probe.lua`, `Tests/Probe_Dmg.lua` (+ `Ext.Require`), `AttackedBy` z `Core/Events.lua`, test `S.PROBE.STATS`, wpisy `probe` w `at_registry.json`, 21 uchwytów loca (próba + nazwa pustych wpisów); 3 puste wpisy `AT_TrickShot*` (`DEPRECATED_STUBS = set()`); `_staging/Splitting/_stary_pakiet`. `QoL_ProgressionSync`: `AT_Probe_*` na save'ie to teraz zwykły nadmiar (`!at_sync apply`).
- Koncept v5 pkt 5 (Splitting): cel wybiera silnik, skoki mogą krytykować (przybliżenie), pudło skoku bez efektów, dopłaty po łańcuchu, zasady przenoszenia; tabela stanu warstw zaktualizowana.
- `docs/STAN_PROJEKTU.md` przepisany (stary w `_archive/STAN_PROJEKTU_do_2026-11-28.md`).
- check_mod PASS (107 wpisów, loca 144/144/144), verify 32/0. **Build 16:59, 1 839 457 B**, 27 plików `ScriptExtender/`.

## Scenariusz testu warstwy 1

Przygotowanie: włączony tylko Arrow Trickster (+ Duskblade, jeśli zostaje), nowy pak (21:17). Zapisuj wyniki: liczba Tricks na pasku zasobów przed/po.

**0. Ikony i ekwipunek (nowa gra, kreator postaci)**
1. Wybierz klasę Arrow Trickster. Poprawnie: fioletowo-złota ikona klasy w kreatorze, bez "not found".
2. Po starcie otwórz ekwipunek. Poprawnie (od 2a): shortbow w slocie dystansowym i aktywny zestaw dystansowy.
3. Najedź na zasób Tricks na pasku. Zrób screen tooltipa (nazwa/opis).
4. Kontrola: jeśli masz Mind Weavera/Duskblade, najedź na ich zasób i zapisz, czy tekst się wyświetla.

**1. Spell debugowy**
1. Na pasku znajdź `[DEBUG] Spend Trick` (ikona Dash). Poza walką kliknij go.
2. Poprawnie: Tricks spada o 1, nic więcej się nie dzieje. Kliknij aż do 0: przy 0 spell jest nieaktywny (szary).
3. Błędy do zgłoszenia: spell nie da się rzucić (pusty `SpellProperties`), albo nie zabiera Tricka.

**2. Krótki odpoczynek 50%**
1. Zapisz maksimum (M). Wydaj Tricki debugiem tak, żeby zostało 0.
2. Krótki odpoczynek. Poprawnie (wariant "połowa maksimum"): Tricks = M/2 (zaokrąglenie do zapisania, np. przy M=5 jest 2 czy 3).
3. Drugi pomiar: wydaj tylko 2 Tricki (zostaje M-2), krótki odpoczynek. Jeśli wynik to M (przycięte do maksimum), to 50% liczone od maksimum. Jeśli M-1, to 50% od brakującego.

**3. Tempo** (w każdym wariancie zapisz Tricks na końcu swojej tury i na początku następnej; wcześniej zejdź poniżej maksimum debugiem, bo przy pełnej puli przyrostu nie widać)
1. *Tura bez ataku:* w walce wykonaj tylko ruch albo Dash, zakończ turę. Poprawnie: na początku następnej tury +1 Trick.
2. *Tura ze zwykłym atakiem:* oddaj zwykły strzał z łuku (albo cios bronią białą). Poprawnie: pojawia się status "Basic Attack Made"; na początku następnej tury **brak** +1, status znika.
3. *Atak z ukrycia otwierający walkę:* poza walką ukryj się (Sneak), zejdź poniżej maksimum, zaatakuj wroga zwykłym atakiem, co zaczyna walkę. Poprawnie (opcja A): na początku Twojej 1. tury +1 Trick i brak statusu "Basic Attack Made". Jeśli +1 nie przyszło, `OnCombatStarted` odpala przed znacznikiem z ataku (do zgłoszenia).
4. *Pierwsza tura bez ataku z zaskoczenia:* wejdź w walkę inaczej (wróg atakuje pierwszy). Poprawnie: +1 na początku 1. tury.
5. *Reakcja:* jeśli masz okazję, wykonaj atak okazyjny w turze wroga. Poprawnie: nie blokuje +1 w Twojej następnej turze.

**4. Długi odpoczynek**
1. Wydaj Tricki do 0, długi odpoczynek. Poprawnie: pełna pula M.

**5. Respec u Withersa do poz. 13** (save z postacią poz. 13)
1. Withers, respec, wybierz Arrow Trickster na wszystkie 13 poziomów. Poprawnie: każdy poziom do 13 przyznawany bez blokady.
2. Featy na poz. 4, 8 i 12 (trzy wybory). Zapisz, co wybrałeś.
3. Po respecu: pula z poziomu = 6 (2 za poz. 1, +2 na 5, +2 na 9). Bonus = +1 za każde pełne 4 punkty sumy modyfikatorów Dex+Cha (np. Dex 20 = +5, Cha 14 = +2, suma 7, bonus +1, M = 7). Zapisz Dex, Cha i M; sprawdź, czy M = 6 + floor((modDex+modCha)/4).

**6. Przeliczenie puli po featie bez odpoczynku**
1. Wybierz moment, gdy suma modyfikatorów jest o 1 poniżej progu (np. 7, próg 8). Przy awansie z featem weź +1 Dex lub +1 Cha, które podnosi modyfikator (nieparzysta wartość cechy → parzysta).
2. Zaraz po awansie, **bez odpoczynku**, sprawdź M. Poprawnie: M wzrosło o 1 od razu.
3. Jeśli nie wzrosło: zrób krótki odpoczynek i sprawdź ponownie. Jeśli dopiero wtedy rośnie, pasywka przelicza się tylko w kontekstach z `BoostContext` (`OnCreate;OnEquip;OnLongRest;OnShortRest`), zgłoś to; poprawka to dodanie kontekstu albo ponowne ewaluowanie.
4. Na save poz. 13 najprościej: przy respecu tak dobierz ASI na poz. 12 (+1 Dex/Cha), żeby przekroczyło próg, i sprawdź M zaraz po wyjściu z respecu, przed odpoczynkiem (poz. 13 nie ma featu). Uwaga: sam respec może liczyć się jak `OnCreate`, więc wynik "działa" jest tu słabszy niż przy zwykłym awansie.

**7. Warstwa 2a** (najlepiej na poz. 2+, z łukiem; Tricks zapisuj przed i po każdym strzale; koszt Laceratinga = 1)
1. *Pasek i kreator:* na poz. 1 na pasku jest `Lacerating Arrow` (kontener, po kliknięciu 6 wariantów); pasywka `Trickster's Edge` (Moc) w zakładce cech. Na poz. 2 dochodzi `Trick Shot` w reakcjach/interruptach. Ikona klasy to grafika autora (strzały na fioletowym wirze), brak komunikatu o metadanych. Start: rapier w ręce, longbow w plecaku (stan od 23:37).
2. *Zwrot na czystym celu:* cel bez debuffów, `Lacerating: Bleed`. Poprawnie: Tricks -1, brak zwrotu, brak obrażeń Mocy w logu, na celu `Bleeding`.
3. *Zwrot na "brudnym" celu:* ten sam cel (ma Twoje `Bleeding`), dowolny wariant, np. `Hobble`. Poprawnie: Tricks -1 +1 (bilans 0), w logu dodatkowe obrażenia Force (Moc: 1k4 na poz. 1–4, 4k4 na poz. 13), na celu `Hobbled` obok `Bleeding`.
4. *Pudło:* chybienie w cel z debuffem. Poprawnie: Tricks -1, bez zwrotu, bez debuffa.
5. *Debuffy I i II:* każdym z 6 wariantów strzel dwa razy w ten sam cel (w 2 turach z rzędu, zanim zejdzie). Poprawnie:
   - Bleed: I = 1k4 cięte na początku tury celu, II = 2k4, I znika przy II.
   - Poison: I = 1k4 trucizna + utrudnienie na ataki, II = 2k4 + utrudnienie.
   - Ignite: I = 1k4 ogień, II = 2k4.
   - Bane: I = -1k4 do ataków i rzutów obronnych celu, II = -1k6.
   - Hobble: I = ruch celu -3 m, II = -6 m.
   - Expose: AC celu -1, drugi raz tylko odświeża (bez II).
   - Każdy znika po 2 turach. Zgłoś, jeśli I i II wiszą razem albo II nie wchodzi.
6. *Moc nie na zwykłym ataku:* cel z Twoim debuffem, zwykły strzał z łuku. Poprawnie: brak obrażeń Force, brak okienka Trick Shot.
7. *Trick Shot:* trafienie Laceratingiem. Poprawnie: okienko Tak/Nie. "Tak": Tricks -1, +1k6 kłute, reakcja nadal dostępna. "Nie": nic nie schodzi. Przy 0 Tricks okienko nie powinno się pojawić (albo opcja jest nieaktywna).
8. *Moc i Trick Shot razem:* trafienie w cel z debuffem i "Tak". Poprawnie: w logu broń + Force (Moc) + 1k6 (Trick Shot).
9. *Wymaganie broni:* z rapierem w ręce (bez łuku/kuszy w aktywnym zestawie) Lacerating jest nieaktywny. (Stan od 23:37: start = rapier w ręce, longbow w plecaku, więc test od razu po starcie, przed założeniem łuku.)

**8. Po lokalizacji PL i poprawkach kreatora (pak 22:33)**
1. *Kreator:* po wybraniu klasy 4 umiejętności są zaznaczone od razu (domyślnie: Zwinne dłonie, Sztuka przetrwania, Percepcja, Skradanie się; jeśli rasa/pochodzenie już daje którąś, kreator weźmie kolejną z listy). Zapisz, które były zaznaczone.
2. *Ekwipunek startowy:* rapier w ręce, longbow w plecaku (stan od 23:37).
3. *Polskie nazwy (gra PL):* klasa "Sztukmistrz łuku", zasób "Triki" (tooltip na pasku), skill "Rozdzierająca strzała" i 6 wariantów, pasywki "Tempo", "Atut sztukmistrza", "Podstępny strzał", statusy nad celem (np. "Krwawa rana", "Toksyna II"). Zgłoś każde "not found" ze screenem.
4. *Opcjonalnie EN:* przełącz grę na angielski, sprawdź te same miejsca (Arrow Trickster, Tricks, Lacerating Arrow, Bleeding…).
5. *Ticki debuffów:* nałóż Krwawą ranę / Toksynę / Rozżarzenie. W logu walki na **początku tury celu** ma być 1k4 (II: 2k4) odpowiedniego typu. Zapisz, ile ticków było przed wygaśnięciem.
6. *Wykrycie +2:* w kilku turach zapisuj Tricks na końcu swojej tury i na początku następnej. Poprawnie: maksymalnie +1 (Tempo). Wariant z hipotezą 4b: w swojej turze przy Tricks < max zmień element ekwipunku (zbroja, pierścień albo zestaw broni) i sprawdź, czy licznik rośnie.
7. *Podstępny strzał:* trafienie Rozdzierającą strzałą, "Tak". W logu 1k6 kłute ma trafić **wroga** (nie Ciebie).

**9. Ikony skilli autora (pak 23:48)**. **NOWA postać, pełny restart gry** (wyjście do pulpitu, nie tylko do menu: atlasy i GUI wczytują się przy starcie). Przy każdym punkcie zgłoś, czy jest ikona autora, ikona vanilli, czy pusty/różowy kwadrat (screen).
1. *Pasek:* "Rozdzierająca strzała" z ikoną `AT_Icon_Lacerating` (stan od 00:16), nie z ikoną krwawienia z vanilli.
2. *Rozwinięcie kontenera:* 6 wariantów, każdy z własną ikoną: Krwawa rana (krwawa strzała), Toksyna (zielona), Rozżarzenie (płonąca), Niedola (fioletowa), Okulawienie (strzała w łańcuchach), Odsłonięcie (strzała przebijająca tarczę).
3. *Tooltipy:* najedź na kontener i 2–3 warianty. W dużym tooltipie ma być duża, ostra wersja tej samej ikony (380 px). Zapisz, czy jest rozmyta albo w złym kolorze.
4. *Nad celem (statusy):* nałóż po kolei Krwawą ranę, Toksynę, Rozżarzenie, Niedolę, Okulawienie, Odsłonięcie, także poziom II. Ikony statusów nad paskiem życia celu i w jego tooltipie = ikony wariantów (II taka sama jak I).
5. *Karta postaci (pasywki):* "Tempo" (fioletowy pik), "Atut sztukmistrza" (czerwony krąg/pajęczyna ze strzałą), od poz. 2 "Podstępny strzał" (karta z pikiem przebita strzałą).
6. *Okienko Podstępnego strzału* (Tak/Nie po trafieniu): ikona karty ze strzałą. Sprawdź też ikonę interruptu w panelu reakcji.
7. *Bez zmian (kontrola):* zasób Triki (gwiazdka z Mind Weavera), ikona klasy, ikony `[DEBUG]` (Dash).
8. *Opcjonalnie pad / niska rozdzielczość UI:* jeśli grasz na padzie, sprawdź ikony w kole skilli (pliki ControllerUIIcons).

## Plan warstwy 2 (podzielona)
- **2a:** Lacerating Arrow, Moc (własna mapa poziomów z prefiksem `AT_`), Trick Shot. Zbudowana 2026-11-25, przetestowana w grze.
- **2b:** AoE (Trick Volley), Echo Arrow I, Splitting Shot, Aimed Shot, Sleight of Hand, Szybkie sztuczki I, Tarcza ze sztuczek, Ace. **Zbudowana i zainstalowana 2026-11-26 (bez testu w grze)**, wpis „2026-11-26: warstwa 2b”, scenariusz niżej.
- Warstwa 3: Showman, drabinka zwrotów, +1 akcja dodatkowa (poz. 3) i +1 akcja, rangi II/III (Lacerating II, Trick Shot k8/k10, Szybkie sztuczki II/III, Aimed -1/0, Echo 100%/przeskok, Volley 6 m).
- Przy każdym nowym skillu `AT_`: checklista w `CLAUDE.md` (Moc w `SpellSuccess`; SpellId do Trick Shota, Ace i Szybkich sztuczek; lista „mój debuff”; loca EN+PL) i `python -I tools/check_mod.py` = PASS przed buildem.

## Scenariusz testu warstwy 2b

**Przygotowanie:** NOWA postać, **pełny restart gry** (wyjście do pulpitu). Respec u Withersa do **poz. 5** (pierwszy przebieg: tu wchodzą wszystkie skille 2b), potem drugi przebieg na **poz. 13**. Zapisz mod Zr (D), mod Cha (C) i maksimum Tricks (M). Walka z min. 3 wrogami blisko siebie (≤ 9 m). Tricks zapisuj przed/po każdym kroku (pasek zasobu). Do zbijania Tricks: `[DEBUG] Spend Trick`. Szczegóły i warianty kroków: `_staging/I1..I4/test.md`.

**0. Pasek i karta postaci (poz. 5)**
1. Poz. 2: Salwa sztuczek (kontener: Krwawa mgła, Zgnilizna), pasywka Tarcza ze sztuczek. Poz. 3: Szybka ręka, przełącznik Szybkie sztuczki. Poz. 4: Strzała echa, pasywka As w rękawie. Poz. 5: Wymierzony strzał, Rozszczepiony strzał (kontener: 2/3/4/5 celów). Zgłoś każde „not found”.
2. Tooltipy: koszty (akcja / akcja dodatkowa / Triki / 3 m ruchu), liczby `[1]` (Szybka ręka = max(1, C), Tarcza = max(1, D)).

**1. Szybka ręka (Sleight)**
1. Poza walką: nieaktywna. W walce przy Tricks X: Tricks = X + max(1, C) (nie ponad M), zeszła akcja dodatkowa. Brak tarczy.
2. Drugi raz w tej samej walce: zablokowana. Nowa walka: dostępna. Przy C = 0 → +1 (minimum); inaczej plan B (progi).

**2. Tarcza ze sztuczek**
1. Lacerating (odmów Trick Shota): temp HP = D. Drugi Lacerating: nadal D (nie 2D).
2. Zbij temp HP do 1, kolejny skill: wraca do D (inaczej R1, plan B).
3. Lacerating + „Tak” na Trick Shot w jednym strzale: Tricks −2, temp HP = D (bez sumowania).

**3. Wymierzony strzał (Aimed)**
1. Tooltip: kość + 2× mod Zr + poziom, Akcja + 2 Triki + 3 m; szansa trafienia ok. 10 pp niższa niż Lacerating.
2. Trafienie i pudło: Tricks −2, na sobie „Pewny cel”, ruch i skok zablokowane do początku następnej tury. Ta sama tura: nieaktywny (raz na turę).
3. Cel z moim debuffem: w logu Moc (pełna). Okienko Trick Shota po trafieniu.

**4. Salwa sztuczek (AoE)**
1. Tooltip: sama kość broni (bez +Zr), strefa 4 m. 0 albo dziwny zakres → R-V1.
2. Krwawa mgła na 2–3 wrogów: osobny rzut na każdy cel; trafieni: Krwawa rana I + Okulawienie I. Drugi raz: II + Moc połowiczna (1k4 na poz. 1–8). Bez zwrotu.
3. Zgnilizna: Toksyna I + Odsłonięcie; drugi raz Toksyna II, Odsłonięcie odświeżone.
4. Naturalne 19 = trafienie krytyczne (Lacerating na 19 nie).
5. Zapisz, czy po Salwie jest okienko Trick Shota i ile razy (raz na cel?) → R-V2/R-V3.

**5. Strzała echa (Echo)**
1. Trafienie: obrażenia broni, na celu status „Echo”, Tricks −1. Pudło: brak „Echo”, brak powrotu.
2. Nałóż Krwawą ranę I na ten sam cel. Na początku MOJEJ następnej tury: powrót, połowa obrażeń broni, Krwawa rana I → II (2 tury), „Echo” znika, Tricks bez zmian, w logu brak Mocy i brak okienka Trick Shota.
3. Odsłonięcie + Toksyna II: oba odświeżone (Odsłonięcie bez II).
4. Brzegowe: cel zabity przed moją turą (brak błędu), strzelec powalony, cel > 30 m.

**6. As w rękawie (Ace)**
1. Wróg A z moim debuffem: pudło Laceratingiem → na A „As w rękawie”; następny atak w A z ułatwieniem (2× k20).
2. Trafienie Laceratingiem w A: koszt −1, zwrot Laceratinga +1, Ace +1 (netto +1); znacznik znika.
3. Wróg B bez debuffu: pudło → znacznik; trafienie → zwrot 0 (F-02: debuff wymagany już przy pudle).
4. Zwykły atak w oznaczony cel: ułatwienie, znacznik znika, Tricks bez zmian. Nieużyty znacznik znika na końcu mojej następnej tury.

**7. Szybkie sztuczki**
1. Przełącznik szary przy 0 Tricks albo bez akcji dodatkowej. Włączony: ikony skilli świecą.
2. Włącz, strzel Laceratingiem: zeszła akcja dodatkowa (akcja wolna), Tricks −2, przełącznik gaśnie, status „Szybkie sztuczki wykorzystane”. Drugi raz w tej turze: szary. Następna tura: dostępny.
3. Zwykły atak z włączonym przełącznikiem: bez wariantu (akcja, bez dopłaty). Zapisz, czy przełącznik zgasł (R-Q1).

**8. Rozszczepiony strzał (Splitting)**
1. 2 cele (koszt tylko akcja): A, potem skok na B ≤ 9 m (nie sojusznik, nie z powrotem na A); brak tarczy (0 Tricks).
2. A z Okulawieniem i Toksyną: B dostaje oba na poziomie I (jeśli B już ma moje Okulawienie → II). A z 3 debuffami (Krwawa rana, Toksyna, Okulawienie), wariant 3 cele: B i C dostają Krwawą ranę i Toksynę (nie Okulawienie). Moc połowiczna tylko na celach, które miały mój debuff przed trafieniem.
3. Pudło na 1. celu: brak skoków, Triki przepadają. Pudło na skoku: łańcuch się kończy.
4. Okienko Trick Shota przy każdym trafionym skoku.

**9. Interakcje (obowiązkowe)**
1. **Tarcza + Trick Shot:** tarcza zbita do 0, Lacerating + „Tak”: temp HP = D, nie 2D. Sam Trick Shot (po skillu, który już dał tarczę, zbitą do 1): wraca do D.
2. **Ace + Aimed:** pudło Aimedem w cel z debuffem → znacznik; w następnej turze trafienie Aimedem z ułatwieniem (kara −2 skompensowana): zwrot Ace +1, bez zwrotu Laceratinga.
3. **Echo + Lacerating (brak zwrotu):** cel z moją Krwawą raną + Echo; powrót wzmacnia do II, Tricks bez zmian (żadnego +1).
4. **Szybkie sztuczki × każdy skill:** Lacerating, Salwa (oba warianty), Echo, Aimed (akcja dodatkowa + 3 Triki + 3 m; raz na turę nadal obowiązuje), Splitting 2/3/4/5 (koszt +1; przy 2 celach zapisz, czy pojawia się tarcza → P2-01). Zwykły atak: bez wariantu. Szybka ręka (już akcja dodatkowa): bez wariantu.
5. **Szybka ręka 2× w walce:** drugi raz zablokowany, także w kolejnych turach tej samej walki.

**10. Poz. 13 (drugi przebieg)** — powtórz 0, 3.3 (Moc 4k4), 4.2 (Moc połowiczna 2k4), 8.2 (Moc połowiczna 2k4). Zgłoś różnice.

**Co odesłać:** Tricks przed/po, zrzuty tooltipów (Szybka ręka, Tarcza, Aimed, Salwa, przyspieszony skill), log walki z kroków 4, 5.2, 6.2, 8.2, 9.1, liczba okienek Trick Shota po Salwie, każde „not found”.

#### Aktualizacja (15:25): ustawienia 1:1 z Death Archera, zasięg 18 m (decyzja autora)
- `AT_Split_Base`: `ExtraProjectileTargetConditions "Enemy();"` i `WeaponTypes "None"` jak DA `Projectile_DRC_Ricochet` (DA Spell_Projectile.txt:174, :190); `SpellProperties ""`.
- `AT_Split_Hop`: `TargetRadius "18"` (było 9; `Distance(18)` w opisie), `ProjectileCount "4"` (razem do 5 celów), `TargetConditions "not Self() and not Dead() and Enemy()"` jak DA :203. Powtórki wyklucza tylko `IgnorePreviouslyPickedEntities` (jak DA), status `AT_SPLIT_HIT` usunięty razem z uchwytem loca.
- Odstępstwo od DA (decyzja autora): pudło w 1. cel nadal = brak rozszczepienia (DA spawnuje też w `SpellFail`).
- check_mod PASS (69 wpisów, 125 uchwytów), build 15:25 (1 866 556 B).

## 2026-11-28 17:20: zestawienie balansu na dysku
- Plik `docs/sesja_2026-11-27_zestawienie.md` (zestawienie balansu AT vs vanilla, sesja 27–28.11, rundy 1–6, decyzje autora 13:25 i 15:45) dodany przez autora z czatu.
- Status: do wprowadzenia w następnej sesji. Koncept v5 bez zmian; dane, Lua i build bez zmian.
- Wskaźnik dopisany w `docs/STAN_PROJEKTU.md`, sekcja „Gdzie co leży”.

## 2026-11-29: koncept v6 (decyzje z zestawienia)
Źródło: `docs/sesja_2026-11-27_zestawienie.md` (decyzje autora 28.11 13:25 i 15:45) + decyzje autora z czatu 29.11. Tylko dokumentacja: dane, Lua i build bez zmian (dane nadal wg starych liczb; wdrożenie: etap 2). v5 skopiowana do `_archive/Arrow_Trickster_koncept_v5.md`, nowy `Arrow_Trickster_koncept_v6.md`.
- a) Aimed Shot: kość broni + poziom + 2× mod Dex (`MainRangedWeapon` zawiera Dex; wzór DA) + kości celowania 2k8 / 3k8 / 4k8 (I/II/III). Ma bić mocniej od Echa.
- b) Echo Arrow: powrót 25% / 50% / 75% (I/II/III); III wybuch 75% obrażeń powrotu wszystkim w 4 m (Moc pełna na głównym, połowa na pozostałych). Zastępuje 50/100/150%.
- c) Salwa: sama kość broni, bez mod Dex (wyjątek autora dla AoE). Krytyk Salwy nie istnieje (bez obniżonego progu krytyka).
- d) Splitting: −2 do obrażeń na każdym celu (1. cel i skoki); na 1 celu słabszy od Laceratinga, siła w wielu celach.
- e) Piercing: sama kość broni każdemu w linii (bez mod Dex), pełna Moc [wartość domyślna, do potwierdzenia]; bez rzutu na trafienie, tylko rzut celu na Siłę.
- f) Teleporting: bez obrażeń (także na wrogu), czysty utility; cel: wróg, sojusznik lub punkt.
- g) Detonator: teleport do celu + cios sztyletem, zawsze trafia (bez rzutu, bez krytyka), powrót teleportem na start; nie zużywa licznika Umbral Step; blokowany przez unieruchomienie z Aimeda I/II; niewidzialność Znikającego łucznika zostaje; wymaga sztyletu w slocie melee (kara −2 nie dotyczy); bez kości broni, + Moc; naturalnie ostatni w turze. Limit 2/3/4 = limit debuffów liczonych do obrażeń. Prototyp: cios bez teleportu, teleport osobnym buildem.
- h) Glyph: „+1 do detonacji” = +1 do limitu debuffów liczonych do obrażeń Detonatora.
- i) Wielki finał: maks. 4 użycia Szybkich sztuczek bez dopłaty, potem dopłaty normalnie (zamyka pętlę Splittinga).
- j) Biegłości: + sztylety (wdrożenie razem z Detonatorem).
- k) Poziomy 13–20: bez hamulca mocy (decyzja A, świadomie > 1,5× AT 12).
- l) Otwarte tematy: usunięty punkt o limicie Detonatora (rozstrzygnięty); dodany „Kary broni (kusza −1, melee −2, sztylet 0) i kaganiec −1 na poz. 1–4: po playteście”.
- m) Stan warstw: w 2a/2b dopisane „liczby wg zestawienia 28.11: do wdrożenia (etap 2)”.
- Dodatkowo (porządkowe): pkt 13 „Rewizja balansu v5” oznaczona jako przeprowadzona; pkt 16 „Wartości robocze” wylicza wyjątki obrażeń wg pkt 5; pkt 15 „Ten dokument (v6)”. CLAUDE.md i `docs/STAN_PROJEKTU.md` wskazują na v6.

## 2026-11-29: etap 2, liczby z v6
Źródło: `Arrow_Trickster_koncept_v6.md`. Jeden build (20:30, 1 840 931 B), bez nowych mechanik i rang. Kopia drzewa sprzed zmian: `backup/pre_etap2_2026-11-29/`. `Arrow_Trickster_koncept_v5.md` usunięty z katalogu głównego (identyczna kopia w `_archive/`).
- **Moc** (`Levelmaps/LevelMapValues.lsx`): `AT_Moc` Level17–20 = 4d4 (było 5d4). `AT_MocHalf` Level1–12 = 1d4, Level13–20 = 2d4 (było 2d4 od 9, 3d4 od 17).
- **Salwa:** z `AT_Volley_I` usunięte `Boosts` (`ReduceCriticalAttackThreshold(1)`); pasywka zostaje jako znacznik rangi. Obrażenia bez zmian (sama kość). Naturalny krytyk Salwy nadal = szczebel drabinki (decyzja autora, warstwa 3). Rejestr: flaga `krytyk_19` i lista `VOLLEY_CRIT` usunięte (`at_registry.json`, `gen_registry.py`, `Tests/Cases/Static.lua`).
- **Echo I 25%:** `AT_Echo_Return` (SpellProperties i TooltipDamageList) `(MainRangedWeapon/2)/2`. `/4` nie ma w vanilli (tylko `/2`; `/3` jedynie w Mind Weaverze, Soul.txt:224). Decyzja autora: zapis z dwóch elementów, które mają wzorzec: `MainRangedWeapon/2` (Shared Spell_Projectile.txt:2469) i dzielenie wyrażenia w nawiasie (GustavX Spell_Zone.txt:10 `(MainRangedWeapon+1d6)/2`). Zaokrąglenie w dół dwa razy, różnica pomijalna.
- **Aimed I +2k8:** `DealDamage(MainRangedWeapon+Level+DexterityModifier+2d8, Piercing)` w SpellSuccess i TooltipDamageList. Wybór: kości w tym samym wyrażeniu co broń, wzorzec vanilla `Projectile_DivineStrike_Ranged_War` (SharedDev Spell_Projectile.txt:183 `MainRangedWeapon +1d8`). Alternatywa (osobny `DealDamage(2d8,Piercing)`) też podwaja kości przy krytyku (krytyk w BG3 podwaja wszystkie kości obrażeń trafienia), ale daje dwie linie w tooltipie i dzienniku; jedno wyrażenie = łączne obrażenia w tooltipie. Do sprawdzenia w grze: tooltip i podwojenie 2k8 przy krytyku.
- **Splitting −2:** `max(1,MainRangedWeapon-2)` na 1. celu (`AT_Split` SpellSuccess, `AT_Split_Base` TooltipDamageList), w `AT_SPLIT_DMG` i w pierwszym z dwóch `DealDamage` `AT_SPLIT_DMG_CRIT` (łącznie −2, nie −4; decyzja autora). Odejmowania w `DealDamage` nie ma w vanilli; wzorzec `max(1,...)` SharedDev Spell_Projectile.txt:197, odejmowanie jak Salwa moda (Spell_Target.txt:21, grana w grze). **Ryzyko (VERIFY w grze):** stała zamiast modyfikatora. `Mechanics/Splitting.lua` nie liczy obrażeń sam (tylko nakłada statusy `AT_SPLIT_DMG*`), bez zmian w logice.
- **Loca EN/PL** (te same uchwyty i wersje): Salwa (bez „krytyk przy 19 lub 20” w opisie spella i pasywki), Echo i powrót Echa (ćwierć obrażeń), Aimed (+2k8), Splitting (−2, minimum 1). Moc bez zmian (kości przez parametr `[1]`).
- **Testy:** `check_mod.py` pkt 11 (twarda kontrola: LevelMapy 1–20 obu serii, brak progu krytyka Salwy, wyrażenia Echa, Aimeda i Splittinga). `Tests/Cases/Static.lua`: `S.V6.MOC_L17`, `S.V6.MOC_HALF_L12`, `S.V6.MOC_HALF_L13` (VERIFY: `Ext.StaticData.Get(uuid,"LevelMap")`; przy nieznanym układzie SKIP ze zrzutem definicji), `S.V6.VOLLEY_NO_CRIT`; usunięty `S.E8.LISTS.VOLLEY_CRIT`. `Tests/Cases/Splitting.lua`: `S.SPLIT.DMG.FUNCTOR` / `CRIT_FUNCTOR` wymagają `-2`. `Core/Constants.lua`: `C.LEVELMAP_MOC_UUID`, `C.LEVELMAP_MOC_HALF_UUID` (UUID już w `uuid_registry.md`).
- **Kontrola:** `check_mod` PASS, `gen_registry --verify` 31 list / 0 różnic, build zainstalowany. Koncept v6 pkt 6: dopisek „dane `AT_MocHalf` zgodne od 2026-11-29”.

**Do sprawdzenia w grze:** `!at_sync`, `!at_test` (nowe `S.V6.*`); tooltipy Aimed (zakres z 2k8), Echo (ćwierć), Splitting (−2), Salwa (bez 19–20); krytyk Aimeda podwaja 2k8; Splitting na broni z niską kością nie schodzi poniżej 1.

## 2026-11-29: tryb pakietowy i projekt pakietu 1
- **Decyzja autora (zmienia decyzję 2):** tryb pakietowy. W pakiecie osobny build na każdą mechanikę (`check_mod` PASS + test statyczny), test w grze raz, zbiorczo, na końcu pakietu. Zapisane w CLAUDE.md i `docs/STAN_PROJEKTU.md` (kolejka pakietów 1–4).
- **Decyzja autora:** liczby etapu 2 oznaczone w koncepcie v6 (tabela „Stan warstw”) jako wdrożone 2026-11-29, bez testu w grze.
- **Pakiet 1 (licznik tury):** projekt do akceptacji w `docs/projekt_licznik_tury.md` (licznik tury w Lua, Szybkie sztuczki 1/2/4/8 przez znacznik progu i warianty kosztu w danych, Showman przez znaczniki grup i premię w danych, drabinka przez statusy zwrotu). Kod jeszcze nie powstał.
- **Decyzje autora do pakietu 1:** powtórka skilla = Show 0 (nowy ciąg od następnego innego skilla); premia +Cha dla każdego kolejnego innego skilla od 2. (także 5.+); drabinka: każde zabójstwo przypisane AT w jego turze; Szybkie sztuczki: Lua wybiera próg dopłaty, koszt i blokada w danych (odstępstwo od decyzji 1 zatwierdzone). Szczegóły: `docs/projekt_licznik_tury.md` pkt 8.

## 2026-11-29 (wieczór): projekt pakietu 1, wersja 2 (bez kodu)
**Decyzje autora:**
- **A1.** Showman: „inny skill” = inny niż skille bieżącego ciągu. Reset czyści listę grup ciągu; stan trzyma „grupy w ciągu”. Wariant tego samego skilla = powtórka = reset.
- **A2.** Drabinka: szczebel „akcja”, gdy akcja nie jest wydana, przepada (bez przeskoku).
- **A3.** Krytyk i zabójstwo powrotu Echa na starcie mojej tury liczą się do drabinki tej tury; reset licznika przed powrotem Echa.
- **A4.** Kolejność pakietu 1: build 1 → build 2 → krótki test w grze → buildy 3–4 → test zbiorczy (wyjątek od trybu pakietowego).

**Zmiany w projekcie** (`docs/projekt_licznik_tury.md`, wersja 2, pkt 12): premia Showmana decydowana przy `UsingSpell` (zmierzone 2026-11-28: ok. 0,93 s przed rzutem, `AT_ScriptLog.txt` w. 324–328), znacznik „premia uzbrojona” zamiast znaczników grup (krótsze pole, skoki Splittinga dziedziczą premię startu); `CastedSpell` względem rzutu: brak dowodu, test T1.2; hak `OnCast` przełącznika jako znacznik `AT_QUICK_EV`; statusy progu `AT_QUICK_COST_1/2/4/8` jako wersja główna (ok. 575–660 znaków na pole), powiązanie z przełącznikiem przez `AT_QUICK_ON` (wzorzec `TWINNED_ON`); `EnabledConditions` wg progu, `TooltipUseCosts` bez wzorca dynamicznego; reset Show przez `AT_TEMPO_ATTACKED`; `AT_Sleight` neutralny (`neutralny_show`); leniwy reset tury + wczesny start przez wygaśnięcie `AT_ECHO_OWNER` (A3); zwrot za 4. skill po `CastedSpell`; pasywki `AT_Showman` (3) i `AT_Ladder` (5); 0 nowych UUID; komendy `!at_show`, `!at_quick`, `!at_ladder`, `!at_turn` (wymuszenie prawdziwego krytyka: brak znanego API). Testy: `docs/TESTY_ZBIORCZE.md`, sekcje P1-A i P1-B.
**Koncept v6:** pkt 6 Showman (A1), pkt 6 drabinka (A2, A3), pkt 5 Splitting (premia Showmana na skokach).

## 2026-11-29: build 0, most plikowy agent ↔ gra
**Decyzje autora:** projekt `docs/projekt_most.md` zaakceptowany. Biała lista bez `at_pdmg` i `at_probe` (nie istnieją od 28.11). `at_spawn` i `at_spawn clear` dopuszczone, ale `at_spawn` bez `clear` (i `at_test` z manekinami) agent wysyła tylko po potwierdzeniu autora w czacie, że stoi w bezpiecznym miejscu na save'ie testowym (`bridge.py --safe`; zapisane w CLAUDE.md, Workflow pkt 5). `AT_CmdDone.json`: ostatnie 500 `id`. Build 0 idzie przed pakietem 1.
**Zrobione:**
- `Mechanics/Bridge.lua` (`-- OWNS: Bridge`): co 1 s czyta `AT_Cmd.json`, wykonuje komendę z białej listy przez `Events.RunCommand` (te same funkcje co konsola), zapisuje `AT_CmdResult.json` (status, czas, linie `[AT]` z czasu komendy, pliki logów), puls `AT_BridgeAlive.json` co 5 s, wykonane `id` w `AT_CmdDone.json` (500) + ostatnie w ModVars. `!at_bridge on|off|status` (stan `AT_Bridge_on` w ModVars, domyślnie wyłączony); przez most tylko `status`. `at_sync apply` zabronione. `at_test`: wynik po linii `TEST …: PASS` albo po odmowie (walka, dialog, test trwa), limit 300 s.
- `Core/Events.lua`: rejestr komend (`Events.RunCommand`, `Events.HasCommand`), timery `Events.After` / `Events.Every` (łańcuch `Ext.Timer.WaitFor`, wzorzec `Tests/Watch.lua:80`). `Core/Log.lua`: `Log.Mark` / `Log.Since` (wycinek bufora).
- `tools/bridge.py`: `send` (zapis atomowy, czekanie na wynik, kody wyjścia 0/1/2/3), `status`; odmowa lokalna: `at_sync apply`, `at_bridge` poza `status`, komendy z manekinami bez `--safe`.
- Testy: `Tests/Cases/Bridge.lua` (static: biała lista zarejestrowana, blokada `apply`, `at_bridge` tylko `status`, nieznana komenda i powtórka `id`, parsowanie, przycinanie 500). Dodatkowo test czystych funkcji w Lua 5.4 (lupa, atrapa `Ext`) przed buildem: 15/15 OK. `check_mod`: kontrola mostu (zakazane `load(`/`loadstring`/`dofile`/`Ext.Utils.Include`, biała lista = `Events.Command`, `at_sync` z `deny apply`, `at_bridge` tylko `status`, `DONE_MAX = 500`), `OWNS_DATA` + `Bridge`.
**Ryzyka (VERIFY w teście):** `Ext.IO.LoadFile` co sekundę na pliku zmienianym z zewnątrz (odczyt po wczytaniu save'a działał w próbie Tarczy 28.11, buforowanie nieznane); timer na ekranie ładowania (wznawia `LevelGameplayStarted`). Zapas: autor wpisuje komendy ręcznie, wyniki i tak w plikach.
**Test mostu w grze (2026-11-29 23:20, build 22:13, save AT 13): DZIAŁA.** Autor włączył `!at_bridge on`; agent sam: `bridge.py status` (puls 2 s, `at_bridge status` ok), `send at_tempo` (ok, 5 linii), `send at_nope` (blad: spoza białej listy, bez wykonania), `send at_test static` (ok po 3,5 s: PASS 231, FAIL 0, SKIP 14, N/A 8; `S.BRIDGE.*` 6/6 PASS, `S.V6.VOLLEY_NO_CRIT` PASS). Odczyt pliku zmienianego z zewnątrz co 1 s działa (VERIFY z projektu zamknięte). Gra działała w tle (okno bez fokusu, autor pisał w czacie). Znane: `S.V6.MOC_*` SKIP (`Ext.StaticData.Get(...,"LevelMap")` bez zrzutu: układ nieznany; wartości pilnuje `check_mod`).

## 2026-11-29 (noc): pakiet 1, buildy 1–2 (licznik tury, Szybkie sztuczki 1/2/4/8)
**Decyzja autora:** zgoda na kod pakietu 1 do krótkiego testu P1-A włącznie (projekt `docs/projekt_licznik_tury.md` v2, pkt 10 kroki 1–3). Buildy 3–4 (Showman, drabinka) dopiero po zgodzie po P1-A. Kopia drzewa przed zmianami: `backup/pre_pakiet1_2026-11-29/`.
**Build 1 (licznik tury, bez efektu w grze):** `Mechanics/TurnCounter.lua` (`OWNS: TurnCounter`): stan tury w ModVars (`AT_Turn_<pole>_<uuid>`: walka, runda, w turze, ciąg Show, Show, premia uzbrojona, użycia Szybkich sztuczek, źródła i szczebel drabinki, 4. skill), leniwy reset (zmiana walki/rundy, koniec walki), początek tury z `TurnStarted` albo wygaśnięcia `AT_ECHO_OWNER` (A3) ze strażnikiem duplikatu, koniec tury = stan startowy, reset Show przez `AT_TEMPO_ATTACKED` (B6), decyzja Showmana przy `UsingSpell` (A1, decyzje 1–2; liczona, jeszcze bez statusów), przerwany rzut (`ABORT_MS` 10 s, cofnięcie Show = WARN), zabójstwa do dziennika. Nowe zdarzenia Osiris: `StatusRemoved` (4, Gustav Act1a_Camp.txt:1766), `KilledBy` (4, Gustav Act1_CRA_Escape_Mindflayer.txt:136). Rejestr: `AT_Sleight` → `grupa_showmana: null`, `neutralny_show: true` (B7). `!at_turn`, `AT_TurnLog.json`. `U.PVSetMany` (zapis wielu kluczy jedną kopią). Most: `at_turn` na białej liście. `check_mod` PASS, `--verify` 31 list / 0 różnic, pak 1 867 452 B (bez instalacji, gra działała).
**Build 2 (Szybkie sztuczki 1/2/4/8):** dane: `AT_QuickTricks` bez wariantów w `Boosts`, `ToggleOn/OffFunctors` → `AT_QUICK_ON` (wzorzec `Metamagic_Twinned`, Shared Passive.txt:1176–1177), OnCast → `AT_QUICK_EV` (czas 0) zamiast `AT_QUICK_USED` (wpis zostaje, nienakładany), `EnabledConditions` wg progu, bez `TooltipUseCosts`, opis v2; statusy progu `AT_QUICK_COST_1/2/4/8` (`IF(HasStatus('AT_QUICK_ON',context.Source)):UnlockSpellVariant(...)`, widoczne na portrecie). Lua: `Mechanics/QuickTricks.lua` (`OWNS: QuickTricks`) trzyma jeden próg zgodny z licznikiem; tryby zapasowe `gate refresh|readd|data`, `swap defer|now` (projekt pkt 13). Watch: koszt oczekiwany = skill + próg z chwili `UsingSpell`. Testy: `Tests/Cases/TurnCounter.lua`, `Tests/Cases/QuickTricks.lua` (w tym wymagany przypadek: premia i próg wracają do stanu startowego przy resecie, końcu tury i po wczytaniu save'a w trakcie tury, `ST.TURN.MARKERS.*`), Static/Live/Combo dostosowane do progów, sprzątanie runnera synchronizuje próg. `check_mod`: limit 4000 znaków na wartość = FAIL, kontrole progów, `OWNS QuickTricks`. Most: `at_quick`. Testy offline (lupa, atrapa Ext ze statami moda): static 14/14, state 75/75, symulacja 31/31. `check_mod` PASS, `--verify` 34 list / 0 różnic, pak 1 878 764 B (build 23:43:21), instalacja automatyczna po zamknięciu gry.
**Ryzyka (VERIFY, test P1-A):** T1.1 `IF(HasStatus)` + `UnlockSpellVariant` w `Boosts` statusu (brak wzorca 1:1); T1.2 czasy zdarzeń przy prawdziwych skillach; T1.3 `OnCast` a pobranie kosztu; `StatusRemoved` dla wygaśnięcia `AT_ECHO_OWNER`; `Osi.CombatGetGuidFor` (jak Tempo); ponowne `ApplyStatus` statusu `Overwrite` (tryb `refresh`) odświeża `Boosts`: nie wiem.
**Do decyzji autora:** poza walką dopłata stała 1; wspólny opis statusów progu (projekt pkt 13).

## 2026-11-30: test P1-A (build 2, 23:43:21, save AT_TEST_13, Karlach AT 13, przez most)
- **Przygotowanie (agent, most):** `at_sync` czysto (2 postacie AT: Karlach 13, Duergarka 8); `at_test static` PASS 248 / FAIL 0 (SKIP 14, N/A 8), nowe `S.TURN.*` i `S.QUICK.*` PASS. `state` nie puszczone (brak potwierdzenia bezpiecznego miejsca).
- **T1.1: wersja główna NIE działa, zapas potrzebny i działa.** `gate data`: `AT_QUICK_ON` nakładany przy każdym włączeniu (7× w logu), ale tooltip Aimed bez zmian = `IF(HasStatus)` w `Boosts` statusu liczy się tylko przy nałożeniu statusu. `gate refresh` (ponowne `ApplyStatus` progu, `Overwrite`; status znika na ok. 0,1 s): wariant działa, przełącznik nie gaśnie sam (autor). Zostaje `refresh`.
- **Dopłata w walce (autor: „wszystko zadziałało”):** 1 → 2 → 4 → 8, przełącznik szary przy 8 i 7 trikach, nowa tura: 1. Watch: 5 rzutów z Szybkimi sztuczkami, koszt = skill + próg (2/2/4/4/2), wszystkie OK, akcja 0 OK.
- **T1.2:** `UsingSpell` → ok. 1,0–1,14 s → OnCast (`AT_TRICK_SPENT`, `AT_QUICK_EV`) → wynik rzutu (`AT_DREQ_*`, `AT_SPLIT_EV_*`, `AT_ACE_MARK`) +0,1–0,4 s → `CastedSpell` 1,2–1,57 s. `UsingSpell` jest przed rzutem także przy prawdziwych skillach (premia Showmana przy `UsingSpell` OK). Splitting: `CastedSpell` przychodzi w trakcie łańcucha (skoki po nim do +0,1 s), debuffy z Lua (`DebuffRoll`) po `CastedSpell`. `Shout_Hide` (nie-AT): `CastedSpell` przed `UsingSpell` (para nieznaleziona, cofnięcie bez zmian Show = WARN).
- **T1.3:** przy `AT_QUICK_EV` koszt jest już pobrany (triki 6→4, 5→1, 7→3, 7→5). `swap now` też byłby bezpieczny; `defer` zostaje (bez szkody).
- **ABORT_MS:** skille AT maks. 1568 ms (n=8), obce spelle do 6001 ms (`Shout_MAG_Monk_Restore_Ki_Lesser`, bez wpływu na Show). Ustawione 5000 ms w `TurnCounter.lua` (wejdzie z buildem 3; w tej sesji przez `!at_turn abort 5000`).

## 2026-11-30: pakiet 1, buildy 3–4 (Showman, drabinka zwrotów)
**Decyzja autora (po P1-A):** zgoda na buildy 3–4; odstępstwa z projektu pkt 13 przyjęte (poza walką dopłata 1, wspólny opis progów, `gate refresh` na stałe).
**Build 3 (Showman):** `AT_Showman` (poz. 3), `Mechanics/Showman.lua` (`OWNS: Showman`), statusy `AT_SHOW_ARMED` (`IF(SpellId(17 skilli i skoków)):RollBonus(Attack,CharismaModifier)`), `AT_SHOW_1..4`, `AT_SHOW_FINALE` (aura 6 m, `TickType StartTurn`), `AT_SHOW_ALLY` (+1), `!at_show <0-4>`, lista `SHOW_ARMED` w rejestrze. Pak 1 887 957 B (00:15:42, bez instalacji).
**Build 4 (drabinka):** `AT_Ladder`, `AT_Ladder_Track` (poz. 5; hak `OnAttack` `IF(IsCritical())` na 13 SpellId bez skoków), `Mechanics/Ladder.lua` (`OWNS: Ladder`), `AT_LADDER_EV_CRIT`, `AT_LADDER_ACTION/BONUS/TRICK`, `TurnCounter.LadderUse`, `!at_ladder`, lista `LADDER` w rejestrze. `ABORT_MS` 5000 z P1-A. Pak 1 894 781 B (00:18:12), **zainstalowany**.
**Kontrole:** `check_mod` PASS, `--verify` 36 list / 0 różnic, offline static 38/38, state 90/90, symulacje zdarzeń 65/65. Most: `at_show`, `at_ladder` na białej liście. Test w grze: `docs/TESTY_ZBIORCZE.md`, P1-B.
**Ryzyka (VERIFY, P1-B):** T2.4 `RollBonus(Attack,CharismaModifier)`, T2.5 `RestoreResource(BonusActionPoint,1,0)`, T2.6 `KilledBy` przy obrażeniach z Lua (skoki, Moc), T2.7 `AT_ECHO_OWNER` przed `TurnStarted`, aura `not Self()` w grze.

## 2026-11-30: test P1-B (build 4, 00:18:12, save AT_TEST_13, Karlach AT 13)
- **Autor: „działa wszystko”** (Showman: premia +Cha od 2. innego skilla, powtórka/zwykły atak zerują, wskaźnik, aura; drabinka; Szybkie sztuczki; liczby etapu 2 w tooltipach).
- **Logi (agent):** Watch w normalnej grze 14 rzutów, wszystkie OK (koszt skill + próg, akcja). Wpisy 3–31 to `!at_test all` uruchomione przez autora (`Osi.UseSpell` omija koszty), bez znaczenia dla oceny. TurnLog: premia uzbrojona przy `UsingSpell` 2.+ innego skilla, „Finał Show” po 4. (Echo, Lacerating), drabinka: kill → akcja, show4 → akcja dodatkowa, crit → akcja dodatkowa (w innej turze), drugi krytyk w turze bez zwrotu. `KilledBy`: 3 zabójstwa, właściciel i atakujący = Karlach (T2.6 OK dla skilli). Wygaśnięcie `AT_ECHO_OWNER` przychodzi ok. 170 ms **po** `TurnStarted` (T2.7): strażnik duplikatu zadziałał (jeden reset).
- **`!at_test all` (autor, 01:02):** PASS 624, FAIL 7. 4 FAIL = błąd testu (pola funktorów `Array<stats::FunctorGroup>` zamiast „nieczytelne”), poprawione w build 4b (01:12:40, 1 895 162 B, instalacja po zamknięciu gry). 3 FAIL `ST.DROLL.VOLLEY.*` (rzut k20 Salwy na manekinach: wymuszone rzuty trafiły do manekinów w odwrotnej kolejności): mechanika spoza pakietu 1, prawdopodobnie niestabilny test, zgłoszone autorowi.
- **Obserwacja do decyzji:** tura skończyła się 1,25 s po `UsingSpell` ostatniego (4.) skilla, zanim przyszło `CastedSpell` i zabójstwo: zwrot „4. skill” i „zabójstwo” przepadły jako „poza turą” (log 791591652–791592952). Możliwa poprawka: okno łaski (zdarzenia z rzutu użytego w turze liczą się do niej przez kilka sekund po `TurnEnded`).
- **Kopie paków:** `backup/ArrowTrickster_P1_build2.pak` przez pomyłkę nadpisana buildem 4b i usunięta (duplikat); build 2 da się odtworzyć tylko z historii plików (drzewo sprzed pakietu: `backup/pre_pakiet1_2026-11-29/`).
- **Wyjaśnienie urwanego zwrotu (2026-11-30, hipoteza autora potwierdzona logiem):** Lacerating: Rozżarzenie (4. skill w Show) zabiło ostatniego wroga. Gra zakończyła walkę: `TurnEnded` (+1,25 s), zabójstwo (+1,30 s), `LeftCombat` (+1,34 s), `CastedSpell` (+1,62 s). Zwrot przepadł, bo walka się skończyła. Poza walką akcja i tak nie ma znaczenia, więc **bez poprawki** (okno łaski niepotrzebne). Opóźniania tury przez Lua nie robimy: brak znanego API SE/Osiris do wstrzymania kolejki tur (nie wiem; bez wzorca).
- Przy okazji potwierdzone: aura „Finał Show” nałożyła `AT_SHOW_ALLY` na 3 sojuszników (w tym Duergarkę), bez Karlach (`not Self()` działa).
- **Decyzja autora:** nazwy robocze statusów Showmana i drabinki zostają (ważne, że są widoczne).- **Decyzja autora:** premia Showmana = pełny modyfikator z Charyzmy, także ujemny (Cha ≤ 9 daje karę). Bez `max(0, …)`. **Pakiet 1 zamknięty.**

## 2026-11-30: projekt pakietu 2 (rangi II/III + 1 akcja na 10), wersja 1, bez kodu
`docs/projekt_pakiet2.md`: pasywki rang `_II` (poz. 6) i `_III` (poz. 11) jako znaczniki i nośniki `Boosts`; Lacerating II przez gotowy hak `DebuffRoll.LACERATING_II_PASSIVE`, III przez `Osi.GetStatusTurns` + ponowne nałożenie; Salwa II warunkowa Moc, III `ModifyAreaRadius` + 3. zestaw; Echo: osobne powroty na rangę wybierane w `OnRemoveFunctors`, III z wybuchem 4 m; Aimed: `RollBonus`/`DamageBonus` z pasywek, III −50% ruchu zamiast unieruchomienia; Szybka ręka II aura +1k4 (Lua), III znacznik w liczniku tury; `AT_ExtraAction` na poz. 10. 6 buildów + test zbiorczy P2. Pytania P2.1–P2.6, ryzyka R1–R6.
**Decyzje autora do projektu pakietu 2 (wersja 2):** P2.1 ranga widoczna na skillu (osobny spell na rangę, „X II” zastępuje „X”, niższa ranga znika); P2.2–P2.5 wybór agenta: Lacerating III przedłuża wszystkie moje debuffy (także z tego strzału), Salwa III „Żar i niedola” (Rozżarzenie + Niedola), Szybka ręka III: powtórka liczy się jak nowy skill, ponowne II bez rzutu k20; P2.6 tak (połowa Mocy na pobocznych tylko z moim debuffem). Nowe ryzyka: R7 długość list SpellId (`AT_Ace` > 4000 po rangach), R8 trwałość `Osi.RemoveSpell` dla spelli z progresji, R9 pasek akcji. Build 1 pakietu 2 = szkielet rang + krótka próba w grze na Aimed II.


## 2026-11-30: pakiet 2, build 0 (+1 akcja na poz. 10)
Zgoda autora na kod pakietu 2 („rozpocznij 1 małe zadanie”). Kopia drzewa: `backup/pre_pakiet2_2026-11-30/`. Pasywka `AT_ExtraAction` (`Boosts` `ActionResource(ActionPoint,1,0)`, wzorzec [V] Gustav `GustavDev/Stats/Generated/Data/Passive.txt:529-535` LOW_GithProdigy_UnnaturalGrowth, ikona vanilli `GenericIcon_Intent_Buff`), `PassivesAdded` poz. 10, rejestr (`pasywki`), loca EN „Extra Action” / PL „Dodatkowa akcja” (opis wg wzorca vanilli, termin „akcja” oficjalny; nazwy robocze do decyzji autora). Na save'ie Karlach (AT 13) dokłada ją `QoL_ProgressionSync`. `check_mod` PASS, `gen_registry --verify` 36/0. Pak: `backup/ArrowTrickster_P2_build0.pak`. Wydzielone z buildu 1 (pkt 10 projektu), bo niezależne od rang.

## 2026-11-30: pakiet 2, build 1 (szkielet rang + próba Aimed II)
- **R7 rozwiązane w danych, bez listy wspólnej:** wzorców „skill AT” nie ma (`IsSpellSchool` = zamknięte szkoły vanilli przez `HitDescription`, `HasSpellFlag` bez flagi własnej: obca szkoła zmieniłaby interakcje z cudzymi pasywkami). Zamiast tego w `AT_Ace.StatsFunctors` usunięty 2. funktor (`RemoveStatus(AT_ACE_PRIMED)`, warunek identyczny z 3.), a `AT_ACE_MARK` dostał `OnRemoveFunctors` `RemoveStatus(AT_ACE_PRIMED)` (wzorzec [V] Gustav `Status_BOOST.txt:1743`). Pole 1 988 → 1 420 znaków; po wszystkich rangach ok. 3 100 (< 4000). Kolejność bezpieczna: zwrot (funktor 1) przed zdjęciem; `AT_Ace_Miss` nakłada MARK przed PRIMED. Drobna różnica: PRIMED znika razem z MARK (wcześniej mógł zostać sam, bez skutku, bo `AT_Ace` wymaga MARK).
- **Odstępstwo od projektu pkt 2 (do akceptacji autora):** bez pasywek-znaczników `AT_X_II/III`: nazwa koliduje ze spellem rangi (`check_mod`: duplikat statu). Ranga = sam spell; Lua sprawdza `HasSpell(AT_X_II)`. Checklista pkt 6 (pasywka `_I`) bez zmian dla rangi I.
- **Rangi w rejestrze:** pola `ranga`, `zastepuje`. `QoL_ProgressionSync`: `Expected()` wyklucza spelle wyparte wyższą rangą, `Diff().rankReplaced`, automat (wczytanie/awans/respec) zdejmuje **tylko** wyparty spell (`Osi.RemoveSpell`, R8 VERIFY); `!at_sync` pokazuje „rangi do zamiany”. Respec w dół: niższa ranga wraca automatem (brakująca), wyższa zostaje jako nadmiar do `!at_sync apply`.
- **Aimed II (próba R8):** `AT_Aimed_II` (`using AT_Aimed`, 3k8 w `SpellSuccess` i `TooltipDamageList`, bez kary −1), lista `AT Arrow Trickster L6 Ranks II` (`f9b2653d-…`, `AddSpells` poz. 6), loca EN/PL, wszystkie listy SpellId (`spellid_add`). Test `S.RANK` w `Tests/Cases/Static.lua`. Atrapa offline (lupa): poz. 5 → `AT_Aimed`; poz. 6/12 → dodaje `AT_Aimed_II`, zdejmuje `AT_Aimed`, po zamianie 0 braków / 0 nadmiaru. `check_mod` PASS, `gen_registry --verify` 36/0. Pak: `backup/ArrowTrickster_P2_build1.pak`.

## 2026-11-30: P2-A, wynik R8 = NIE (build 1b: zapas z projektu)
Most, build 01:45:06: przy wczytaniu automat zdjął `AT_Aimed` (`Osi.RemoveSpell` = sukces), a `!at_sync` chwilę później znów widzi go u Karlach (AT 13) i Duergarki (AT 8). `AT_Aimed_II` pojawił się wstecznie sam (z `AddSpells` poz. 6, bez Lua). Wniosek: gra przebudowuje księgę z progresji przy wczytaniu (jak E16), `RemoveSpell` na spellu z progresji nie trzyma.
**Build 1b (zapas, czysto w danych, mechanizm gry):** `AT_Aimed` nadaje `AT_Aimed_I` przez `UnlockSpell` (jak Lacerating), lista L5 = tylko `AT_Split`, wiersz poz. 6 `PassivesRemoved: AT_Aimed_I` (wzorzec [V] Shared `Progressions.lsx` `PassivesRemoved` `RageUnlock`). Lua (`QoL_ProgressionSync`) już niczego nie zdejmuje, tylko ostrzega (`rankReplaced`). Skutek uboczny: Aimed nie jest widoczny na ekranie awansu poz. 5 (drugi wyjątek obok Lacerating, do akceptacji autora). Ten sam wzorzec dla każdego skilla z rangami: każda ranga, którą wyższa ma wyprzeć, musi być nadana przez `UnlockSpell` w pasywce zdejmowanej `PassivesRemoved` (ranga I w `AT_X_I`; ranga II pod III w ukrytej pasywce, np. `AT_X_Rank2`, poz. 6, zdejmowanej na 11). Ostatnia ranga może iść przez `AddSpells`. Pak `backup/ArrowTrickster_P2_build1b.pak` (instalacja po zamknięciu gry).

## 2026-11-30: decyzja autora: ogólna pasywka rangi (build 1c)
**Decyzja autora:** rangi nadaje jedna ogólna pasywka na poziom rangi, nie lista na skill. `AT_Ranks_II` (poz. 6, widoczna na ekranie awansu, robocze „Mistrzostwo trików II” / „Trick Mastery II”) ma `UnlockSpell` wszystkich spelli rangi II (dziś `AT_Aimed_II`); na poz. 11 `AT_Ranks_III` + `PassivesRemoved: AT_Ranks_II`. Ranga I każdego skilla przez `UnlockSpell` w `AT_X_I` (poz. 1–5), zdejmowana `PassivesRemoved` na poz. 6. Lista `AT Arrow Trickster L6 Ranks II` (`f9b2653d-…`) usunięta. Lua: `Expected()` liczy rangi także z `UnlockSpell` pasywek; Lacerating II/III i inne mechaniki Lua sprawdzają `HasPassive('AT_Ranks_II'/'AT_Ranks_III')`. Opis `AT_Ranks_II` rośnie z każdym buildem (lista ulepszonych skilli). `check_mod` PASS, verify 36/0, atrapa: poz. 5 / 6 / 12 OK.

**P2-A na buildzie 1c (2026-11-30 02:12, most):** autor: na pasku od wczytania „Wymierzony strzał II”. `at_sync`: Karlach (13) i Duergarka (8) 0 braków, 0 nadmiaru, niższa ranga: brak (gra zdjęła rangę I przez `PassivesRemoved` wstecznie na istniejącym save'ie). `at_test static`: PASS 283, FAIL 0, SKIP 18, N/A 8; `S.RANK.*` PASS. Mechanizm rang potwierdzony; zostaje sprawdzenie po zapisie i ponownym wczytaniu.

## 2026-11-30: pakiet 2, build 2 (Wymierzony strzał III + AT_Ranks_III)
Autor potwierdził P2-A po ponownym wczytaniu („działa”: II zostaje, I nie wraca). Build 2: `AT_Aimed_III` (`using AT_Aimed_II`, 4k8, `SpellProperties` `ApplyStatus(SELF,AT_AIMED_SLOWED,100,1)`), status `AT_AIMED_SLOWED` „Odmierzony krok” / „Measured Step” (robocze; `ActionResourceMultiplier(Movement,50,0)`, wzorzec [V] GustavDev `Status_BOOST.txt:3011`; termin PL „prędkość ruchu” z vanilli). `AT_Ranks_III` (poz. 11, `UnlockSpell(AT_Aimed_III)`), poz. 11 `PassivesRemoved: AT_Ranks_II`. Rejestr: `AT_Aimed_III` ranga 3, zastępuje `AT_Aimed_II`; wszystkie listy SpellId. Test live `L2.AIMED` rzuca najwyższą posiadaną rangę i sprawdza właściwy status (III: Odmierzony krok, bez unieruchomienia). VERIFY: czy mnożnik w trakcie tury tnie też pozostały ruch. `check_mod` PASS, verify 37/0. Pak `backup/ArrowTrickster_P2_build2.pak`. „Umbral Step dozwolony” (Aimed III) w pakiecie 3.

## 2026-11-30: pakiet 2, build 3 (Salwa II + Echo II)
- **Salwa II:** kontener `AT_Volley_II` (`using AT_Volley`) + warianty `AT_Volley_II_BloodMist/_Rot` (`using` wariantów I, `SpellContainerID AT_Volley_II`), `SpellSuccess` z `LevelMapValue(AT_Moc)` zamiast `AT_MocHalf`; żądania `AT_DREQ_*` bez zmian (DebuffRoll rozpoznaje po statusie). Opisy wariantów wspólne z rangą I, nowy opis kontenera (+ pełna Moc). `check_mod`: `DEBUFFROLL_HOOKS` + warianty II.
- **Echo II:** `AT_Echo_II` nakłada własny zegar `AT_ECHO_OWNER_II` (`using AT_ECHO_OWNER`, własny `StackId`), który odpala `AT_Echo_Return_II` (50%: `MainRangedWeapon/2`). Bez warunku na pasywkę w `OnRemoveFunctors` (R3 nie dotyczy). `TurnCounter.lua`: `M.ECHO_OWNERS` (zbiór zegarów) = wczesny start tury dla każdej rangi.
- **Ranga I przez `UnlockSpell`:** `AT_Volley_I` i `AT_Echo_I` (jak Aimed); listy L2 Volley i L4 Echo usunięte (UUID w `uuid_registry.md` przekreślone); poz. 6 `PassivesRemoved: AT_Aimed_I;AT_Volley_I;AT_Echo_I`; `AT_Ranks_II` = Aimed II, Salwa II, Echo II. Skutek: Salwa (poz. 2) i Echo (poz. 4) nie są już widoczne na ekranie awansu (jak Lacerating, Aimed).
- `check_mod` PASS, verify 40/0, `AT_Ace.StatsFunctors` 1 766 znaków. Pak `backup/ArrowTrickster_P2_build3.pak`. Numeracja buildów przesunięta względem projektu pkt 10 (Salwa/Echo II przed Lacerating).

## 2026-11-30: pakiet 2, build 4 (Lacerating II + P2.5)
`AT_Lacerating_II` (kontener, `using AT_Lacerating`) + 6 wariantów `AT_Lacerating_II_<X>` (`using` wariantów I, `SpellContainerID AT_Lacerating_II`, te same żądania `AT_DREQ_*`). Ranga I: `AT_Lacerating_I` (już `UnlockSpell`) w `PassivesRemoved` poz. 6; `AT_Ranks_II` + `UnlockSpell(AT_Lacerating_II)`. `DebuffRoll.lua`: `LACERATING_II_PASSIVES = {AT_Ranks_II, AT_Ranks_III}` (promocja „inny mój debuff → od razu II”, hak `promote` bez zmian), `II_REFRESH_ROLLS = false` (P2.5; dotyczy wszystkich skilli z k20). Test `ST.DROLL.DECIDE`: przypadki II_REFRESH_OK/FAIL jawnie `iiRefreshRolls = true`, nowy `II_REFRESH_DEFAULT_P25`. `check_mod`: `DEBUFFROLL_HOOKS` + warianty II. PASS, verify 40/0.

## 2026-11-30: pakiet 2, build 5 (Lacerating III)
`AT_Lacerating_III` + 6 wariantów (`using` wariantów II, `SpellContainerID AT_Lacerating_III`), `AT_Ranks_III` + `UnlockSpell(AT_Lacerating_III)`. `DebuffRoll.lua`: `M.StatusTurns` (`Osi.GetStatusTurns`, **VERIFY R4**: parametr wyjściowy jako wynik), `M.ExtendMine(caster, target)` przedłuża każdy mój debuff na celu o 1 turę (ponowne `ApplyStatus` z `(tury + 1) * 6 s`), wołane z `OnRequest` po żądaniu Laceratinga, gdy strzelec ma `AT_Ranks_III` (po odstępie napisów; P2.2: także przy nieudanym k20, wtedy tylko wcześniejsze). Log `debuffroll[lacerating III]` (przedłużone / „nie odczytano tur” = R4 nie działa → zapas `Ext.Entity`). Ponowne nałożenie trafia do `TurnCounter` tylko jako wpis dziennika. `check_mod` PASS, verify 40/0.

## 2026-11-30: pakiet 2, build 6 (Salwa III)
`AT_Volley_III` (`using AT_Volley_II`) + warianty `_BloodMist`, `_Rot` (`using` wariantów II, `AreaRadius 6`) i nowy `AT_Volley_III_EmbersBane` „Żar i niedola” / „Embers and Bane” (P2.3: Rozżarzenie + Niedola; `using AT_Volley_II_Rot`, własne `SpellSuccess` z żądaniem `AT_DREQ_EMBERBANE`, ikona `AT_Icon_Lacerating_Burn`). Status `AT_DREQ_EMBERBANE` (`using AT_DREQ_BLEED`), `DebuffRoll.PACKS` + `{BURNING, BANE}`, `check_mod` `DEBUFFROLL_HOOKS`. `AT_Ranks_III` + `UnlockSpell(AT_Volley_III)`. PASS, verify 41/0. Pełna Moc dziedziczona z II.

## 2026-11-30: pakiet 2, build 7 (Echo III)
`AT_Echo_III` (`using AT_Echo_II`) → zegar `AT_ECHO_OWNER_III` → `AT_Echo_Return_III` (dla każdego celu z `AT_ECHO_MARK`): pełna Moc przy moim debuffie, `CreateExplosion(AT_Echo_Burst)`, zdjęcie moich debuffów (zamiast odświeżenia), zdjęcie znacznika. `AT_Echo_Burst` (pocisk-wybuch, `AreaRadius/ExplodeRadius 4`, `IsTrap`, wzorzec [V] GustavDev `Spell_Projectile.txt:534`, `:709`): 75% broni (`MainRangedWeapon/2+(MainRangedWeapon/2)/2`, bez mnożenia w formule) każdemu wrogowi w 4 m, także celowi głównemu; połowa Mocy na celach pobocznych (bez `AT_ECHO_MARK`) z moim debuffem (P2.6). Kolejność odporna na wyścig: cel główny traci debuffy, więc nie dostaje połowy Mocy z wybuchu. **Ryzyka (VERIFY):** `context.Source` wybuchu = strzelec (inaczej Moc/„mój debuff” nie zadziała); wybuch może trafić neutralnych (warunek `not Ally()`). `TurnCounter.ECHO_OWNERS` + `_III`. Rejestr: `AT_Echo_Return_III`, `AT_Echo_Burst` wewnętrzne. PASS, verify 44/0.

## 2026-11-30: pakiet 2, build 8 (Szybka ręka II/III) — koniec kodu pakietu 2
- **II w danych (zamiast Lua z projektu pkt 7):** `AT_Sleight_II` (`using AT_Sleight`, `AreaRadius 6`, `TargetConditions Self() or (Ally() and not Dead())`, wzorzec [V] Shared `Spell_Shout.txt:2991` Shout_Aid), zwrot Trików tylko `IF(Self())`, status `AT_SLEIGHT_CHEER` „Zręczne dłonie” / „Quick Hands” (robocze; `RollBonus(Attack,1d4)`, 2 tury, wzorzec [V] GustavDev `Status_BOOST.txt:6405`). Prościej niż aura w Lua (bez szukania sojuszników w promieniu). VERIFY: czy `RestoreResource(SELF,…)` w `IF(Self())` odpala raz.
- **III:** `AT_Sleight_III` (`using AT_Sleight_II`), flaga rejestru `nastepny_nie_powtorka`; `TurnCounter.lua`: `Classify` → `freeNext`, `OnUse` ustawia `st.freeRepeat`, najbliższy skill w tej turze zużywa znacznik, a powtórka liczy się jak nowy skill (Show +1, premia, grupa nie dubluje się w łańcuchu); `ResetTurnFields` czyści. Test `ST.TURN.SLEIGHT_III`; atrapa offline: flaga / add Show 2 z premią / reset przy kolejnej powtórce / zużycie przez inny skill.
- Ranga I przez `UnlockSpell` w `AT_Sleight_I`, lista L3 usunięta (UUID przekreślone), poz. 6 `PassivesRemoved` + `AT_Sleight_I`. `AT_Ranks_II/III` + Szybka ręka. PASS, verify 44/0.
- **Stan pakietu 2:** wszystkie rangi II/III z konceptu v6 pkt 5 (Lacerating, Salwa, Echo, Aimed, Szybka ręka) + `AT_ExtraAction`. Splitting bez rang (poza zakresem). Następny krok: test zbiorczy P2.

## 2026-11-30: pakiet 2, build 8b (poprawka kosztu kontenerów II/III)
`at_test static` przez most (build 8, Karlach 13): PASS 360, FAIL 4, SKIP 18, N/A 8; `at_sync` czysty (0 braków, 0 nadmiaru, niższa ranga: -). 4 FAIL = `S.COSTS` dla kontenerów `AT_Lacerating_II/III` i `AT_Volley_II/III`: `using` nie przenosi `UseCosts` na kontener (puste w SE). Poprawka: `UseCosts` (i `DualWieldingUseCosts` dla Lacerating) wpisane wprost w te 4 kontenery, jak w kontenerach rangi I. `check_mod` PASS, verify 44/0. Pak `backup/ArrowTrickster_P2_build8b.pak` zbudowany, **nie zainstalowany** (gra trzyma plik; `build.ps1` skopiuje po zamknięciu gry: uruchom `build.ps1` ponownie).

## 2026-11-30: test P2 (część 1) i build 8c (kolejność `using` kontenerów)
- **Most (build 8b):** `at_sync` czysty (Karlach 13, Duergarka 8), `at_test static` PASS 364, FAIL 0.
- **Autor:** 2 akcje na turę (Karlach) OK; Aimed III i Echo III na pasku; Salwa III i „Żar i niedola” działają (log: `AT_DREQ_EMBERBANE` na 12 celów, 11 sukcesów); Lacerating nakłada debuffy. **Błąd:** warianty Salwy i Lacerating rang II/III na pasku osobno, bez kontenera (i bez „III” w nazwie, bo warianty mają nazwy z rangi I).
- **Przyczyna:** `AT_Lacerating_II` i `AT_Volley_II` mają `using` na kontener rangi I, który stał **niżej w tym samym pliku**. Gra nie dziedziczy wtedy pól (pusty `UseCosts` w SE = ten sam objaw; build 8b dopisał koszt wprost, ale nie `IsLinkedSpellContainer`, ikonę, celowanie). Kontenery III dziedziczą z II, więc też zepsute.
- **Poprawka (build 8c):** kontenery `AT_Lacerating` i `AT_Volley` przeniesione nad bloki rang II/III (treść bez zmian). `check_mod`: nowa reguła FAIL dla `using` na wpis niżej w tym samym pliku (sprawdzona na starej kolejności: 2 FAIL). PASS. Pak `backup/ArrowTrickster_P2_build8c.pak`, **nie zainstalowany** (gra trzyma plik).
- **Echo III (TurnLog):** `AT_ECHO_OWNER_III` → `AT_Echo_Return_III` na początku tury, licznik tury: duplikat startu pominięty (`TurnStarted` przyszło 250 ms przed wygaśnięciem zegara), powrót jako `internal` (bez wpływu na Show). Autor: wybuch jest.
- Lacerating III jeszcze nie strzelany (brak `debuffroll[lacerating III]`).
- **Build 8d (decyzja autora „tak”: numer rangi na każdym wariancie):** 16 nowych nazw wariantów II/III (EN/PL, np. „Rozdzierająca strzała II: Krwawa rana”, „Krwawa mgła III”), wpisane `DisplayName` w wariantach (wcześniej dziedziczone z rangi I); „Żar i niedola” → „Żar i niedola III” (ten sam uchwyt, wersja 2). Opisy wariantów nadal wspólne z rangą I. `check_mod` PASS, verify 44/0. Pak `backup/ArrowTrickster_P2_build8d.pak`, **zainstalowany** (zawiera też poprawkę 8c).
- **Autor: brak licznika Tempa/Show.** Tempo nie ma wskaźnika (nigdy nie miało, tylko przyrost Trików). Show (`AT_SHOW_1..4`) jest tylko w trakcie własnej tury od 1. skilla, znika na jej końcu (TurnLog: `AT_SHOW_1` nałożony 825997713). Do wyjaśnienia z autorem, czy chce stałego licznika.

## 2026-11-30: test zbiorczy P2 (część 2, build 8d) i build 8e (tylko testy)
- **Autor:** kontenery Salwy i Rozdzierającej strzały wróciły, w środku warianty „III”; Duergarka (rangi II) działa. Szybka ręka: autor użył **Szybkich sztuczek** (przełącznik z dopłatą), nie skilla „Szybka ręka III” (`AT_Sleight_III` nie występuje w TurnLog) → Szybka ręka III (powtórka jako nowy skill) nadal niesprawdzona w grze.
- **Lacerating III / R4 OK:** `debuffroll[lacerating III]: przedluzone: AT_BLEEDING_I:2->3` (`Osi.GetStatusTurns` działa). Echo III: powrót ponownie OK.
- **Most (autor: bezpieczne miejsce):** `at_test state` PASS 303 / FAIL 4; `live` PASS 46 / FAIL 1 (flaky); `combo` PASS 3 / FAIL 0 (64 N/A).
  - `ST.DROLL.FAIL_NO_REFRESH`: 11,6 → 17,6 s = +1 tura z Lacerating III (P2.2, także przy porażce). Test zakładał rangę I/II → przy `AT_Ranks_III` oczekuje +6 s.
  - `ST.DROLL.VOLLEY.OK_SET/FAIL_SET/ONE_ROLL` (od P1-B): błąd testu, dwie kolejki `ForceRolls` ustawiane od razu, druga nadpisywała pierwszą (d1 dostawał 1/1). Rozdzielone na dwa kroki z czekaniem.
  - `L2.DROLL.VOLLEY.PER_TARGET`: Salwa trafiła 5 celów (inne manekiny w strefie), 1/1 przypadło trzeciemu. Test sprawdza teraz zgodność zestawu z wynikiem rzutu każdego celu (z `DR.Last`), nie kolejność.
- `check_mod` PASS. Pak `backup/ArrowTrickster_P2_build8e.pak` (tylko `Tests/Cases`), instalacja po zamknięciu gry.
- **Szybka ręka III w grze (build 8d): FAIL.** TurnLog: Lacerating (Show 1) → `AT_Sleight_III` („nastepny bez powtorki”) → Lacerating = `reset` „powtorka”. Przyczyna: `freeRepeat` nie było w `TurnCounter.M.FIELDS`, więc znacznik nie przechodził przez zapis w ModVars (`Save`/`Load`) między rzutami. `ST.TURN.SLEIGHT_III` przechodził, bo liczy na stanie w pamięci.
- **Build 8f:** `freeRepeat` w `M.FIELDS`; nowy test `ST.TURN.FIELDS_PERSIST` (każde pole ze `StartTurn`/`OnUse`/`ResetTurnFields` musi być w `FIELDS`). Zawiera też 8e (testy Salwy i `FAIL_NO_REFRESH`). `check_mod` PASS. Pak `backup/ArrowTrickster_P2_build8f.pak`, **zainstalowany**.
- Oczekiwane po poprawce: A (Show 1) → Szybka ręka III (neutralna, Show 1) → A = nowy skill (Show 2, premia z Cha) → A znowu = reset.

## 2026-11-30: test zbiorczy P2 zaliczony, pakiet 2 zamknięty (build 8f w grze, 8g = poprawka testu)
- **Autor:** Szybka ręka III na buildzie 8f działa (A → Szybka ręka III → A = Show rośnie, kolejne A = reset). Log tury nadpisany po ponownym wczytaniu (`AT_TurnLog.json` od nowa przy wczytaniu save'a), potwierdzenie autora.
- **Most (build 8f, autor: bezpiecznie):** `at_sync` czysty; `static` PASS 364 / FAIL 0; `state` PASS 308 / FAIL 0 (w tym `ST.TURN.FIELDS_PERSIST`, poprawione `ST.DROLL.VOLLEY.*` i `FAIL_NO_REFRESH`); `live` PASS 49 / FAIL 1: `L2.SPLIT.MISS_NODMG` (flaky) = błąd testu: porównanie HP chybionego celu z maksimum, a manekin dostał 2 × 6 w poprzednich przypadkach (510 → 498; przy pudle 0). `L2.DROLL.VOLLEY.PER_TARGET` po poprawce PASS.
- **Build 8g:** `MISS_NODMG` porównuje z HP sprzed strzału. `check_mod` PASS. Pak `backup/ArrowTrickster_P2_build8g.pak`, instalacja po zamknięciu gry (sam test, mechaniki jak 8f).
- **Pakiet 2 zamknięty.** Otwarte do pakietu 3+: VERIFY z buildów 2/7/8 niesprawdzane osobno (czy mnożnik ruchu Aimed III tnie resztę ruchu w turze; `context.Source` wybuchu Echo III = strzelec dla Mocy; `RestoreResource` Szybkiej ręki II raz), autor ocenił „działa” bez pomiaru. Stały wskaźnik Tempa/Show: do decyzji autora (dziś Show tylko w trakcie własnej tury).

## 2026-11-30: pakiet 3, projekt wersja 2 (decyzje autora D1–D7), commit pakietu 2
- **Git:** commit `c0666f0` „Pakiet 2: rangi II/III, poprawki 8b-8g” (push na `main`, `check_mod` PASS przed commitem).
- **Decyzje autora (projekt `docs/projekt_pakiet3.md` pkt 9, wpisane też do konceptu v6 pkt 5, 6, 12):**
  - D1: Sentinel III: kolejne przechwycenie w tej samej rundzie droższe 2/3/6/10/15, nowa runda od 2.
  - D2: postawa Sentinela = skill-przełącznik do końca walki; przechwycenie domyślnie pyta, opcjonalnie automat. Sprawdzone: możliwe także bez reakcji i z kosztem w zasobie klasy ([V] GustavDev `Interrupt.txt:171` `Interrupt_MAG_ParalyzingCritical`, `InterruptDefaultValue "Ask;Enabled"`).
  - D3: Umbral Step bez kosztu ruchu.
  - D4: zniżka w ciemności: jedna próba w danych na Aimedzie; przy porażce zwrot z Lua (ograniczenie: gra blokuje rzut przy pełnym koszcie).
  - D5: Znikający łucznik: najpierw niewidzialność, potem automatyczny teleport 3 m od atakującego; niewidzialność jak vanilla, kończy się przy następnym strzale lub skillu.
  - D6: Teleporting tylko wróg albo sojusznik.
  - D7: ikony z vanilli; kolejność oprawy: ruchy postaci → ikony → efekty i kolory.
  - Ruchy: Umbral Step = DA ShadowStep (ten sam zestaw animacji co vanillowy Misty Step), Teleporting = DA Door, Sentinel = ruch zwykłego strzału z łuku bez obrażeń, niebędący zwykłym atakiem, Znikający łucznik = ruch Misty Step.
- **Ustalenia z danych:**
  - Zwykły atak wykrywa lista `SpellId` z rejestru (`zwykle_ataki`; `AT_Tempo_Track`, `Tempo.lua` `onSpell`), więc własny `AT_Sentinel_Shot` (flaga `wewnetrzny`) jej nie złapie; testy `S.SENTINEL.NOT_BASIC`, `ST.SENTINEL.SHOT_NO_RESET` w projekcie.
  - Odegranie ruchu z Lua: Osiris `PlayAnimation` bierze zasób animacji, nie zestaw `SpellAnimation`; UUID ruchu Misty Step nieznany → bez tej drogi. Ruch daje spell-oprawa `AT_Vanish_Step` rzucany przez przerwanie (`UseSpell`, jak DA), Lua robi tylko teleport.
  - Brak kontekstu przerwania po obrażeniach (`ValueLists.txt:1730`): reakcja odpala przy trafieniu, więc `AT_VANISHED` bez zdejmowania od obrażeń.
- **Nowe pytania do autora:** D8 (jedno przerwanie Sentinela + dopłata z Lua vs osobne przerwanie na próg; ustawienie automat jest na identyfikator), D9 (6.+ przechwycenie w rundzie), D10 (definicja rundy).
- **Propozycja:** napisy „Show II / III / IV!” nad głową wg wzorca napisu rzutu `DebuffRoll` (status-napis, `STAGGER_MS`), build 0 pakietu 3.
- Kodu brak (czeka na zgodę autora).

## 2026-11-30: pakiet 3, projekt wersja 3 (D8–D10, napisy Show, S3, S11), zgoda na kod
- D8: jedno przechwycenie Sentinela, koszt 2 w danych, blokada progu w danych, nadwyżka z Lua; napis nad głową z kosztem następnego (EN „Sentinel: next N”, PL „Strażnik: następne N”; po wyczerpaniu I/II „Sentinel: spent” / „Strażnik: wyczerpany”).
- D9: 6.+ przechwycenie w rundzie = 15. D10: runda = od początku tury postaci do początku następnej.
- Napisy Show II/III/IV!: build 0. S3: jedna próba wzorca widoczności, fallback 18 m. S11: wpis w koncepcie pkt 13.
- Zgoda na kod: buildy 0–5 wg pkt 10 projektu, potem stop na P3-A (instrukcja krok po kroku).

## 2026-11-30: pakiet 3, build 0 (napisy Show), build 1 (Evasion, Cienisty łucznik), build 2 (próba zniżki D4a)
- **Build 0:** statusy-napisy `AT_SHOW_TXT_2/3/4` („Show II”, „Show III”, „Show IV!”, EN = PL; wzorzec `AT_DROLL_*`: `DisablePortraitIndicator;IgnoreResting;DisableCombatlog`, wspólny `StackId AT_SHOW_TXT`, 6 s). `Showman.lua`: czysta `M.Overhead(have, want)` (napis tylko przy wzroście wskaźnika do 2/3/4; bez napisu przy 1, resecie, powtórce i 5.+), nakładanie w `M.Sync` z opóźnieniem `DebuffRoll.STAGGER_MS`. Testy `S.SHOW.TEXT.*`, `ST.SHOW.OVERHEAD.*` (8 przypadków). Atrapa offline (lupa): smoke Showmana 0 błędów (napisy 2 → 3 po resecie, 4, brak przy 5.). Pak `backup/ArrowTrickster_P3_build0.pak`.
- **Build 1:** `AT_Evasion` (`AreaDamageEvade()`, uchwyty z oficjalnym tekstem: EN „Evasion”, PL „Odskok”), `AT_ShadowArcher` (Boosts Arcane Vision z Duskblade'a bez światła; `OnMovedDistance;OnObscurityChanged` jak vanilla `ShadowyRetreat`/`ShadowStealth` → znacznik `AT_IN_SHADOW` przy zasłonięciu, zdjęcie przy `Clear`), poz. 7. Rejestr: pasywki. Nowy plik testów `Tests/Cases/Pakiet3.lua` (`S.P3.SHADOW`). Pak `backup/ArrowTrickster_P3_build1.pak`.
- **Build 2 (D4a):** `AT_IN_SHADOW.Boosts = UnlockSpellVariant(SpellId('AT_Aimed') or …_II or …_III, ModifyUseCosts(Add,AT_Tricks,-1,0), ModifyIconGlow(), ModifyTooltipDescription())` (składnia jak `AT_QUICK_COST_*`). `check_mod`: reguła pokrycia Szybkich sztuczek tylko dla statusów z `ModifyUseCosts(Replace,ActionPoint,0,0,ActionPoint)` (4 statusy progu nadal sprawdzane). `Mechanics/ShadowArcher.lua`: komenda `at_shadow [on|off]` (wymuszenie znacznika do próby; most). Test `S.P3.SHADOW_DISCOUNT`. Opis pasywki mówi już o zniżce dla wszystkich skilli (dziś tylko Aimed: build 9). Pak `backup/ArrowTrickster_P3_build2.pak`. **Wynik próby: P3-A** (tooltip 2 → 1 i faktyczne pobranie; łączenie z wariantem Szybkich sztuczek = nowe ryzyko S12).

## 2026-11-30: pakiet 3, build 3 (Umbral Step), build 4 (Teleporting Shot), build 5 (Umbral Sentinel I/II)
- **Efekty (ustalenie):** UUID efektów DA (`Target_DRC_ShadowStep`, `Teleportation_DRC_Door`, Overwatch) nie występują w vanilli, są tylko w paku Death Archera, a ten nie jest aktywny (`modsettings.lsx`: GustavX, UnlockLevelCurve, ArrowTrickster). Ruch postaci (`SpellAnimation`) z DA = animacje vanilli, efekty z vanillowych odpowiedników (Misty Step, Dimension Door). Kopie efektów DA: etap „efekty i kolory”.
- **Build 3, Umbral Step:** `AT_UmbralStep` / `_II` / `_III` (`Spell_Target.txt`, 18/21/24 m, `BonusActionPoint:1` bez ruchu, flagi i ruch z DA, `RequirementConditions` z `AT_AIMED_ROOTED` i progiem użyć), statusy `AT_STEP_USED_1/2/3` (wspólny `StackId`; `_1` i `_2` = wariant kosztu: `Replace,BonusActionPoint` + `Add,AT_Tricks,2|3`), `AT_UmbralStep_I` (poz. 2, zdejmowana na 6), `AT_Ranks_II/III` + `UnlockSpell`, opisy rang w wersji 2. Lua `Mechanics/UmbralStep.lua` (`OWNS: UmbralStep`): po rzucie (licznik tury, `SkillDone`) następny próg, reset na początku i końcu tury oraz po walce; poza walką bez licznika. Komenda `at_step [reset]`. `check_mod`: `OWNS UmbralStep` (żadne dane nie nakładają `AT_STEP_USED_*`). Testy `S.P3.STEP`, `ST.P3.STEP`; smoke (atrapa ze `StackId`): 1 → 2 → 3, inny skill bez zmian, reset w turze i po walce, poza walką nic. Nazwy robocze: „Krok w mroku” (oficjalne „Cienisty krok” to vanillowy Shadow Step, celowo inne). Pak `backup/ArrowTrickster_P3_build3.pak`.
- **Build 4, Teleporting Shot:** `AT_Teleporting` (nowy plik `Spell_Teleportation.txt`, 1:1 DA Door: `TeleportSelf No`, 15 m, zasięg broni; `ActionPoint:1;AT_Tricks:2`, `OncePerTurn`, cel `not Self() ... and (Enemy() or Ally())` (D6), ruch DA, efekty vanilla Dimension Door). Lista `AT Arrow Trickster L9 Teleporting Shot` (`210246c2-542f-4e4f-b259-680e0ddf9490`, `AddSpells` poz. 9, `uuid_registry.md`). Rejestr: grupa `TELEPORTING` (buduje Show), Szybkie sztuczki (4 progi + `AT_QuickTricks.Conditions`), bez Ace. Test `S.P3.TELEPORT`. Nazwa robocza PL „Strzał teleportujący”. Pak `backup/ArrowTrickster_P3_build4.pak`.
- **Build 5, Umbral Sentinel I/II:** `AT_Sentinel` / `_II` (Shout bez kosztu, `Requirements Combat`, neutralny), `AT_SENTINEL_STANCE` (`UnlockInterrupt`, znika z walką), przerwanie `AT_Interrupt_Sentinel` (nowy plik `Interrupt.txt`; `OnPostRoll`, `Nearby;Far`, bez `IsAbleToReact`, `Cost AT_Tricks:2`, `Ask;Enabled`, `EnableCondition`: wyczerpanie, `SG_Incapacitated`, progi `AT_SENTINEL_NEXT_<N>` + `HasActionResource`; `Properties`: `Counterspell()`, `UseSpell(OBSERVER_SOURCE,AT_Sentinel_Shot,…)`, znacznik `AT_SENTINEL_HIT` na atakującym), oprawa `AT_Sentinel_Shot` (ruch `Projectile_MainHandAttack`, bez `SpellProperties`, bez `IsHarmful`, rejestr `wewnetrzny`), napisy `AT_SENTINEL_TXT_2/3/4/6/10/15/SPENT` (EN „Sentinel: next N” / „Sentinel: spent”, PL „Strażnik: następne N” / „Strażnik: wyczerpany”), statusy progu `AT_SENTINEL_NEXT_3/4/6/10/15`, `AT_SENTINEL_SPENT`. Rangi: `AT_Sentinel_I` (poz. 1, oba wiersze z multiclass; zdejmowana na 6), `AT_SentinelRank_II` (poz. 6). Lua `Mechanics/Sentinel.lua` (`OWNS: Sentinel`): przełącznik postawy po rzucie, po `AT_SENTINEL_HIT` zdjęcie moich debuffów z atakującego (źródło = obserwator), licznik w walce (ModVars), nadwyżka ponad 2 (II: drugie za 4 → Lua pobiera 2), próg + napis z `STAGGER_MS`, wyczerpanie, `Tempo.CancelNext`. Komenda `at_sentinel [stance|sim|reset]`. Rejestr: pierwszy wpis w `interrupts`.
  - **S3: jedna próba** — w warunkach statów gry nie ma warunku widoczności (`CanSee` tylko w skryptach Osiris) → **wszedł fallback 18 m** (`not DistanceToEntityGreaterThan(18, context.ObserverPosition, context.Source)`, wzorzec vanilla z `context.Target`).
  - Strzał-oprawa nie jest zwykłym atakiem: `check_mod` (nie ma go w `AT_Tempo_Track.Conditions`, oprawa bez efektów), testy `S.P3.SENTINEL.NOT_BASIC`, `.SHOT_INTERNAL`, `ST.P3.SENTINEL.SHOT_NO_RESET` (Show 2 bez zmian po strzale w środku ciągu).
  - Smoke (atrapa): przełącznik on/off/on; ranga I: wyczerpanie, bez dopłaty, napis „spent”, Tempo skasowane; ranga II: próg 4 + napis „4”, drugie przechwycenie: dopłata 2 z Lua, wyczerpanie; koniec walki czyści. Pak `backup/ArrowTrickster_P3_build5.pak` (build 12:52:56, 1 940 891 B), zainstalowany.
- Kontrole przed każdym buildem 0–5: `check_mod` PASS, `gen_registry --verify` 44/0, atrapa offline (nowe przypadki PASS; 2+2 nie-PASS to znane braki atrapy w `DebuffRoll`: `Ext.Math`, `ctx:Dummies`).
- **Stop na próbę P3-A** (instrukcja: `docs/TESTY_ZBIORCZE.md`, sekcja P3-A).

## 2026-11-30: pakiet 3, build 5b (efekty DA dla Kroku w mroku i Strzału teleportującego; decyzja autora: przed P3-A)
- **Git:** stan buildów 0–5 w commicie `a0b3f40` (bez push) przed zmianą.
- **Rozpoznanie (subagent Haiku, zweryfikowane):** efekty `Target_DRC_ShadowStep` (Prepare `c51584c2…`, Cast `8dcf9b62…`, Position `ead9f36d…`) to **vanilla** (GustavX `MultiEffectInfos`, `Sorcerer_Shadow_*`). Wpis z buildu 3 („efekty DA tylko w paku DA”) był błędny dla Shadow Stepa: sprawdzałem tylko staty, nie `MultiEffectInfos`. Efekty `Teleportation_DRC_Door`: 4 `MultiEffectInfo` DA + 4 zasoby efektów DA (`.lsfx`, 0,58 MB, bez tekstur i modeli DA); reszta zależności vanilla. Jeden UUID zależności (`5874a588…`) nie jest zasobem w żadnym banku, ale występuje też w vanillowych efektach GustavX (gra go zna).
- **Build 5b (subagent Sonnet wg specyfikacji, zweryfikowany):** `AT_UmbralStep`: vanillowe Prepare/Cast/Position (bez kopiowania; II/III przez `using`). `AT_Teleporting`: kopie z nowymi UUID: MEI `AT_Mark_PrepareEffect` `2908cce7-…`, `AT_Door_CastEffect` `51159429-…`, `AT_Door_PositionEffect` `85f0abae-…`, `AT_Door_BeamEffect` `ab17058d-…` (`MultiEffectInfos/*.lsx`, węzły `EffectInfo` z nowymi UUID); zasoby `Content/[PAK]_ArrowTrickster/<uuid>.lsx` (`AT_VFX_*`, `SourceFile` → `Assets/Effects/Effects_Banks/AT_*.lsfx`, kopie binarne; brak starych UUID i „DaRCher” w środku). 8 UUID w `uuid_registry.md`. `build.ps1` sekcja 2d: `MultiEffectInfos/*.lsx` → `.lsf` w stagingu. `SpellAnimation` bez zmian.
- **`check_mod`, reguła 11:** każdy UUID w polach `*Effect` statów = `MultiEffectInfos` moda albo vanilla (cache `tools/.cache/vanilla_mei.txt`, 3976; odbudowa `--rebuild-icon-cache`); każdy `EffectResourceGuid` w MEI moda = zasób moda albo vanilla (cache `tools/.cache/vanilla_effect_ids.txt`, 14 049 ID z konwersji 220 banków efektów; brak pliku = WARN); każdy `SourceFile` banku moda istnieje. Obecny mod: 18 UUID, 0 FAIL. Testy negatywne (stary UUID DA w stacie i w MEI) = FAIL. Reguła 4 (UUID w rejestrze) pomija UUID węzłów `EffectInfo` (unikalność nadal sprawdzana).
- `check_mod` PASS, verify 44/0. Pak `backup/ArrowTrickster_P3_build5b.pak` (build 13:18:12, 2 128 794 B), zainstalowany. Do sprawdzenia w P3-A: ciemny efekt przy Kroku w mroku i Strzale teleportującym (dopisane do kroków 11 i 12 instrukcji).

## 2026-11-30: pakiet 3, build 7 (Sentinel III) i build 8 (Znikający łucznik); autor: „testy później, buduj dalej”
- **Build 7, Sentinel III (poz. 13):** `AT_Sentinel_III` (`using AT_Sentinel_II`), pasywka `AT_SentinelRank_III` (poz. 13, `UnlockSpell`; poz. 13 `PassivesRemoved: AT_SentinelRank_II`). `Sentinel.lua`: `M.COSTS[3] = {2, 3, 6, 10, 15}`, `M.UNLIMITED[3]` (bez wyczerpania, ostatni próg się powtarza: 6.+ = 15, D9), licznik `roundUses` (ModVars), `M.NewRound` na `TurnStart` postaci zeruje licznik i próg (D10), Tempo bez zmian (III nie kasuje). Przerwanie bez zmian (progi 3/6/10/15 już w `EnableCondition`). Testy `S.P3.SENTINEL3`, `ST.P3.SENTINEL3` (6 przechwyceń: koszt 2/3/6/10/15/15, dopłata z Lua 0/1/4/8/13/13). Smoke: dopłaty, napisy, brak wyczerpania, Tempo nieskasowane, nowa runda = koszt 2. Pak `backup/ArrowTrickster_P3_build7.pak` (13:37:24).
- **Build 8, Znikający łucznik (poz. 9):** pasywka `AT_VanishingArcher` (`UnlockInterrupt`, wzorzec vanilla `SharedDev Passive.txt:319`), przerwanie `AT_Interrupt_Vanish` (`Interrupt.txt`: `OnCastHit`, `Self`, warunki Hellish Rebuke + `Self(context.Target,…)` z Uncanny Dodge, `Cost ReactionActionPoint:1;AT_Tricks:1`, `Ask;Enabled`; `Properties`: znacznik `AT_VANISH_FROM` na atakującym, potem `UseSpell(OBSERVER_OBSERVER,AT_Vanish_Step,…)`), oprawa `AT_Vanish_Step` (Shout, ruch i efekty vanilla Misty Step, flaga `Invisible`, nakłada `AT_VANISHED`), niewidzialność `AT_VANISHED` (nowy plik `Status_INVISIBLE.txt`; kopia `INVISIBILITY`, znika przy rzucie bez flagi `Invisible` i z końcem walki, nie od obrażeń: D5/S11). Lua `Mechanics/Vanish.lua` (`OWNS: Vanish`): po nałożeniu `AT_VANISHED` (czyli po niewidzialności) teleport 3 m od atakującego w poziomie; `FindValidPosition(x,y,z,1.5,char,0)` (vanilla `Act1b_CRE_Brewery.txt:197`) i `TeleportToPosition(char,x,y,z,"",0,0,0,0,1)` (`:199`); brak miejsca → próby w bok (±90°, ±45°), potem bez teleportu z logiem. Komenda `at_vanish [sim]`. `check_mod`: `OWNS Vanish` (żadnego teleportu w danych). Testy `S.P3.VANISH`, `ST.P3.VANISH` (punkt docelowy); smoke: brak teleportu przed niewidzialnością, 3 m od atakującego, zapas w bok, bez znacznika nic. **VERIFY (S6):** czy SE zwraca wyjście `FindValidPosition` jako wyniki. Pak `backup/ArrowTrickster_P3_build8.pak` (13:39:46, 2 138 385 B), zainstalowany.
- `check_mod` PASS (reguła efektów: 21 UUID), verify 44/0 przed każdym buildem.
- **Build 9 (zniżka w cieniu na resztę skilli) czeka na wynik próby D4a w P3-A** (dane albo zwrot z Lua). Kod pakietu 3 poza buildem 9 skończony.

## 2026-11-30: pakiet 4, projekt wersja 1 (bez kodu)
- `docs/projekt_pakiet4.md`: Fabled Huntress, Piercing II/III, Glyph, Detonator I (+ teleport osobno). Wzorce (subagent Haiku, kluczowe sprawdzone): Piercing = vanilla `Zone_ArcaneShot_PiercingArrow` (linia) + `Zone_GustOfWind` (Siła), DA `Zone_DRC_Pierce` to nie linia; przewrócenie = `PRONE` (czas z aplikacji); Glyph = DA `Target_DRC_Glyph` (`Summon` RootTemplate `afc07a5e-…` + aura `using VOID_AURA`); sztylet = `IsWeaponOfProficiencyGroup` (wzorzec Shillelagh) z grupą `Daggers`; bez rzutu = Magic Missile (`Shared Spell_Projectile.txt:1373`, obrażenia w `SpellProperties`); próg krytyka = `ImprovedCritical`.
- Decyzje do autora: F1, P1–P4, G1–G2, D1–D2.

## 2026-11-30: pakiet 4, decyzje autora (F1, P1–P4, G1–G2, D1–D3) i zgoda na kod
- F1: Fabled Huntress −1 do progu krytyka dla każdego ataku. P1: Piercing bez rangi I. P2: wygrany rzut na Siłę = pełne obrażenia bez efektów; Moc na Piercingu pełna (koncept: zdjęte „do potwierdzenia”). P3: debuff z kontenera jak Lacerating. P4: uproszczenie dozwolone pod warunkiem utraty ruchu w następnej turze celu.
- **P4 rozstrzygnięte przed buildem 3:** „PRONE na 2 tury” nie wystarcza (vanilla `PRONE` znika przy ≥50% ruchu, `Status_KNOCKED_DOWN.txt:13`). Droga: dodatkowy `AT_PIERCE_PINNED` (`ActionResourceBlock(Movement)`, jak `AT_AIMED_ROOTED`) na 1 turę celu → cel leży całą swoją następną turę, w kolejnej wstaje za pół ruchu (pełna wersja konceptu).
- G1 (a), G2: 3 rundy, strefy się nie sumują (jeden `AT_GLYPH_MARK`). D1: Detonator II/III odłożone. D2: Detonator = moc (Force) (koncept pkt 16). **D3: Detonator bez powrotu** (teleport do celu, cios, postać zostaje). Koncept pkt 5 i projekt pkt 5, 7, 8, R6 zaktualizowane.
- Git: commit `c8b90a7` (pakiet 3: 5b, 7, 8 + projekt pakietu 4) przed kodem; od teraz commit po każdym buildzie pakietu 4.

## 2026-11-30: pakiet 4, build 1 (Fabled Huntress)
`AT_FabledHuntress` (poz. 12, `Highlighted`, `ReduceCriticalAttackThreshold(1)` bez warunku: F1; wzorzec vanilla `SharedDev Passive.txt:2496` `ImprovedCritical`). Nazwa robocza PL „Baśniowa łowczyni”, opis z oficjalnym „trafienie krytyczne”. Rejestr: pasywka. Nowy plik testów `Tests/Cases/Pakiet4.lua` (`S.P4.HUNTRESS`); atrapa static 6/6. `check_mod` PASS, verify 44/0. Pak `backup/ArrowTrickster_P4_build1.pak`.

## 2026-11-30: pakiet 4, build 2 (AT_PRONE jako mój debuff, znacznik AT_DETONABLE)
- `AT_PRONE` (nowy plik `Status_KNOCKED_DOWN.txt`, `using PRONE`; nazwa i opis = oficjalne teksty gry: EN „Prone”, PL „Powalenie”). Rejestr: `moje_debuffy.ciezkie` (`AT_PRONE`); `gen_registry`: ciężkie w `MY_DEBUFF`, ale poza `ECHO_REFRESH` (Echo odświeża tylko lekkie). Wszystkie 29 list `HasAnyStatus({'AT_BLEEDING_I',…})` w danych + `'AT_PRONE'` (Moc, zwrot Laceratinga, Ace itd. liczą powalenie jako mój debuff, checklista pkt 3); limit 4000 znaków bez przekroczeń (`check_mod`).
- `AT_DETONABLE` („Gotowy do detonacji”, ikona vanilla `Item_ARR_Arrow_Of_Detonation`, widoczny na portrecie wroga). Lua `Mechanics/Detonator.lua` (`OWNS: Detonator`): `M.Count` (rodzina lekka I/II = 1, ciężki = 1), przeliczenie po `StatusApplied`/`StatusRemoved` moich debuffów na nie-AT (z opóźnieniem 50 ms, bo II zdejmuje I), próg 2. Komenda `at_deto`. `check_mod`: `OWNS Detonator` (dane nie nakładają `AT_DETONABLE` ani `AT_DETO_DMG_*`).
- Testy `S.P4.PRONE`, `ST.P4.DETONABLE` (7 przypadków); smoke: 1 debuff bez znacznika, I+II tej samej rodziny = 1, + powalenie = znacznik, zdjęcie = bez znacznika, obce statusy ignorowane. `check_mod` PASS, verify 44/0. Pak `backup/ArrowTrickster_P4_build2.pak`.

## 2026-11-30: pakiet 4, build 3 (Piercing II/III)
- Nowy plik `Spell_Zone.txt`: `AT_Piercing_Base` (Zone, linia 1:1 vanilla `GustavX Spell_Zone.txt:1` `Zone_ArcaneShot_PiercingArrow`: `Shape Square`, `FrontOffset -2`, ruch i efekty; `Range 20`, `Base 2`; `SpellRoll "not SavingThrow(Ability.Strength,8+context.Source.ProficiencyBonus+GetModifier(context.Source.Charisma))"` — składnia z `Shared Spell_Rush.txt:219` i `Interrupt.txt:150`, VERIFY R2; `SpellFail` = zdany rzut: Moc + kość broni bez efektów, P2), kontener `AT_Piercing_II` + 6 wariantów (`SpellSuccess`: Moc → kość broni `max(1,MainRangedWeapon-DexterityModifier)` → debuff bez k20 (ma I albo II → II, inaczej I; 2 tury) → `AT_PRONE` 1 tura), kontener `AT_Piercing_III` (`Base 2.5`) + 6 wariantów (+ `AT_PIERCE_PINNED` 1 tura: `ActionResourceBlock(Movement)`, P4). `UseCosts` wpisane wprost w kontenery (lekcja z P2 8b). Ikony wariantów = ikony Laceratinga (atlas), kontener vanilla `Action_ArcaneArcher_PiercingArrow`.
- Rangi: `AT_PiercingRank_II` (poz. 8, `UnlockSpell(AT_Piercing_II)`, zdejmowana na 11), `AT_Ranks_III` + `UnlockSpell(AT_Piercing_III)`, opis rang III w wersji 3. Rejestr: grupa `PIERCING`, Szybkie sztuczki (14 nazw w 4 progach + `AT_QuickTricks`), bez Ace. Najdłuższe pole danych 3125 znaków (limit 4000).
- Nazwy robocze: „Przebijający strzał II/III: <debuff>”, „Przygwożdżony”. Linia trafia każdą istotę (jak wzorzec vanilli, także sojuszników).
- Test `S.P4.PIERCING` (szerokość, zasięg, rzut na Siłę z ST, koszt, kontener, Szybkie sztuczki, rangi, poz. 8/11); atrapa static 80 (1 SKIP: pole `Using` nieczytelne w atrapie). `check_mod` PASS, verify 57/0. Pak `backup/ArrowTrickster_P4_build3.pak`.

## 2026-11-30: pakiet 4, build 4 (Glyph)
- `AT_Glyph` (`Spell_Target.txt`; wzorzec DA `Target_DRC_Glyph`): `GROUND:Summon(<szablon>,3,Projectile_AiHelper_HungerOfHadar,,AT_Glyph_Stack,AT_GLYPH_AURA)` (3 = rundy, G2; VERIFY jednostki), akcja + 3 Tricki, `OncePerTurn`, `RequirementConditions HasStatus('AT_GLYPH_READY')`, zasięg 18, podgląd 8 m, ruch DA (vanilla). **Efekty DA Glypha są własne DA** (nie w cache vanilli) → na etap „efekty i kolory”; teraz bez efektów rzutu (widać przyzwany obiekt).
- RootTemplate `AT_Helper_Glyph` `0d795b1f-8f48-469d-bd5b-a2fe6bfb73e4` (`Public/.../RootTemplates/<uuid>.lsx`, kopia DA `afc07a5e`): rodzic vanilla `BASE_HELP_Item` `06f96d65` i model vanilla Moonbeam `be7c3454` (sprawdzone w skonwertowanych `RootTemplates/_merged` vanilli), ikona vanilla, własne uchwyty. `build.ps1` 2e: `RootTemplates/*.lsx` → `.lsf`. UUID w `uuid_registry.md`.
- Statusy: `AT_GLYPH_AURA` (`using VOID_AURA`, `AuraRadius 8`, wrogowie → `AT_GLYPH_MARK`; bez zaciemnienia i efektu Hunger of Hadar), `AT_GLYPH_MARK` („Złowieszczy urok”, jeden `StackId`: strefy się nie sumują), `AT_GLYPH_READY`.
- Lua `Mechanics/Glyph.lua` (`OWNS: Glyph`): gotowość od 2. tury postaci w walce (ModVars), zdjęcie po walce; G1: mój nowy debuff na wrogu z `AT_GLYPH_MARK` → ponowne nałożenie z czasem (tury + 1) × 6 s (`DebuffRoll.StatusTurns`), strażnik przed pętlą `StatusApplied`. Komenda `at_glyph [ready]`.
- Lista `AT Arrow Trickster L7 Glyph` `5b182e00-f4e9-42e8-8b38-eedfb845217e` (`AddSpells` poz. 7). Rejestr: grupa `GLYPH`, Szybkie sztuczki.
- **`check_mod` 11b:** `ParentTemplateId`/`VisualTemplate` szablonów moda = moda albo vanilla (cache `tools/.cache/vanilla_templates.txt`, 40 942 ID z `RootTemplates/_merged` vanilli), `Summon(<uuid>)` w statach = szablon moda albo vanilla. Testy negatywne (zły model, szablon DA w `Summon`) = FAIL; po drodze poprawiony błąd prawdziwości elementu XML w regule.
- Testy `S.P4.GLYPH`, `ST.P4.GLYPH`; smoke: tura 1 bez gotowości, tura 2 gotowy, debuff poza strefą bez zmian, w strefie 2 → 3 tury (18 s) jeden raz, obce statusy nic, koniec walki zdejmuje. `check_mod` PASS, verify 57/0. Pak `backup/ArrowTrickster_P4_build4.pak`.

## 2026-11-30: pakiet 4, build 5 (Detonator I: cios, bez teleportu)
- `AT_Detonator` (`Spell_Target.txt`): bez `SpellRoll` (zawsze trafia, bez krytyka; wzorzec braku rzutu: vanilla Magic Missile `Shared Spell_Projectile.txt:1373`), `SpellProperties` = tylko znacznik `AT_DETO_HIT` na celu; `TargetConditions HasStatus('AT_DETONABLE')`; `RequirementConditions`: brak `AT_AIMED_ROOTED` + sztylet `IsWeaponOfProficiencyGroup('Daggers', GetItemInEquipmentSlot(EquipmentSlot.MeleeMainHand))` + `RequirementEvents OnEquip;OnUnequip` (wzorzec Shillelagh, VERIFY R1); `ActionPoint:1`, 0 Trików, `OncePerTurn`, zasięg 24, ruch vanilla `Target_PiercingThrust`, flaga `Invisible`. Lista `AT Arrow Trickster L11 Detonator` `283c157c-f4aa-4dc3-bdae-2b91132a679f` (`AddSpells` poz. 11). Rejestr: grupa `DETONATOR`, `kosztuje_akcje: false` (poza Szybkimi sztuczkami, koncept pkt 6; uwaga w rejestrze).
- Statusy: `AT_DETO_HIT`, `AT_DETO_DMG_1/2/3` (`OnApplyFunctors DealDamage(2d6|4d6|6d6,Force,Magical)`, D2), `AT_DETO_MOC` (pełna Moc). Lua `Detonator.lua`: `M.PlanHit` (limit 2, +1 przy `AT_GLYPH_MARK`, G2), `M.OnHit`: obrażenia i Moc przed czyszczeniem, potem zdjęcie wszystkich moich debuffów (także ponad limit) i `AT_DETONABLE`; dziennik `deto_hit`.
- Testy `S.P4.DETO`, `ST.P4.DETO` (5 przypadków); smoke: 4 debuffy → `AT_DETO_DMG_2` + Moc, wszystkie moje zdjęte, obcy status zostaje; w glifie limit 3; znacznik od nie-AT ignorowany. `check_mod` PASS, verify 57/0. Pak `backup/ArrowTrickster_P4_build5.pak`.

## 2026-11-30: pakiet 4, build 6 (Detonator: teleport do celu, bez powrotu; D3)
- `Detonator.lua`: na `UsingSpellOnTarget` (`AT_Detonator`, strzelec AT; zdarzenie z `Core/Events.lua`, wzorzec Gustav `Act1_DEN_HarpyMeal.txt:555`) teleport strzelca 1,5 m od celu po swojej stronie (`M.Beside`), `FindValidPosition` (promień 1 m) i `TeleportToPosition` jak w `Vanish.lua` (vanilla `Act1b_CRE_Brewery.txt:197/199`); brak miejsca → obok (±90°, ±45°), potem cios bez teleportu z logiem. Bez powrotu (D3), bez licznika Umbral Step (inny spell). Dziennik `deto_teleport`.
- **VERIFY R6:** czy teleport w chwili `UsingSpellOnTarget` (przed animacją ciosu) wygląda dobrze; zapas: teleport przy `AT_DETO_HIT` (po ciosie) — jedna linia w Lua.
- Test `ST.P4.DETO_TP` (4 przypadki punktu); smoke: inny spell bez teleportu, Detonator → 18,5/0 przy celu w 20/0, strzelec nie-AT bez teleportu; regresja smoke ciosu 0 błędów. `check_mod` PASS, verify 57/0. Pak `backup/ArrowTrickster_P4_build6.pak`.
- **Kod pakietu 4 skończony** (buildy 1–6). Następny krok: wspólny test P3 + P4 (`docs/TESTY_ZBIORCZE.md`).


## 2026-11-30: test statyczny w grze (build 6 P4, przez most) i testy automatyczne P3+P4
- **Most (autor: bridge on):** `at_sync`: Karlach (13) i Duergarka (8) bez braków i nadmiarów, pule 7/7 i 6/6. `at_test static`: **PASS 623, FAIL 7, SKIP 21, N/A 8**.
  - **Błąd danych (znaleziony w grze):** `AT_Piercing_III*` `Base "2.5"` → w grze 2. Pole `Base` jest całkowite (`ConstantInt`, vanilla `Structure/Modifiers.txt:266`), szerokość 2,5 m niemożliwa. **Decyzja autora potrzebna** (szerokość III). Nowa reguła `check_mod` 11c: wartość niecałkowita w polu `ConstantInt` = FAIL (cache `tools/.cache/int_fields.txt`, 92 pola z vanilli); w całym modzie tylko te 7 wpisów. Do decyzji `check_mod` = FAIL (build wstrzymany).
  - Błąd testu `S.P3.SHADOW_DISCOUNT`: `Ext.Require` w trakcie gry (działa tylko przy ładowaniu, STAN) → wymaganie na górze pliku.
- **Testy automatyczne** `Tests/Cases/Live_P34.lua` (tier `live`, manekiny, agent przez most po zgodzie autora): `L4.GLYPH` (znacznik w strefie i brak 10 m dalej, debuff 3 tury w strefie / 2 poza, bez pętli), `L4.DETO` (1 debuff bez gotowości, 3 = gotowy, cios: spadek HP, wszystkie moje zdjęte, plan 2 / `AT_DETO_DMG_2`, teleport < 3 m od celu; powrót postaci po teście), `L4.PIERCE` (obrażenia na każdym manekinie w linii, efekty komplet albo wcale, `AT_PIERCE_PINNED` 1 tura, ranga II bez przygwożdżenia), `L4.SENTINEL` (symulacja znacznika `AT_SENTINEL_HIT`: dopłaty z Lua wg `SEN.Plan`, debuff atakującego zdjęty, wyczerpanie I/II / brak III, Tempo, nowa runda; sprzątanie stanu), `L4.VANISH` (niewidzialność, przesunięcie 2–4,5 m dalej od atakującego, strzał zdejmuje). `Detonator.lua`: tylko odczyt `M.Last()` dla testu. Nie automatyzowalne (`Osi.UseSpell` omija koszt, Cooldown i warunki; okienka i wygląd): koszty, tooltipy, blokady, Strzał teleportujący (dwa cele), prawdziwe przechwycenie.
- **Decyzja autora (2026-11-30): szerokość Przebijającego strzału 2 m dla II i III**, ranga III różni się przygwożdżeniem. Usunięte `Base "2.5"` z kontenera i 6 wariantów III (dziedziczą 2), opis III w wersji 2 (EN/PL: 2 m), koncept pkt 5 i projekt pkt 3 poprawione, test `S.P4.PIERCING.WIDTH` oczekuje 2.

## 2026-11-30: pierwszy przebieg testów live P3+P4 (build 6b, przez most, autor: bezpiecznie)
- `at_sync` czysty; `at_test static`: **PASS 630, FAIL 0** (poprawki 6b potwierdzone, w tym szerokość 2).
- `at_test live L4`: **PASS 18, FAIL 6, SKIP 1.** Działa w grze: Glif (znacznik w strefie, brak 9,9 m dalej, debuff 3 tury w strefie / 2 poza, bez pętli), Detonator: gotowość (1 debuff bez, 3 z), teleport do celu (10,5 → 1,5 m), Strażnik (dopłaty 0/1/4/8/13/13 z Lua, debuff atakującego zdjęty, brak wyczerpania i kasowania Tempa przy III, nowa runda), Znikający łucznik (niewidzialność, przesunięcie 3,0 m, dalej od atakującego 3,2 → 6,2 m, strzał zdejmuje). **S6 rozwiązane:** SE zwraca wyjście `FindValidPosition` jako wyniki.
- FAIL-e: `L4.SENTINEL.EXTRA` = format liczb w teście (0.0 vs 0). Detonator (brak obrażeń i czyszczenia) i Przebijający strzał (0 trafień): `UseSpell` kończy te rzuty później niż test czekał (4 s): `CastedSpell` Przebijającego strzału przyszło po sprzątaniu testu (przebieg osobny `L4.PIERCE`, `AT_TurnLog.json`: `abort` → `casted`). Testy czekają teraz na skutek do 15 s i zapisują czas (diag). Detonator: do sprawdzenia, czy to tylko czas, czy teleport w `UsingSpellOnTarget` przerywa cios (R6).

## 2026-11-30: pakiet 4, build 7 (Detonator jako szarża; decyzja autora)
- Autor: zamiast teleportu szarża do celu (inna animacja, „nawet lepsze”). `AT_Detonator` przeniesiony do nowego pliku `Spell_Rush.txt`: `SpellType Rush` (wzorzec vanilla `Shared Spell_Rush.txt:1` `Rush_Rush`: `HitRadius 1`, `MovementSpeed 40000`, `Requirements !Immobile`, ruch, efekty vanilla), `TargetRadius 24` (koncept; vanilla Rush 6–12 m, VERIFY R6, zapas 12), reszta bez zmian (brak `SpellRoll`, znacznik `AT_DETO_HIT`, sztylet, `AT_DETONABLE`, blokada Aimeda, `Invisible`). Opis v2 (EN/PL: szarża).
- Lua `Detonator.lua`: teleport z buildu 6 usunięty; `UsingSpellOnTarget` zapamiętuje wskazany cel, `M.IsAimed` pomija znacznik na innym celu (szarża po drodze), przeterminowany po 15 s = przyjmij.
- Testy: `S.P4.DETO_RUSH` (typ Rush, `!Immobile`, brak teleportu w Lua), `ST.P4.DETO_AIM` (4 przypadki), `L4.DETO.CHARGE` (postać < 3 m od celu po szarży); smoke: znacznik na innym celu pominięty, wskazany cel zdetonowany; regresja ciosu 0 błędów. Koncept pkt 5 i projekt pkt 5, 8, R6 zaktualizowane. `check_mod` PASS, verify 57/0. Pak `backup/ArrowTrickster_P4_build7.pak`.
- Most w tej sesji gry: `at_sync` czysty, `at_test static` PASS 630 / FAIL 0 (build 6c). Testy live nie puszczone (brak zgody „bezpiecznie” w tej sesji gry).

## 2026-11-30: pakiet 4, build 8 (Detonator: teleport + cios w jednym rzucie; szarża porzucona)
- Autor: szarża (build 7) była tylko pomysłem, nie decyzją (zrobiona 1:1 bez pytania — błąd procesu, zapisany w pamięci agenta); po omówieniu wariantów decyzja: wariant A (teleport), postać nie może być zatrzymana po drodze, teleport i cios w jednej akcji.
- Wzorzec znaleziony w vanilli: `SharedDev Spell_Target.txt:4623` `Target_ShadowStrike_Instant` (`GROUND:TeleportSource(true,true)` + cios bronią do walki wręcz w tym samym spellu). `AT_Detonator` z powrotem w `Spell_Target.txt` (plik `Spell_Rush.txt` usunięty): `SpellType Target`, `SpellProperties "GROUND:TeleportSource(true,true);ApplyStatus(AT_DETO_HIT,100,0)"`, `TargetRadius 24`, cel `Character()` z `AT_DETONABLE`, ruch, dźwięki i efekty 1:1 Shadow Strike, reszta bez zmian (brak `SpellRoll`, sztylet, blokada Aimeda, `Invisible`, `OncePerTurn`, 0 Trików). Opis v3 (EN/PL: teleport obok celu i cios). Lua bez zmian w logice (komentarze; zabezpieczenie „tylko wskazany cel” zostaje).
- Testy: `S.P4.DETO_TP` (typ Target, zasięg 24, warunek celu, brak teleportu z Lua), `L4.DETO.LANDED` (< 3 m od celu). Koncept pkt 5, projekt pkt 5, 8, R6 zaktualizowane. Zasięg 24 m (autor nie zmienił), jeden cel na randze I.

## 2026-11-30: testy w grze na buildzie 8 (przez most, autor: bezpiecznie)
- `at_sync` czysty; `at_test static`: **PASS 634, FAIL 0**.
- `at_test live L4`: **PASS 29, FAIL 1.** Potwierdzone w grze: Glif (znacznik, +1 tura w strefie, 2 poza, bez pętli); **Detonator (build 8): teleport + cios działa** (lądowanie 1,4 m od celu z 10,5 m, HP 510 → 485, wszystkie moje debuffy i „Gotowy do detonacji” zdjęte; skutek ok. 6,4 s po `UseSpell`); Przebijający strzał III (obrażenia na 5/5 manekinach w linii, efekty w komplecie, `AT_PIERCE_PINNED` 1 tura; pierwsze obrażenia po 0,8 s); Strażnik (dopłaty 0/1/4/8/13/13, debuff zdjęty, III bez wyczerpania i bez kasowania Tempa, nowa runda); Znikający łucznik (niewidzialność, 3,0 m, dalej od atakującego, strzał zdejmuje). **R6 rozwiązane** (`TeleportSource(true,true)` ląduje obok celu).
- FAIL `L4.DETO.LIMIT` = błąd testu: manekin Detonatora stał w glifie z `L4.GLYPH` (8 m), limit słusznie 3 (G2). Test liczy teraz oczekiwany limit ze znacznika glifu w chwili ciosu.

## 2026-11-30: test ręczny autora (build 8) i decyzje; poprawki F1–F5
- **Autor (dziennik, screeny, log):** działają Strzał teleportujący, Wymierzony strzał, Rozdzierająca strzała, Salwa, Echo, Szybkie sztuczki, Szybka ręka, Rozszczepiony strzał, Krok w mroku; Znikający łucznik i Strażnik zadziałały w walce (Strażnik: wcześniej brak trików na koszt). Uwagi: Strażnik jako spell nie pokazuje stanu na pasku; Detonator: najpierw dźwięk trafienia, pojawienie się przy celu z opóźnieniem (log: ok. 6 s); Przebijający strzał: rzucalny bez wyboru wariantu (kontener połączony), debuffy jak Rozdzierająca strzała (niechciane), duże opóźnienie, brak animacji strzału (łuk); Glif: na ziemi nic nie widać, opóźnienie; Salwa III nakładała debuffy na meble (log: `AT_DREQ_EMBERBANE` na przedmiotach).
- **Decyzje autora:** (1) **Glif usunięty** („do wyrzucenia”). (2) Strażnik jako pasywka-przełącznik jak Szybkie sztuczki, wyłącza się po każdej walce, koszt włączenia 0; przechwycenie od razu po zamiarze wroga (nie po jego animacji). (3) Detonator: płynnie, teleport i cios od razu po sobie. (4) Przebijający strzał: bez wyboru wariantów, losowo 1 z lekkich debuffów; bez opóźnienia; łuk (kusza zablokowana tylko, jeśli nie ma na niej animacji). (5) Wszystkie obszarówki tylko we wrogów (bez sojuszników, neutralnych i mebli), także Rozszczepiony strzał.
- **F1 (Glif usunięty):** `AT_Glyph`, `AT_GLYPH_AURA/MARK/READY`, RootTemplate `0d795b1f-…` (plik usunięty), lista `AT Arrow Trickster L7 Glyph` (UUID przekreślone w `uuid_registry.md`), `Mechanics/Glyph.lua`, komenda `at_glyph`, `OWNS Glyph`, 7 uchwytów loca, Glif z list Szybkich sztuczek (5 miejsc), rejestr; Detonator bez +1 do limitu z glifu (limit 2). Testy glifu usunięte, plan ciosu bez glifu. Na istniejącym save'ie spell `AT_Glyph` zostaje z progresji: `!at_sync apply` (autor) go zdejmie.
- **F2 (obszarówki tylko we wrogów):** Salwa (`AT_Volley_Base` i kontener `AT_Volley`, dziedziczą rangi II/III i warianty) miała warunek vanilli `(not Ally() or Item())` (neutralni i meble), wybuch Echa III `not Ally()`: wszędzie `Enemy() and not Dead()`. Skoki Rozszczepionego strzału już `Enemy()`; Przebijający strzał w F3. Test `S.P34.ENEMY_ONLY`.
- **F3 (Przebijający strzał):** kontenery i 12 wariantów usunięte (`AT_Piercing_II`, `AT_Piercing_III` to zwykłe spelle; 12 uchwytów loca usunięte, 60 wpisów `SpellId` wariantów z list Szybkich sztuczek); pola rosnącej powierzchni (`SurfaceType Sentinel`, `SurfaceGrowStep/Interval`, przyczyna opóźnienia) usunięte; cel `Enemy() and not Dead()`. `SpellSuccess`: Moc, kość broni, znacznik `AT_PIERCE_REQ`, `AT_PRONE` (III + `AT_PIERCE_PINNED`). Lua `Mechanics/Piercing.lua` (`OWNS: PiercingDebuff`): losowa rodzina lekka, I albo II (cel ma rodzinę), 2 tury. Opisy v2/v3 („losowy lekki debuff”, „przebija wrogów”). Animacja strzału (zgłoszony brak) do sprawdzenia po usunięciu opóźnienia; kusza zablokowana dopiero, gdy na niej brak animacji. Testy `S.P4.PIERCING` (przepisany), `ST.P4.PIERCE_PICK`, `L4.PIERCE` (dowolna rodzina). Koncept pkt 5, projekt P3.
- **F4 (Detonator płynnie):** `AT_Detonator` = sam teleport obok celu (`GROUND:TeleportSource(true,true)`, ruch, dźwięki i efekty Kroku w mroku: szybkie, potwierdzone przez autora), bez znacznika ciosu. Nowy `AT_Detonator_Strike` (ruch vanilla `Target_PiercingThrust`, bez kosztu, bez rzutu, znacznik `AT_DETO_HIT`, rejestr: wewnętrzny). `Detonator.lua`: po `CastedSpell` Detonatora `Osi.UseSpell(strzelec, AT_Detonator_Strike, cel)` po 50 ms; brak `AT_DETO_HIT` po 3 s → `M.OnHit` bez animacji (zapas, obrażenia nie przepadną). Testy `S.P4.DETO_TP.STRIKE*`; smoke: cios po teleporcie, jedna detonacja, zapas bez ciosu. VERIFY: czas od kliknięcia do ciosu (test live `L4.DETO` mierzy).
- **F5 (Strażnik mroku jako przełącznik):** spelle `AT_Sentinel`, `_II`, `_III` usunięte; pasywki rang `AT_Sentinel_I`, `AT_SentinelRank_II`, `AT_SentinelRank_III` = przełączniki (`IsToggled;ToggledDefaultAddToHotbar;Highlighted`, `ToggleOnFunctors` nakłada `AT_SENTINEL_STANCE`, `ToggleOffFunctors` zdejmuje, `ToggleGroup AT_Sentinel`; wzorzec [M] `AT_QuickTricks`), opisy v2 („przełącznik, wyłącza się po każdej walce, włączenie nic nie kosztuje”). Postawa bez `RemoveEvents OnCombatEnded`. `Sentinel.lua`: `M.TurnOff` (`Osi.TogglePassive` na pasywce rangi, zapas: zdjęcie statusu po 500 ms) po `LeftCombat` i po wczytaniu save'a poza walką; `M.Reset` nie zdejmuje postawy; komenda `at_sentinel stance` przełącza pasywkę. Przerwanie: `InterruptContext OnSpellCast` (od razu po zamiarze wroga, jak Counterspell) + `HasStringInSpellRoll('Attack')` zamiast `IsAttack()` (wzorzec vanilla `SharedDev Interrupt.txt:94` `Interrupt_InstinctiveCharm`). VERIFY: czy `Counterspell()` na `OnSpellCast` anuluje atak bronią (wcześniej `OnPostRoll` działało). Testy `S.P3.SENTINEL.TOGGLE*`, `.ON_CAST`, `.STANCE_NO_EVENT`; smoke: przechwycenie z postawą z przełącznika, po walce `TogglePassive` na randze III i postawa zdjęta, po wczytaniu poza walką wyłączona.

## 2026-11-30: drugi test ręczny autora (F1–F5) i poprawki G1–G4
- **Autor:** Detonator „działa super”. Przebijający strzał: nadal duże opóźnienie i brak animacji strzału → efekt i ruch z DA, „nic nie opóźniamy”; Salwa i Przebijający strzał mają znowu trafiać neutralnych (żółtych); Salwa i Rozdzierająca strzała rzucane bez wyboru wariantu strzelają zwykłym strzałem (wcześniej wybór był wymagany; diff danych od `c0666f0`: bloki kontenerów bez zmian, do wyjaśnienia w grze); Salwa ma celować w ziemię; Strażnik: animacja strzału ma być przed animacją atakującego; Znikający łucznik nie reaguje za każdym razem (dziennik: brak reakcji przy „Walnięciu” z rzutem obronnym, reakcja przy ataku bez broni).
- **G1 (Salwa):** `AT_Volley_Base` `SpellProperties "GROUND:ExecuteWeaponFunctors(MainHand)"` (jak vanilla `Target_Volley`; wcześniej puste pole najpewniej blokowało cel na ziemi, VERIFY), cele `Character() and not Self() and not Ally() and not Dead()` (wrogowie i neutralni, bez sojuszników i przedmiotów) w bazie i kontenerze. Wybuch Echa III zostaje `Enemy()`. Test `S.P34.TARGETS` (zastępuje `S.P34.ENEMY_ONLY`).
- **G2 (Przebijający strzał z efektem DA):** ruch (`SpellAnimation`), dźwięki, `FrontOffset 1`, `WeaponTypes None` i fala `ShockwaveCloud` (1 tura, bez rośnięcia) 1:1 z BG3Reference DA `Zone_DRC_Pierce`; efekty DA skopiowane z nowymi UUID (metoda 5b, skrypt): MultiEffectInfos `AT_Pierce_PrepareEffect` `cd8aef7b-…`, `AT_Pierce_CastEffect` `a59737e7-…` + 6 zasobów efektów (`AT_VFX_…_DRC.lsfx`); 2 elementy (`…Wizardsbane_Bow_FX01_01_DRC`, `…_Armor`) pominięte, bo zależą od modelu i materiałów łuku DA (`WPN_Death_Archer_Bow_String.GR2`), reszta zależności vanilla. UUID w `uuid_registry.md`. Cele `Character() and not Self() and not Ally() and not Dead()` (wrogowie i neutralni, decyzja autora). Testy `S.P4.PIERCING.TARGETS`, `.DA_FX`.
- **G3 (Strażnik: strzał przed animacją atakującego):** w `AT_Interrupt_Sentinel.Properties` `UseSpell(…AT_Sentinel_Shot…)` przed `Counterspell()` (wcześniej po). VERIFY w grze, czy kolejność skutków zmienia kolejność animacji; jeśli nie, następny krok: szybszy ruch oprawy albo sam efekt trafienia zamiast pełnego strzału.
- **G4 (Znikający łucznik na każde obrażenia od wroga):** `AT_Interrupt_Vanish` `InterruptContext OnPreDamage` (było `OnCastHit` + `IsHit()`), warunek `Self(Target) and Enemy(Source) and (HasDamageEffectFlag(DamageFlags.Hit) or HasDamageEffectFlag(DamageFlags.SavingThrow)) and not AnyEntityIsItem()` + `IsAbleToReact`; wzorce vanilla `Interrupt_GithyankiParry` (Hit) i `Interrupt_ShieldMaster` (SavingThrow). Obrażenia z trwających statusów (DoT) bez reakcji (brak flagi Hit/SavingThrow; VERIFY).

## 2026-11-30: trzeci test ręczny autora (G1–G4) i poprawki G5–G6
- **Autor:** kontenery Rozdzierającej strzały i Salwy znów wymagają wyboru wariantu (przyczyna: stary pasek); Przebijający strzał „super”; Strażnik: przełącznik działa; Echo III, brak Glifu, pasywki, tooltipy, Krok w mroku, Strzał teleportujący OK; rangi II: Krok w mroku niedostępny po Wymierzonym, Przebijający II bez Przygwożdżonego (zgodnie z planem). Błędy: Salwa nadal nie da się rzucić w ziemię; zniżka w cieniu: status jest, ale Wymierzony strzał kosztuje 2 w cieniu i poza nim. Pytanie autora: Strażnik działa tylko na sojuszników? (tak, wg konceptu „ochrona sojuszników”, warunek `not Self(context.Target,context.Observer)`; zmiana = decyzja autora).
- **G5 (Salwa w ziemię):** `TargetConditions` `AT_Volley_Base` i kontenera `AT_Volley`: `not Self() and not Ally() and not Item() and not Dead()` (było `Character() and …`: ziemia nie spełnia `Character()`, więc gra wymagała celu; vanilla `Target_Volley` ma warunek bez `Character()`, ziemia przechodzi). Meble wykluczone przez `not Item()`. Test `S.P34.TARGETS` (wymaga `not Item()`, zakazuje `Character()`).
- **G6 (zniżka w cieniu, D4a, druga próba w danych):** `AT_IN_SHADOW` `ModifyUseCosts(Replace,AT_Tricks,1,0,AT_Tricks)` zamiast `Add,AT_Tricks,-1,0` (vanilla nigdzie nie używa ujemnego `Add`; `Replace,X,n,0,X` to sprawdzony wzorzec, np. `Replace,ActionPoint,0,0,ActionPoint`). Aimed I–III kosztują 2, więc stała 1 = −1. Ryzyko S12: przy włączonych Szybkich sztuczkach dwa warianty naraz (nie wiadomo, czy się łączą). Jeśli dalej 2: zwrot z Lua wg D4. Test `S.P3.SHADOW_DISCOUNT`.
- `check_mod` PASS, verify 47/0. Build 2026-11-30 18:15:27, zainstalowany, kopia `backup/ArrowTrickster_G5G6.pak`.

## 2026-11-30: zapis decyzji autora w koncepcie i projektach (na prośbę autora)
- **Koncept v6:** Glyph usunięty w całości (pkt 1 tabela warstw, 3 koszty, 5 rangi/raz na turę/opis/limit Detonatora, 11 progresja poz. 7 i akty, 15–16, pkt 14 „Odrzucone”); Salwa: cele wrogowie i neutralni, bez sojuszników i przedmiotów, celowanie w ziemię, wybór zestawu z kontenera; wybuch Echa III tylko wrogowie; Piercing: jeden spell, losowy debuff, cele wrogowie i neutralni, szerokość 2 m dla II i III, ruch i efekt z DA, bez opóźnienia; Strażnik: strzał przed animacją atakującego, chroni tylko sojuszników; Znikający łucznik: każde obrażenia od wroga (trafienie i rzut obronny); Cienisty łucznik: ujemna dopłata nie działa w grze, druga próba `Replace` (G6). Pkt 14: szarża Detonatora, teleport z Lua w trakcie rzutu i wybór wariantu Piercingu odrzucone.
- **Projekt pakietu 4:** status v5, Glyph oznaczony jako usunięty. Zapis G5–G6: wpis sesji równoległej wyżej.


## 2026-11-30: czwarty test ręczny autora (G5–G6) i poprawki G7–G8
- **Autor:** Salwa w ziemię i zniżka na Wymierzonym działają (G5, G6 OK). Strażnik II (napisy, wyczerpanie, Tempo), Znikający łucznik przy „Walnięciu” (G4), Krok w mroku III, Strzał teleportujący: OK. Krytyk przy 19: na koniec. Błędy: (1) w cieniu z Szybkimi sztuczkami (dopłata 4, 4 triki) dało się rzucić Wymierzony (powinno 2+4−1 = 5), a Rozdzierającej nie (zniżki brak); (2) Strażnik nie odpala, gdy łucznik jest niewidzialny (Znikający łucznik); autor: „może być możliwość zrzucenia niewidzialności”; (3) strzał Strażnika nadal po animacji ataku wroga.
- **Decyzje autora:** zakres Strażnika bez zmian (tylko atak z rzutem na trafienie na sojusznika); animacja: „coś, co wygląda, jakby przerywało i wyprzedzało atak; jak nie ma, zwykły albo mocniejszy, szybszy strzał”; G7 w tym buildzie.
- **G7 (zniżka w cieniu, koncept pkt 6 „Ciemność”, zastępuje build 9 pakietu 3):** gra nie łączy dwóch wariantów kosztu na jednym spellu (`Replace` z cienia skasował dopłatę), więc warianty wykluczają się warunkiem, wszystko w danych (Lua bez zmian): `AT_QUICK_COST_<N>` = wariant `IF(AT_QUICK_ON and not AT_IN_SHADOW)` +N oraz `IF(AT_QUICK_ON and AT_IN_SHADOW)` +N−1 (próg 1: +0, `AT_Split` bazowo 0: +1, min. 1); `AT_IN_SHADOW` = `IF(not AT_QUICK_ON)` `Replace,AT_Tricks,1` dla skilli za 2 (Aimed I–III, Teleporting, Piercing II/III; za 1 i 0 bez zmian); `AT_STEP_USED_1/2` (Krok w mroku 2./3. użycie): w cieniu +1/+2 zamiast +2/+3; `AT_QuickTricks.EnabledConditions`: w cieniu wystarczy N−1 trików. Najdłuższe pole 3317 znaków. Nie objęte (do decyzji): koszty przechwyceń Strażnika i Znikającego łucznika. `check_mod`: nowa reguła wariantów progu (warunek cienia, N−1, lista). Test `S.P3.SHADOW_DISCOUNT` (+ `.QUICK_<N>`, `.STEP_1/2`). Skrypt jednorazowy (scratchpad), listy SpellId z danych.
- **G8 (Strażnik):** `AT_Interrupt_Sentinel` `InterruptFlags "InterruptWhileInvisible"` (bez flagi gra nie pyta niewidzialnego obserwatora; vanilla GustavX `Interrupt.txt:16` `Interrupt_AccursedSpecter`); strzał oprawy zdejmuje `AT_VANISHED` (`RemoveEvents OnSpellCast`, VERIFY). `AT_Sentinel_Shot`: sama faza rzutu bez przygotowania (wzorzec vanilla Shared `Target_Counterspell_Success`, `SpellAnimation` tylko slot 3 = rzut z łuku DA `Target_DRC_Overwatch_Atk`), efekty rzutu i trafienia vanilla GustavX `Spell_Target.txt:993-994` (`Target_OminousBite`, te same co w DA), dźwięki jak DA. VERIFY: czy przed animacją wroga; jeśli nie, następny krok wg autora: zwykły albo mocniejszy, szybszy strzał. Testy `S.P3.SENTINEL.INVISIBLE`, `.FAST_SHOT`.
- `check_mod` PASS, verify 47/0. Build 2026-11-30 19:48:55, zainstalowany, kopia `backup/ArrowTrickster_G7G8.pak`.

## 2026-11-30: decyzje autora po G7–G8 i poprawka G9
- **Autor:** zniżka w cieniu tylko na skille (ataki), przechwycenia Strażnika i Znikającego łucznika bez zniżki: G7 bez zmian. Okienko Strażnika ma się pojawiać zawsze (G8: także z niewidzialności). Niewidzialność Znikającego łucznika tylko na 1 turę: wróg atakuje → niewidzialność → ruch → schodzi na koniec tury tego wroga (jeśli prosto), inaczej na początku następnej tury łucznika. Krytyk przy 19: skrypt wymuszający rzut.
- **G9 (Znikający łucznik 1 tura):** `Vanish.lua` zapamiętuje atakującego z reakcji (`AT_VANISH_FROM`), `TurnEnded` atakującego zdejmuje `AT_VANISHED`; zapas: `TurnStarted` łucznika (np. po wczytaniu save'a w trakcie tury wroga; stan tylko w pamięci). Wcześniejsze zdjęcie przy strzale lub skillu bez zmian (dane). Funkcja `M.Expire`, licznik `expired`.
- **Test krytyka przy 19 (debug):** status `AT_DEBUG_ROLL19` (`MinimumRollResult(Attack,19);MinimumRollResult(RangedWeaponAttack,19)`, wzorzec vanilla `MinimumRollResult(SkillCheck,10)`; vanilla nie ma górnej granicy, więc rzut 19 albo 20), komenda `!at_roll19 on|off` (`Mechanics/DebugRoll.lua`), 2 uchwyty loca `[DEBUG]`. Do usunięcia przed wydaniem (nagłówek `AT_DEBUG.txt`). VERIFY: czy `RollType` `Attack`/`RangedWeaponAttack` działa w `MinimumRollResult` i czy krytyk liczy się z wymuszonego wyniku.
- Test `S.P3.G9`. `check_mod` PASS. Build 2026-11-30 20:03:32; pak zbudowany przy włączonej grze, instalacja po jej zamknięciu (skrypt w tle), kopia `backup/ArrowTrickster_G9.pak`.
- **Crash przy wczytywaniu save'a (build 20:03:32):** SE: Lua załadowane bez błędów, gra zamknęła się w trakcie wczytywania sesji (przed `LevelGameplayStarted`). Jedyna zmiana danych względem działającego G7–G8: status `AT_DEBUG_ROLL19` (`MinimumRollResult(Attack,19);MinimumRollResult(RangedWeaponAttack,19)`) i 2 uchwyty loca. **Decyzja autora: test rzutu usunięty w całości** (status, loca, `DebugRoll.lua`, test; dane = stan z repo). Build 2026-11-30 20:10:54 = G7–G8 + G9 (Lua), kopia `backup/ArrowTrickster_G9.pak`. Wniosek (jeśli ten build się wczyta): `MinimumRollResult` z typem rzutu ataku najpewniej wywala grę przy wczytywaniu; nie używać. Krytyk przy 19 do sprawdzenia w zwykłej grze.
- **Bisekcja crasha (autor, 2026-11-30):** crash był od G7–G8 (każde uruchomienie od 19:48; logi SE), nie od statusu rzutu. Build 20:13:09 = G6 + G8 + G9 (bez G7): **gra działa** → przyczyną G7. Hipoteza: dwa warianty `UnlockSpellVariant` tego samego spella w jednym polu `Boosts` (G7 dał je w `AT_QUICK_COST_<N>` i `AT_STEP_USED_1/2`, wykluczone tylko przez `IF`); w G6 te same spelle miały warianty w dwóch różnych statusach i gra działała.
- **G7b (decyzja autora: przywrócić G7):** wariant „w cieniu” w osobnych statusach ukrytych `AT_QUICK_SHADOW_<N>` (N−1; próg 1: dwa rozłączne warianty, skille za 1+ i `AT_Split` za 1) i `AT_STEP_SHADOW_1/2` (+1/+2), nakładanych i zdejmowanych przez status progu (`OnApplyFunctors "ApplyStatus(SELF,…,100,-1)"`, `OnRemoveFunctors "RemoveStatus(…)"`; vanilla GustavDev `Status_BOOST.txt:278`, `:1883`); `AT_STEP_USED_3` z pustymi funktorami (nie dziedziczy z `using`). Progi: jeden wariant `IF(AT_QUICK_ON and not AT_IN_SHADOW)`. `AT_IN_SHADOW` i `EnabledConditions` jak w G7. `check_mod`: reguła G7b dla progów i statusów cienia oraz **ogólna: ten sam spell w kilku `UnlockSpellVariant` jednego pola = błąd** (wykrywa stary G7). Testy `S.P3.SHADOW_DISCOUNT.*`. `check_mod` PASS, verify 47/0. Build 2026-11-30 20:17:06, kopia `backup/ArrowTrickster_G7b.pak`.

## 2026-11-30: test G7b–G9 w grze (autor + most) — pakiety 3 i 4 zamknięte
- **Build w grze 20:17:06 (G7b + G8 + G9):** wczytanie bez crasha. `at_test static` przez most: PASS 564, FAIL 5 (wszystkie przestarzałe testy: `S.QUICK.COST.*` ×4 oczekiwał starego warunku progu, `S.P34.TARGETS.GROUND` czytał nieczytelne pole funktorów zamiast SKIP); poprawione, build 2026-11-30 20:41:47 (tylko testy), kopia `backup/ArrowTrickster_G9b.pak`.
- **Zniżka w cieniu (G7b), `at_shadow on` + `at_watch` przez most:** Wymierzony III w cieniu pobrał 1 (bez cienia 2), z Szybkimi sztuczkami (dopłata 1) pobrał 2 (= 2+1−1); autor: tooltipy 1–3 OK (Strzał teleportujący, Przebijający, Krok w mroku 2./3. użycie). Obserwacja: teleport Kroku w mroku zdjął wymuszony cień, pasywka nałożyła go z powrotem po rzucie, więc drugi Krok pobrał 2 (poza cieniem w chwili płacenia; zachowanie poprawne).
- **Autor:** „wszystko inne działa”: Strażnik z niewidzialności (G8, okienko zawsze), strzał Strażnika, Znikający łucznik 1 tura (G9). **Krytyk przy 19 potwierdzony w dzienniku walki** (Fabled Huntress, `ReduceCriticalAttackThreshold(1)`; `ladder: crit -> zwrot action` przy Wymierzonym III).
- **Pakiety 3 i 4 zamknięte** (wspólny test P3 + P4 i poprawki F1–F5, G1–G9 zaliczone). Build 9 pakietu 3 zastąpiony przez G7b. Wnioski techniczne: (1) ten sam spell w dwóch `UnlockSpellVariant` jednego pola = crash przy ładowaniu (reguła `check_mod`); (2) ujemny `ModifyUseCosts(Add…)` nie działa, działa `Replace`; (3) bez `InterruptFlags InterruptWhileInvisible` gra nie pyta niewidzialnej postaci o przerwanie; (4) `MinimumRollResult` z rzutem ataku podejrzany o crash (nieużywany, niepotwierdzony, bo crash był od G7).

## 2026-11-30: pakiet 5 (poziomy 14–20 + audyt), zgoda autora 20:51
Projekt: `docs/projekt_pakiet5.md` (mechaniki, D1–D9 z polecenia, nowe D10–D16 do akceptu). Nowe narzędzie: **atrapa offline BG3SE** `tools/offline/run_tests.py` + `prelude.lua` (lupa, staty moda z `using`, świat gry w Lua; `python -P tools/offline/run_tests.py static|state [--level N]`). Baseline przed pakietem: static 597/0, state 315/2 (2 = przypadki wymagające gry: manekin, auto-ekwipunek).
- **Build 1 — Przepływ (14, D1):** pasywka `AT_Flow` (znacznik + UI, ikona Tempo, nowa loca EN/PL wg konceptu, D10), progresja 14, rejestr. `Tempo.lua`: `now.flow = U.HasPassive(char, "AT_Flow")` zamiast wyłączonego `FLOW_ENABLED` (tabela +3/+2 była gotowa; 1. tura +1, atak i Sentinel kasują bez zmian). Testy `S.P5.FLOW`, `ST.P5.FLOW.*` (nowy plik `Tests/Cases/Pakiet5.lua`). `check_mod` PASS, verify 0 różnic, offline static 601/0, state 323/2 (znane). Build 2026-11-30 21:01:24, zainstalowany (gra wyłączona), `backup/ArrowTrickster_P5_build1.pak`.
- **`L2.SPLIT.HITS` (krok 13, wykonane wcześniej, subagent Sonnet, zweryfikowane diffem):** przyczyna = test, nie mechanika (łańcuch liczy różne cele, silnik wybiera każdego wroga w 9 m; 5 przy 3 manekinach = 2 obce postacie w zasięgu). `HITS` = przedział [min(3, maks.), maks.] + unikalność, nowe `HITS_DUMMIES` (3 manekiny trafione), diagnostyka obcych celów, CARRY/HOP_DMG tylko na manekinach.
- **Build 2 — Rozpęd (16, D3):** pasywka `AT_Momentum`, progresja 16. `TurnCounter.lua`: `QUICK_COSTS_RUSH = {1,1,2,4,8}`, `QuickCost(uses, opts)`, `QuickOpts(char)` (pasywka), `OnQuickUse`/`Markers` z `opts`; `QuickTricks.lua`: `ShownCost(..., opts)`. Statusy progu bez zmian (1/2/4/8 już są). Testy `S.P5.MOMENTUM`, `ST.P5.MOMENTUM.*`. Offline static 610/0, state 335/2. Build 21:02:29, `backup/ArrowTrickster_P5_build2.pak`.
- **Build 3 — pula 8 (17, D4):** dane już miały `ActionResource(AT_Tricks,2,0)` na 17 (jak 5 i 9). Test `S.P5.POOL` (1:2, 5:4, 9:6, 17:8; multiclass 2). Build 21:02:43, `..._build3.pak`.
- **Build 4 — Długi pokaz (15, D2):** pasywka `AT_LongShow`, nowy `Mechanics/LongShow.lua` (`OWNS: LongShow`, wykrywacz w `check_mod`: dane nie nakładają lekkich debuffów na 3+ tury): po `StatusApplied` mojego lekkiego debuffa (I/II) odczyt tur (`Osi.GetStatusTurns`, R4) i ponowne nałożenie na 3 tury, gdy mniej; dłuższy czas bez zmian. `DebuffRoll.LONG_SHOW_PASSIVE` = od razu 3 tury przy rzucie k20. Symulacja w atrapie: 2→3, 5 zostaje, bez pasywki 2. Testy `S.P5.LONGSHOW`, `ST.P5.LONGSHOW.PLAN_*`. Build 21:03:52, `..._build4.pak`. Atrapa: opcja `--exec plik.lua` (symulacje).
- **Build 5 — Detonator II (15, D7):** pasywka `AT_DetonatorRank_II` (`UnlockSpellVariant(SpellId('AT_Detonator'),ModifyTargetRadius(Override,30))`, wzorce vanilla GustavDev `Status_BOOST.txt:11901`, Shared `Passive.txt:427`; VERIFY w grze: zasięg teleportu 30 m), statusy `AT_DETO_D8_1..3` (`using AT_DETO_DMG_1`, 2/4/6k8). `Detonator.lua`: `RANKS` (limit/kości), `RankOf(char)`, `PlanHit(n, moc, rank)`. Opis skilla bez zmian (D14). Testy `S.P5.DETO2`, `ST.P5.DETO.RANK2.*`. Build 21:05:03, `..._build5.pak`.
- **Build 6 — Ostatni trik (17, D5, D11):** pasywka `AT_LastTrick`, status `AT_LAST_TRICK` (`IF(<lista premii Showmana>):Advantage(AttackRoll)`, wzorzec Shared `Passive.txt:2381`; lista pilnowana przez `gen_registry --verify`). `Tempo.lua`: `M.Subscribe(fn)` — po wypłacie woła subskrybentów z `before` (Tricki przed Tempo). Nowy `Mechanics/LastTrick.lua` (`OWNS: LastTrick`, wykrywacz w `check_mod`): `before == 0` → status; zdejmuje `CastedSpell` skilla z grupą Showmana (Krok w mroku i Szybka ręka nie, D11), koniec tury, koniec walki. Symulacja w atrapie: 1. tura bez statusu, tura po 0 → status, Krok w mroku zostawia, Lacerating zdejmuje. Testy `S.P5.LASTTRICK`, `ST.P5.LASTTRICK.*`. Build 21:06:39, `..._build6.pak`.
- **Build 7 — Wielki pokaz (18, D6):** pasywka `AT_GrandShow`, status `AT_SHOW_GRAND` (`IF(<lista premii>):DamageBonus(CharismaModifier)`, wzorzec GustavDev `Passive.txt:801`; VERIFY w grze: czy wchodzi do `DealDamage` z funktorów skilla). `TurnCounter.lua`: pole `grand` (Show przed użyciem ≥ 4 = 5. i dalszy inny skill; reset z powtórką, zwykłym atakiem, końcem tury; `FIELDS`, `Undo`). `Showman.lua`: `Want(st, passive, grandPassive)`, status jak premia (do następnego `UsingSpell`). Testy `S.P5.GRAND`, `ST.P5.GRAND.*` (sekwencja `----GG`). Build 21:07:32, `..._build7.pak`.
- **Build 8 — Detonator III (19, D7, D13):** pasywka `AT_DetonatorRank_III` (zasięg 30 m jak II; poz. 19 `PassivesRemoved AT_DetonatorRank_II`, jeden wariant spella w polu), statusy `AT_DETO_D10_1..4` (2/4/6/8k10). `Detonator.lua`: ranga 3 (limit 4, `jump`), `PickJump` (czysta: najbliższy żywy wróg z ≥ 1 moim debuffem w promieniu, bez celu ciosu), `JumpRadius()` = `TargetRadius` `AT_Split_Hop` z danych (9), `Jump()` po 250 ms: `OnHit(cel, strzelec, jump=true)` (ten sam wzór, limit, Moc, czyszczenie; bez dalszego łańcucha), kandydaci z `Splitting.NearbyEnemies` (VERIFY Ext.Entity jak w diagnostyce Splittinga). Zabójstwo przeskokiem: `KilledBy` ze statusu ze źródłem = strzelec → drabinka (w turze). Symulacja w atrapie: cios 4 debuffy → `D10_4`, przeskok na wroga z debuffami (pominięty bliższy bez debuffów) → `D10_2` + Moc, debuffy zdjęte. Testy `S.P5.DETO3`, `ST.P5.DETO.JUMP.*`. Build 21:08:56, `..._build8.pak`.
- **Build 9 — +1 akcja (20, D8):** `AT_ExtraAction_20` (`using AT_ExtraAction`, ten sam `Boosts`), własna nazwa/opis (3 akcje; opis poz. 10 mówi o 2, D10). Test `S.P5.ACTION20`. Build 21:09:13, `..._build9.pak`.
- **Build 10 — Wielki finał (20, D9, D12):** spell `AT_GrandFinale` (Shout, akcja bonusowa, `OncePerCombat`, `Requirements Combat`, wzorzec `AT_Sleight`), lista `AT Arrow Trickster L20 Grand Finale` (`6f9e9817-…`, `AddSpells` poz. 20, `uuid_registry.md`), status `AT_GRAND_FINALE` (1 tura), progi `AT_QUICK_COST_0` (akcja 0, bez dopłaty) i `AT_QUICK_SHADOW_0` (w cieniu: skille za 2 → 1 przez `Replace`, reszta bez zmian; rozłączne listy, G7), `EnabledConditions` z progiem 0. Rejestr: neutralny dla Showmana. Nowy `Mechanics/GrandFinale.lua` (`OWNS: GrandFinale`): status → pole `finale` licznika tury; koniec tury zdejmuje. `TurnCounter.lua`: `QuickCost` z `finale` (użycia 1.–4. = 0, potem tabela; licznik liczy dalej), `OnUse`: powtórka w finale = bez zmian Show; pole w `FIELDS`/`ResetTurnFields`. `QuickTricks.lua`: `COST_STATUS[0]`. `check_mod`: reguły progu 0, wykrywacz OWNS; `gen_registry --verify`: lista `QUICK_COST_0`. Stare testy `S.QUICK.COST`/`TOGGLE.ENABLED` pomijają próg 0. Symulacja: próg 1 → po finale 0,0,0,0 → 8 (5. użycie z Rozpędem) → koniec tury 1. Testy `S.P5.FINALE`, `ST.P5.FINALE.*`. Build 21:12:01, `..._build10.pak`.
- **Build 11 — progresja 13–20 (pkt 11) i feat na 16 (pkt 9):** `AllowImprovement` na 16 → `true` (luka: był `false`, D16). `gen_progression_lua.py`: `ProgressionData.lua` ma pola `feat` i `boosts`. Test `S.P5.PROG` (wiersze 13–20 dokładnie wg konceptu, featy 4/8/12/16, awans do 20 przez `QoL_ProgressionSync.Expected`: komplet pasywek 13–20, bez rang zastąpionych, pula z poziomu 8). Build 21:13:05, `..._build11.pak`.
- **Build 12 — audyt 1–20 (tabela: `docs/projekt_pakiet5.md` pkt 4) + krok 14:** luka: brak biegłości w sztyletach (pkt 9: „wdrożenie razem z Detonatorem”) → `Proficiency(Daggers)` w Boosts poz. 1 (single-class; multiclass bez zmian). Nowe testy `S.P5.AUDIT` (biegłości 1/2/multiclass, pula z modów, krótki odpoczynek, Evasion) i `ST.P5.LADDER_OFF_TURN` (crit/kill/show4 po końcu tury = brak zwrotu; kontrola w turze). Symulacja w atrapie: `KilledBy` po `TurnEnded` → brak statusu drabinki, w turze → `AT_LADDER_ACTION`. **Drabinka poza turą: decyzja autora (tylko w Twojej turze), kod to już robi (`TurnCounter.Ladder` „poza tura”); pozycja usunięta z „Otwarte drobiazgi”.** Most: biała lista + `at_longshow`, `at_lasttrick`, `at_finale` (odczyt). Build 21:14:27, `..._build12.pak`. Offline: static 689/0, state 383/2 (znane), także na poz. 1/5/12/13/17.
- **Instalacja:** gra była wyłączona przez cały pakiet (most nie odpowiadał), każdy build zainstalowany. Test w grze: `docs/TESTY_ZBIORCZE.md`, sekcja „P5 test zbiorczy”.
- **Kto co zrobił:** buildy 1–12, atrapa offline, audyt — główna sesja (Opus); poprawka testu `L2.SPLIT.HITS` — subagent Sonnet, zweryfikowane diffem. Reszta zadań zaplanowanych dla Sonneta (Przepływ, Rozpęd, pula 8, Długi pokaz, +1 akcja, progresja) zrobiona w głównej sesji: drobne zmiany we wspólnych plikach (Passive.txt, loca, rejestr, TurnCounter), delegacja groziłaby konfliktami edycji.
- **Dokumentacja (na prośbę autora, 2026-11-30):** CLAUDE.md „Cel teraz” (P5 czeka na test, atrapa offline), koncept v6 „Stan warstw” (tylko kolumna stanu: warstwy 1–4 przetestowane, 13–20 i capstone zbudowane w P5). Decyzje D10–D16 do konceptu dopiero po akcepcie autora.

## 2026-11-30 — test P5 w grze i poprawki P5-F (build 2026-11-30 23:33:06)
- **Wynik testu P5 (autor + most):** działa: Przepływ (+3/+2/+1), Rozpęd (1,1,2,4,8), Długi pokaz, drabinka poza turą (bez zwrotu), Detonator III (cios + przeskok), Wielki finał (dopłaty 0,0,0,0, potem 8; koszt podstawowy zostaje), Ostatni trik (ułatwienie potwierdzone; wcześniejsze 1k20 = utrudnienie od wroga obok), Znikający łucznik, Strażnik (przechwycenia na ataki na sojuszników), krótki odpoczynek, Evasion. `at_test static` 660/0.
- **Wyjaśnione bez zmian:** Krwawa rana 4 tury = Długi pokaz 3 + Lacerating III +1 (koncept pkt 172); Echo 2 tury = znacznik `AT_ECHO_MARK`, nie lekki debuff (autor: bez zmian); Strażnik działa tylko na ataki z rzutem na sojuszników w 18 m (autor: bez zmian).
- **Poprawki (autor):** Wielki pokaz `DamageBonus(CharismaModifier,Force)` (brak typu obrażeń; wzorzec Shared Passive.txt:384); Znikający łucznik na każde obrażenia od wroga (usunięty warunek Hit/SavingThrow, zostaje `not AnyEntityIsItem()`); krótsze opisy Rozszczepiającego strzału i Szybkich sztuczek (z Rozpędem); opis Detonatora z rangami II/III (wybór agenta na prośbę autora: tekst zamiast osobnych spelli rang — bez ryzyka dla logiki Lua, list i cooldownu; podgląd obrażeń w tooltipie nadal 2k6); opis Znikającego łucznika.
- **Odłożone (autor: zostaw):** bieżąca dopłata w tooltipie Szybkich sztuczek (wymagałaby podmiany loca z Lua, VERIFY).
- **Test w grze (build 23:33:06):** `at_test static` 660/0, `at_sync` bez braków; Wielki pokaz: premia Cha (Force) widoczna na 5. skillu — OK; Znikający łucznik — autor: gotowy. **P5 zamknięty.**
- **Kto:** analiza logów i poprawki — główna sesja (Opus/Sonnet). `check_mod` PASS, offline static 689/0.

## 2026-12-01 — audyt repozytorium (dokumentacja vs dane, porządki, tooltipy w stylu vanilli)
Na polecenie autora (4 zadania). Pełny raport: `docs/AUDYT_2026-12-01.md`.
- **Porządki (pliki):** `backup/` 169 MB → 47 MB: 50 pośrednich paków po pierwszym commicie usunięte (stany odtwarzalne z gita), zostają `ArrowTrickster_G9b.pak` i `ArrowTrickster_P5_build12.pak`; wszystko sprzed gita (paki do P2 build 8, drzewa `src_*`, `pre_*`) spakowane do `backup/archiwum_przed_gitem_2026-11-26_30.zip` (729 plików, test zip OK). `tmp/`: usunięte zrzuty PNG z 26.11 i `tmp_show_loca.tsv` (`tmp/offline_out` zostaje, używa go atrapa). Usunięte `tools/__pycache__/` i pusty `_archive/L3_data_research/I1/`. `git mv`: `_staging/` → `_archive/staging_migracje/`, `raport_warstwa1_playtest.md` → `docs/`. Odwołania poprawione w `docs/STAN_PROJEKTU.md` i `tools/cut_feature.py`. Nazw plików moda nie zmieniano (zgodne z vanillą; zmiana ścieżek w `Public/`/`Mods/` bez zysku, z ryzykiem dla `build.ps1`).
- **Tooltipy:** 78 uchwytów EN+PL przepisanych na styl vanilli (krótko, `LSTag` dla statusów, akcji, rzutów, zasobów; terminy wg słowniczka: negatywny efekt, zdolność, triki). Każdy opis sprawdzony z `SpellSuccess`/`Boosts`/Lua. Poprawione błędy treści: „Power”/„Moc” → nazwa pasywki „Trickster's Edge”/„Atut sztukmistrza” (Detonator, Przebijający strzał); Znikający łucznik „trafi atakiem” → „zada obrażenia” (zgodnie z G4); PL P5 „Tricki/skill/mod Cha” → „triki/zdolność/modyfikator Charyzmy”; brak kropki w `AT_ExtraAction_20` PL; Szybkie sztuczki: wyjątek Detonatora; Showman: Krok w mroku neutralny; Echo: brak powrotu po pudle; Salwa: jeden rzut na zestaw, strzał w ziemię; status Pewny cel: blokuje Krok w mroku i Detonatora. `version` +1 w obu xml i w odwołaniach Stats. Narzędzie: `tools/tooltips_vanilla_2026-12-01.py` (jednorazowe, już zastosowane).
- **Bez buildu** (decyzja o buildzie i teście w grze: autor). `check_mod` PASS, `gen_registry --verify` 0 różnic, offline static 689/0.
- **Kto:** główna sesja (Opus), bez subagentów.
- **Uzupełnienie (porównanie z raportem drugiego agenta, `docs/Raport audytowy Arrow Trickster.md`):** opisy Znikającego łucznika (`AT_VanishingArcher`, `AT_VANISHED`) poprawione o koniec niewidzialności na koniec tury atakującego (G9; mój błąd w pierwszej wersji) i o ułatwienie do ataków; Cienisty łucznik i `AT_IN_SHADOW`: zniżka obejmuje dopłatę Szybkich sztuczek, nie dotyczy odbić Splittinga ani przechwyceń Strażnika. Wersje v3. Tezy przyjęte i odrzucone: `docs/AUDYT_2026-12-01.md` pkt 5. `check_mod` PASS, offline static 689/0.

## 2026-12-01 — ponowna analiza balansu skilli (bez zmian w danych)
Na polecenie autora: analiza na danych po pakiecie 5 i 3 pomysły do decyzji. Raport: `docs/balans_2026-12-01.md`; model: `tools/balance_model.py` (walka 4 tur, 1 cel, kalibracja zgodna z sesją 28.11; opcje `--boss`, `--deto`, `--extra`, `--skip`).
- Najważniejsze ustalenia: Przebijający III najpewniej odbiera celowi całą turę (oficjalny opis PRONE: brak akcji, wstawanie za pół ruchu; `AT_PIERCE_PINNED` blokuje ruch), wbrew konceptowi („traci tylko ruch”), VERIFY w grze; Detonator I nie jest wybierany przez model na poz. 11–15 (wypłata < strata debuffów); Toksyna bez rzutu obronnego tnie obrażenia wroga o 35–50%, także obszarowo; Rozżarzenie zdominowane przez Krwawą ranę; Sharpshooter działa na wszystkie skille AT z rzutem na trafienie (+10–17% od poz. 11, skala jak w vanilli).
- Pomysły (do decyzji): 1) Przebijający III bez utraty tury (zalecany wariant a: −50% ruchu zamiast blokady); 2) Detonator: +1 Trick za detonację (D-c1) albo zużycie pozostałych tików na randze I (D-b); 3) Toksyna: utrudnienie na ataki dopiero na poziomie II, Rozżarzenie 1k6/2k6, opcjonalnie Okulawienie I −4,5 m.
- **Kto:** główna sesja (Opus), bez subagentów.

## 2026-12-01 — porównanie z topkami BG3 i decyzje balansu (v2)
Na polecenie autora. Raporty: `docs/porownanie_topki_2026-12-01.md`, bazy: `docs/BAZY_PORÓWNAWCZE.md` (Throwzerker, Gloom Stalker/Assassin, wojownik łucznik ±Haste, mnich Otwartej Dłoni, mod Nightbringer); skrypty `tools/vanilla_top_model.py`, `tools/balance_model.py --v2`.
- **Decyzje autora (v2):** zawsze 1 akcja (bez +1 akcji na 10 i na 20), premia Show = pełna Cha (propozycja „połowa Cha” odrzucona po przeliczeniu: poz. 4–8 spadały do 53–75% topki), Moc nie rośnie po 12 (maks. 3k4; 4k4 i tak było odłożone). **W danych jeszcze nie wdrożone** (poza featem na 16).
- **Wdrożone:** feat na 16 usunięty (`Progressions.lsx` poz. 16 `AllowImprovement` → `false`), `ProgressionData.lua` przegenerowany, test `S.P5.PROG.FEATS` → „4,8,12”, koncept pkt 9 i tabela poz. 16. Powód: skok na 16 (85 → 114 w modelu) to w całości Rozpęd + feat; razem dają +1 skill w każdej turze.
- Poz. 16–20 poza tym bez zmian: przegięcie po UnlockLevelCurve jest celowe (decyzja autora).
- `check_mod` PASS, offline static 689/0. Bez buildu.
- **Kto:** główna sesja (Opus); odczyt stron WWW przez agentów web-fetch (wyniki sprawdzone, liczby topek to szacunek modelu).
- **Rozpęd — temat zamknięty (decyzja autora):** od poz. 16 każdy przyspieszony skill (użyty przez Szybkie sztuczki) zadaje −1k8 obrażeń; skill za akcję bez kary; kara nie kumuluje się między turami. Model: poz. 16 107,2 → 96,9 (skok 15 → 16 z +27% do +14%), 17–19 −6…−7%; seria 5–7 skilli w 1. turze zostaje. Do wdrożenia (Lua, `QuickTricks.lua`); Wielki finał (czy darmowe skille też z karą) otwarte. Koncept pkt Rozpęd i tabela Szybkich sztuczek zaktualizowane, kolejka w `docs/STAN_PROJEKTU.md` pkt 7.
- **Rdzeń klasy (decyzje autora 2026-12-01, do wdrożenia):** Lacerating: 1 Trick, **bez zwrotu**; Echo: powrót 50 / 75 / 100% (ranga I / II / III); Detonator: **akcja bonusowa**. Otwarte: Detonator przy detonacji od razu zadaje pozostałe tiki DoT-ów (każdy swoim typem; propozycja Claude, czeka na potwierdzenie), Splitting 1 Trick, Tempo +1 (model: bez dodatku poz. 5/9 głodują 29/56, z +1 na całej skali poz. 12/15 = 129%/167% topki), Detonator +1 Trick. Zwykły atak nie jest opcją rotacji (kasuje Tempo); w modelu kasuje teraz Tempo na następną turę. Raporty: `docs/rdzen_klasy_2026-12-01.md`, `docs/plany_klasy_2026-12-01.md`, `docs/skille_2026-12-01.md`, `docs/debuffy_2026-12-01.md`.

## 2026-12-01 — rdzeń klasy: 3 otwarte punkty rozstrzygnięte (bez zmian w danych)
Na polecenie sesji nadrzędnej; decyzje autora po przeliczeniu modelem (`tools/balance_model.py`, zestaw przyjęty: `v2`, `deto_exact`, `lac_refund_f=0`, `echo_frac` 50/75/100%, `deto_ba`, `rp=('all_flat',4.5)`; % = najlepsza topka bez Haste z `docs/BAZY_PORÓWNAWCZE.md`).
- **Splitting: koszt startowy 1 Trick** (zamiast 0). Przy Tempo +1 na 1–10: 0 Tricków = poz. 5/9/12/15 87/130/102/117%, 1 Trick = 77/102/106/102%.
- ~~**Tempo +1 tylko na poz. 4–10**~~ (zastąpione niżej, wpis „runda 2”) (od 2. tury walki; pasywka nadana na 4, zdejmowana na 11). Bez dodatku poz. 4/5/9 = 62/61/95%; z +1 = 103/77/102%. Wariant 1–10 odrzucony (poz. 3 = 175%: 21,9 vs 12,5), cała skala odrzucona (11–20 o 10–25 pkt. proc. za mocno), „wcale” odrzucone (głód 4–9).
- **Detonator zadaje od razu wszystkie pozostałe tiki Twoich DoT-ów** (każdy swoim typem obrażeń, każda ranga), potem czyści debuffy. Model: 11–13 bez różnicy (szum), 15 79→105 (134%), 17 76→122 (127%), 19 98→130 (134%), 20 118→157 (129%). Zgodne z „16–20 celowo mocne”.
- **Krzywa docelowa** (wszystkie decyzje razem, średnia z 4 tur): 1: 8,5 (108%), 3: 13,9 (111%), 4: 29,6 (103%), 5: 37,3 (77%), 6: 44,3 (92%), 8: 48,9 (88%), 9: 60,7 (102%), 10: 58,9 (93%), 11: 75,3 (109%), 12: 71,2 (98%), 13: 73,7 (95%), 14: 89,5 (115%), 15: 104,6 (134%), 16: 95,7 (123%), 17: 121,7 (127%), 19: 130,3 (134%), 20: 157,0 (129%).
- **Obserwacja (bez decyzji):** na 11–13 rytm „wielka 1. tura, potem susza” (poz. 12: tura 1 = 140, tury 3–4 = 43 z samego Aimeda; Detonator rzadko, bo brak Tricków na 2 debuffy). Tempo +1 przedłużone do 13 daje 115–132% (za mocno). Do oceny w teście w grze; Przepływ na 14 to zamyka.
- Nadal otwarte: Detonator +1 Trick za detonację (plan C), Wielki finał a kara Rozpędu, Piercing (+Dex, spowolnienie).
- Projekt pakietu: `docs/projekt_balans_v2.md` (bez kodu, czeka na zgodę autora).
- **Kto:** sesja poboczna (Opus), model uruchomiony w scratchpadzie (skrypty nie w repo).

## 2026-12-01 — rdzeń klasy, runda 2: Tempo w rangach, Detonator +1 Trick, Wielki finał, Piercing (bez zmian w danych)
Decyzje autora po drugiej turze pytań (model jak wyżej + `deto_dot`, `split_cost=1`).
- **Tempo (zastępuje „+1 na 4–10”):** poz. 1–2 bez zmian (+2 przy 0 / +1 przy 1+). **Poz. 3–9: ranga I, +3 przy 0 / +2 przy 1+.** **Poz. 10: ranga II, dodatkowy +1 zdjęty (+2 / +1), w zamian +3 m ruchu pasywnie** (wypełnia poz. 10 po zdjęciu +1 akcji). Od 14 Przepływ +3 / +2. 1. tura walki: +1 (bez zmian, założenie Claude, nie pytane).
- **Szybkie sztuczki przeniesione z poz. 3 na 4.** Model: poz. 3 = 8,5 (68% topki; jedna akcja, bez przyspieszania, Tempo +1 nie ma na co iść), poz. 4 = 29,6 (103%). Do oceny w grze: poz. 3 dostaje tylko Showmana, Szybką rękę i rangę Tempo.
- **Detonator +1 Trick za użycie** (jeden za detonację, nie za każdy debuff; potwierdzone autorowi; model `deto_flat` = +1 za użycie). Rytm poz. 12, tury 2–4: 59 / 43 / 43 → 56 / 63 / 50; średnia 12: 71 → 77 (107%), 13: 74 → 79 (102%); 15+ prawie bez zmian.
- **Wielki finał: skille przyspieszone w finale bez kary Rozpędu** (z karą: poz. 20 157 → 153, 1. tura 330 → 313).
- **Piercing: tylko + mod Dex do obrażeń** (efekty rang bez zmian: losowy lekki debuff, II powalenie, III przygwożdżenie).
- **Detonator, tiki DoT-ów — wykonalność sprawdzona:** oba klocki już działają w grze. Pozostałe tury: `Osi.GetStatusTurns` (R4 potwierdzone 2026-11-30, `DebuffRoll.lua:291`, `LongShow.lua`). Obrażenia: wzorzec `AT_DETO_DMG_*` (status z `OnApplyFunctors "DealDamage(2d6,Force,Magical)"`, `Status_BOOST.txt:1170`), czyli statusy-pomocnicy na rodzinę i liczbę kości (`DealDamage(Nk4,Slashing/Poison/Fire)`; tik I = 1k4, II = 2k4, `Status_BOOST.txt:27/39/57/70/86/98`), każda rodzina z własnym `StackId`, nakładane w `Detonator.OnHit` przed czyszczeniem (także na celu przeskoku III). VERIFY w teście: czy `GetStatusTurns` liczy także tik bieżącej rundy (przesunięcie o 1).
- Save'y: zdjęcie `AT_ExtraAction` z istniejących postaci przez `!at_sync apply` — **autor akceptuje (save'y są tylko testowe).**
- **Krzywa docelowa (komplet decyzji):** 1: 8,5 (108%), 2: 8,5 (76%), 3: 8,5 (68%), 4: 29,6 (103%), 5: 37,3 (77%), 6: 44,3 (92%), 8: 48,9 (88%), 9: 60,7 (102%), 10: 57,0 (90%), 11: 75,6 (109%), 12: 77,4 (107%), 13: 79,1 (102%), 14: 97,2 (125%), 15: 105,6 (136%), 16: 99,8 (128%), 17: 124,8 (130%), 19: 131,9 (135%), 20: 159,0 (130%).
- Projekt pakietu `docs/projekt_balans_v2.md` zaktualizowany (wersja 2). Otwartych punktów balansu v2 brak.
- **Kto:** sesja poboczna (Opus); model w scratchpadzie (kopie `balance_model.py` z opcjami `tempo_from`, `quick_from`, `gf_pen`, nie w repo).
- **Uzupełnienie (autor, 2026-12-01): Tempo odblokowane dopiero na poz. 3** (od razu ranga I: +3 / +2), poz. 1–2 bez Tempo, żeby nie było szybkiej ewolucji 1 → 3. Model (wariant B2): poz. 1 = 6,6 (84%), poz. 2 = 6,6 (59%); dalej bez zmian. Autor rozważa dodatek do early game 1–3 (bez decyzji). Przegląd klasy 1–20: `docs/przeglad_klasy_2026-12-01.md`.

## 2026-12-01 — rdzeń klasy, runda 3: przesunięcia poziomów, Detonator na 10, nerfy obrony (bez zmian w danych)
Decyzje autora po przeglądzie klasy (`docs/przeglad_klasy_2026-12-01.md`).
- **Poz. 1–3 słabe — akceptowane:** te poziomy mijają szybko, inne klasy też są wtedy skromne (łotrzyk: 1 Sneak Attack 1k6 + Expertise, 2 Cunning Action, 3 podklasa i 2k6).
- **Gra bez UnlockLevelCurve:** działa na 1–12 (`meta.lsx` zależy tylko od GustavDev/GustavX; wpisy progresji 13–20 nieużywane). Rdzeń kompletny na 12.
- **Evasion ↔ Umbral Sentinel:** Evasion na poz. 1, Sentinel na poz. 7, **od razu ranga II** (2 użycia w walce: 2 i 4 Tricki, kasuje Tempo; założenie Claude jak przy Piercingu), III na 13 bez zmian w terminie. Skutek: znika problem „Sentinel na 1–2 bez kary”.
- **Umbral Sentinel III (nerf):** koszt rośnie z każdym przechwyceniem **w walce**, nie w rundzie: 2 → 3 → 6 → 10 → 15, bez powrotu do końca walki.
- **Znikający łucznik: raz na walkę.**
- **Detonator: poz. 10 (z 11), koszt 1 Trick, bez akcji i bez akcji bonusowej, bez zwrotu** (zastępuje „akcja bonusowa” i „+1 Trick za użycie”). Raz na turę, tiki DoT-ów zostają. Rangi II/III (15/19) na razie bez zmian; **do rozważenia (autor):** jeden Detonator bez rang, od 10, z bonusami rangi III. Model: na 10 Detonator prawie nie wchodzi do rotacji (Aimed wygrywa), 11–20 = 97–124% topki.
- **Szybka ręka: poz. 4** (z 3). Rangi II/III na 6/11 bez zmian.
- **Zwykły atak: zawsze +1 Trick** (akcja zamieniona na Tricka). Przed poz. 3 bez kar (Tempo nie ma). Od 3 nadal kasuje Tempo i zeruje Show, więc zwykle jest stratą (−1…−2 Tricki netto); model chciwy wpada w tę pułapkę (poz. 9–19 spada do 56–80%), gracz racjonalny używa go tylko awaryjnie. Ryzyko UX do testu.
- **Salwa:** debuffy nie są pewne — k20 z ułatwieniem od 7 (91%), jeden rzut na cel na zestaw (potwierdzone, bez zmian).
- **Drabinka:** każde źródło raz na turę, 1. szczebel = akcja, więc maks. 1 dodatkowa akcja na turę (potwierdzone). Łuki DA (mod) nie są brane pod uwagę w balansie.
- **Otwarte:** kara za rzadkość sprzętu na postaci (Akt 3) — rekomendacja Claude: nie (kara za łup jest odczuwana jako anty-nagroda; najpierw test w grze z typowym sprzętem). Detonator jedna ranga.
- VERIFY z P5: OK według autora. Sztylet do Detonatora: obowiązkowy (bez zmian).
- **Krzywa (model, gracz bez zwykłego ataku od 3):** 1: 7,8 (100%), 2: 7,8 (71%), 3: 8,5 (68%), 4: 29,6 (103%), 5: 37,3 (77%), 6: 44,3 (92%), 8: 48,9 (88%), 9: 60,7 (102%), 10: 57,0 (90%), 11: 67,0 (97%), 12: 75,3 (104%), 13: 77,7 (100%), 14: 80,0 (103%), 15: 93,6 (120%), 16: 96,7 (124%), 17: 99,1 (103%), 19: 96,4 (99%), 20: 146,7 (120%).
- **Kto:** sesja poboczna (Opus); model w scratchpadzie (opcje `deto_from`, `deto_cost`, `deto_free`, `basic_trick`, `sleight_from`).

## 2026-12-01 — rdzeń klasy, runda 4: Detonator raz na walkę, Salwa bez ułatwienia, Piercing 2 rangi, Rozpęd technicznie (bez zmian w danych)
- **Detonator (zastępuje rangi i „raz na turę”):** poz. 10, 1 Trick, bez akcji, **raz na walkę**, **2k10 za każdy Twój debuff bez limitu** (maks. 7 grup: 6 lekkich + przewrócenie), **bez przeskoku**, + Moc + wszystkie pozostałe tiki DoT-ów, czyści debuffy. Rangi II/III (15/19) usunięte. Sufit jednego ciosu na 10: 3 debuffy ≈ 50, 5 ≈ 75, 7 ≈ 95 (topka ≈ 63 na turę). Model (1 cel, Detonator i tak ok. 1× na walkę): 10: 57,0 (90%), 11: 67,7 (98%), 12: 73,4 (101%), 15: 82,6 (106%), 19: 94,0 (96%), 20: 142,9 (117%). **Skutek: poz. 19 pusty** (do uzupełnienia, decyzja autora).
- **Salwa: rzut k20 na debuffy bez ułatwienia** (sukces od 7 = 70% zamiast 91%). Pozostałe rzuty k20 bez zmian (z ułatwieniem). Model 1 cel: bez zauważalnej zmiany.
- **Piercing: 2 rangi, wchodzi jako I** (sama numeracja): I (poz. 8) = dzisiejsza II (2 m, debuff + powalenie), II (poz. 11) = dzisiejsza III (przygwożdżenie). Dzisiejsza I znika.
- **Rozpęd technicznie:** status-kara na strzelcu na czas przyspieszonego skilla z `CharacterWeaponDamage(-1d8)` (wzorzec vanilli: Pomniejszenie, Shared `Status_BOOST.txt:4428`, `CharacterWeaponDamage(-1d4)`); odrzucone `DamageBonus(-1d8)` (wzorzec Słowa tnące, `Status_BOOST.txt:2284`), bo obniża każdy pakiet obrażeń (broń i Moc = kara 2×). VERIFY: czy skoki Splittinga łapią karę (status musi zniknąć przed skokami albo je objąć — do decyzji przy teście).
- **Tiki Detonatora: podwójne sprawdzenie tur** (decyzja autora): `Osi.GetStatusTurns` i `Ext.Entity` (`StatusManager`, `CurrentLifeTime`/`LifeTime`); przy rozbieżności log `[AT]` i mniejsza wartość.
- **Sprzęt: bez kary za rzadkość** (zamknięte).
- **Kto:** sesja poboczna (Opus); model w scratchpadzie (`deto_tuple`, `deto_combat`, `salwa_q`).
- **Poz. 19 zostaje pusty** (decyzja autora 2026-12-01). Otwartych punktów balansu v2 brak; projekt `docs/projekt_balans_v2.md` v4 czeka na zgodę na kod.
- **Model:** opcje wariantów z sesji (`tempo_from`, `quick_from`, `sleight_from`, `gf_pen`, `deto_from`, `deto_cost`, `deto_free`, `deto_tuple`, `deto_combat`, `basic_trick`, `salwa_q`) przeniesione ze scratchpadu do `tools/balance_model.py`; zestaw pakietu = `BV2` / `bv2_opts(L)`, uruchomienie `python -I tools/balance_model.py --bv2 --levels 1,5,12` (sprawdzone: 7,8 / 39,1 / 73,4 jak w projekcie).

## 2026-12-01 — pakiet „balans v2 + rdzeń” (BV2), budowa wg `docs/projekt_balans_v2.md` v4 (zgoda autora na kod)
Sesja poboczna (Opus), na polecenie sesji nadrzędnej. Baseline: `check_mod` PASS, offline static 689/0, state 383/2 (znane). Testy pakietu: nowy plik `Tests/Cases/BalansV2.lua` (`S.BV2.*`, `ST.BV2.*`). Kopie paków: `backup/ArrowTrickster_BV2_build<N>.pak`.
- **Build 1 — B4 + B9 (ekonomia rdzenia):** Lacerating I–III (6 wariantów, II/III dziedziczą `SpellSuccess`): z `SpellSuccess` usunięty `IF(<mój debuff>):RestoreResource(SELF,AT_Tricks,1,0)`; Moc i Ace bez zmian. Splitting: `AT_Split` `UseCosts`/`DualWieldingUseCosts` = `ActionPoint:1;AT_Tricks:1` (rejestr `koszt` tak samo); `AT_QUICK_SHADOW_1`: Split przeniesiony do wspólnego segmentu bez dopłaty (1 + 1 − 1 = 1; jeden wariant w polu, G7), progi 2/4/8 w cieniu i bez cienia działają bez zmian (`Add` do bazy 1). `check_mod`: reguła `SplitSurcharge` dopuszcza koszt startowy dokładnie `AT_Tricks:1` (koszt widoczny w danych, decyzja 1; dopłaty skoków nadal Lua). Testy: `S.SPLIT.COST` → 1 Trick, `S.P3.SHADOW_DISCOUNT.SHADOW_1`, live `L2.LACERATING.REFUND_PRE_DEBUFF` (koszt 1), `L2.ACE.REFUND` (netto 0), nowe `S.BV2.B4`, `S.BV2.B9`. `check_mod` PASS, offline static 713/0, state 383/2. Opisy: w buildzie loca (krok 10).
- **Build 2 — B10 + B11 (Tempo w rangach, Szybkie sztuczki na 4):** progresja: `AT_Tempo` zdjęty z poz. 1 (oba wiersze; hook `AT_Tempo_Track` zostaje na 1 dla B17), poz. 3 `AT_Tempo` + nowa `AT_Tempo_I`, poz. 10 nowa `AT_Tempo_II` (`Boosts "ActionResource(Movement,3,0)"`, `DescriptionParams "Distance(3)"`, wzorzec Shared `Passive.txt:2248` Mobile) i `PassivesRemoved AT_Tempo_I`; `AT_QuickTricks` z 3 na 4. Loca EN/PL 4 uchwyty (nazwy i opisy rang). `Tempo.lua`: `GAIN.rank1 = +3/+2`, `RANK1_PASSIVE`/`RANK2_PASSIVE`, `Gain(..., {rank1})` (Przepływ > ranga I > baza), `now.rank1 = AT_Tempo_I and not AT_Tempo_II`; 1. tura +1 i kasowanie bez zmian. Rejestr `passives`: Tempo poz. 3, Tempo_I/II, QuickTricks poz. 4. `QuickTricks.lua` nie sprawdza poziomu (bez zmian). Sync save'a: postać 1–2 z `AT_Tempo` → `!at_sync` pokaże nadmiar; na 10+ `AT_Tempo_I` zdjęty przez `PassivesRemoved` (jak rangi II). Testy `S.BV2.B10`, `ST.BV2.B10.*` (9 przypadków + Evaluate), `S.BV2.B11`. `check_mod` PASS, offline static 724/0 (poz. 1/3/4/10/20), state 393/2. Build 15:16:23.
- **Build 3 — B5 (Echo 50 / 75 / 100%):** `AT_Echo_Return` `DealDamage(MainRangedWeapon/2,…)` (było `(MainRangedWeapon/2)/2`), `AT_Echo_Return_II` `MainRangedWeapon/2+(MainRangedWeapon/2)/2` (było `/2`), wybuch III `AT_Echo_Burst` `DealDamage(MainRangedWeapon,…)` (było 75%); `TooltipDamageList` I–III tak samo. Ułamek nie jest w Lua (sprawdzone: brak w `Mechanics/`). `check_mod`: reguła „Echo I 25%” → 50/75/100%. Test `S.BV2.B5`. `check_mod` PASS, offline static 728/0.
- **Build 4 — B6 (Detonator: poz. 10, 1 Trick bez akcji, raz na walkę, 2k10 bez limitu, bez rang i przeskoku):** `AT_Detonator`: `UseCosts "AT_Tricks:1"` (bez `ActionPoint`), `Cooldown "OncePerCombat"` (wzorzec `AT_GrandFinale`), `TargetRadius 30` (**wybór przy buildzie, do potwierdzenia przez autora**: dawny bonus rang II/III wprost w spellu; alternatywa 24 m), `DescriptionParams`/`TooltipDamageList` 2k10. Lista `283c157c-…` z poz. 11 na 10 (nazwa „L10”, `uuid_registry.md`). Poz. 15 bez `AT_DetonatorRank_II`, **poz. 19 pusty**. `AT_DetonatorRank_II/III` → puste wpisy DEPRECATED (`check_mod.DEPRECATED_STUBS`; zostają dla save'a, zdjęcie `!at_sync apply`), opisy rang usunięte z loca. Statusy: `AT_DETO_D10_5..7` (10/12/14k10), usunięte `AT_DETO_DMG_2/3`, `AT_DETO_D8_1..3` (chwilowe, nie w save; `AT_DETO_DMG_1` zostaje jako baza `using`). `Detonator.lua`: `M.DMG` = D10_1..7, `PlanHit(n, moc)` bez limitu (`over` + log, gdy grup więcej niż statusów), usunięte `RANKS`, `RankOf`, `PickJump`, `JumpRadius`, `Jump` i zależność od `Splitting.lua`. Rejestr: koszt, poz. 10, `OncePerCombat`; pasywki rang usunięte. Detonator już był poza Szybkimi sztuczkami (`kosztuje_akcje: false`); Tarcza liczy każdy wydany Trick (bez zmian), cień nie zniża kosztu 1. Opis Detonatora EN/PL (v6). Testy: `S.P4.DETO*`/`ST.P4.DETO` (koszt, cooldown, 30 m, poz. 10, plan bez limitu), P5 DETO2/DETO3/JUMP usunięte, `S.P5.PROG` 15/19, live `L4.DETO.LIMIT` (3 → 6k10), nowe `S.BV2.B6`, `ST.BV2.B6`. `check_mod` PASS, `gen_registry --verify` 0 różnic, offline static 725/0, state 388/2.
- **Build 5 — B7 (Detonator: od razu wszystkie pozostałe tiki moich DoT-ów):** 24 statusy `AT_DETO_TICK_<BLEED|POISON|BURN>_<1..8>` (`using AT_DETO_DMG_1`, czas 0, flagi pomocnicze, `OnApplyFunctors "DealDamage(Nd4,<Slashing|Poison|Fire>)"`, `StackId` osobny na rodzinę; nazwa Detonator z `using`, bez nowej loca). `Detonator.lua`: `M.DOTS` (status → rodzina, kości tiku 1/2, typ), `PlanTicks` (kości × tury, przycięcie do 8 + log), `PickTurns(osi, ent)` (rozbieżność → `[AT]` WARN i mniejsza; −1/brak = pominięte), `EntityTurns` (`StatusManager.Statuses[i].CurrentLifeTime`, sekundy gdy `LifeTime` wielokrotnością 6, inaczej tury; `-- VERIFY:`), `TICK_OFFSET = 0` (`-- VERIFY:` przesunięcie o 1 w teście w grze). `OnHit`: po obrażeniach i Mocy, przed czyszczeniem, tiki tylko moich DoT-ów; `Last().ticks/tickDiag`, log `[AT] detonator: tury DoT-ow: … osi=… ent=…`, dziennik `deto_hit` z `ticks`. `check_mod` OWNS `Detonator`: dane nie nakładają `AT_DETO_TICK`. Symulacja w atrapie (`--exec`, poz. 12): Krwawienie II (2 tury) + Trucizna I (3) + Okulawienie I → `D10_3` + Moc + `TICK_BLEED_4` + `TICK_POISON_3`, wszystkie 3 debuffy zdjęte. Opis Detonatora EN/PL (v7: zdanie o tikach). Testy `S.BV2.B7` (TickFunctors DoT-ów = `M.DOTS`, 24 statusy), `ST.BV2.B7` (6 przypadków tur, plan). `check_mod` PASS, offline static 758/0, state 395/2.
- **Build 6 — B1 + B2 (zawsze 1 akcja, Moc maks. 3k4):** poz. 10 bez `AT_ExtraAction`, poz. 20 bez `AT_ExtraAction_20` (poz. 20 = sam Wielki finał). Oba wpisy → puste DEPRECATED (`DisplayName` + `IsHidden`, bez `Boosts`; `using` zdjęte; `check_mod.DEPRECATED_STUBS`), opisy usunięte z loca, rejestr `passives` bez nich. Drabinka (`Ladder.lua`) nie liczy akcji (sprawdzone, bez zmian). `LevelMapValues.lsx`: `AT_Moc` 13–20 = 3d4, `AT_MocHalf` 13–20 = 1d4; reguła `check_mod` „liczby konceptu” i testy `S.V6.MOC_L17`/`MOC_HALF_L13` zaktualizowane; opis Mocy bierze kość z LevelMapy (bez zmian loca). Testy: P5 `ACTION20` usunięty, `S.P5.PROG.20` bez +1 akcji, `LEVEL20` (ExtraAction = nadmiar), nowe `S.BV2.B1`, `S.BV2.B2` (LevelMap w atrapie nieczytelny = SKIP, w grze PASS/FAIL). `!at_sync` suchy przebieg: gra wyłączona, do testu w grze (oczekiwany nadmiar `AT_ExtraAction`, na 15+/19+ `AT_DetonatorRank_*`, na 1–2 `AT_Tempo`). `check_mod` PASS, verify 0, offline static 756/0 (SKIP 15), state 395/2. Build 15:24:21.
- **Build 7 — B3 (Rozpęd: przyspieszony skill −1k8, bez kary w Wielkim finale):** nowy status `AT_MOMENTUM_PEN` (`Boosts "CharacterWeaponDamage(-1d8)"`, wzorzec vanilla REDUCE Shared `Status_BOOST.txt:4428`; nazwa = uchwyt Rozpędu, nowy opis EN/PL). `QuickTricks.lua` (`OWNS: QuickTricks`): przy `AT_QUICK_EV` (OnCast przyspieszonego skilla), gdy `PenaltyFor(AT_Momentum, finale)` → `ApplyStatus(PEN,-1)`; zdejmowanie: `UsingSpell` bez `AT_QUICK_ON` (skill za akcję, zwykły atak, Detonator), `TurnEnded`, `LeftCombat`, przyspieszony skill w finale; jeden status (Overwrite) = bez kumulacji; dziennik `momentum_pen_on/off`. Kara trwa od rzutu przyspieszonego skilla do następnego rzutu bez przełącznika (nie zdejmuje jej `CastedSpell`, żeby pocisk w locie miał karę) — **VERIFY w grze:** status przed trafieniem; skoki Splittinga (obrażenia z Lua po łańcuchu, status nadal na strzelcu → prawdopodobnie z karą; do oceny autora). `GrandFinale.lua` bez zmian (pole `finale` licznika). `check_mod` OWNS `QuickTricks`: dane nie nakładają `AT_MOMENTUM_PEN`, hak nadal tylko `AT_QUICK_EV`. Opis Rozpędu EN/PL v3. Symulacja (`--exec`, poz. 16): przyspieszony → kara; po `CastedSpell` zostaje; skill za akcję → zdjęta; drugi przyspieszony → kara; koniec tury → zdjęta; w finale → brak. Testy `S.BV2.B3`, `ST.BV2.B3`. `check_mod` PASS, offline static 759/0, state 399/2.
- **Build 8 — B12 + B18 (Piercing + Dex i 2 rangi; Salwa bez ułatwienia):** Piercing: `max(1,MainRangedWeapon-DexterityModifier)` → `MainRangedWeapon` (jak Lacerating; kość broni + mod Zr) w `AT_Piercing_Base` `SpellFail`/`TooltipDamageList` i `AT_Piercing_II/III` `SpellSuccess`. Rangi: **ID bez zmian** (tańsza opcja z projektu, bez ruszania save'a i list), nazwy w loca: `AT_Piercing_II` = „Piercing Shot I / Przebijający strzał I” (poz. 8), `AT_Piercing_III` = „… II” (poz. 11); opisy obu („plus twój modyfikator Zręczności”) i opis `AT_Ranks_III` („Przebijający strzał osiąga rangę II”) EN/PL. `DebuffRoll.lua` (`OWNS: DebuffRoll`): `M.NO_ADVANTAGE` = zadania Salwy (`AT_DREQ_BLOODMIST`, `ROT`, `EMBERBANE`) → `RollAndApply(..., {advantage = false})` → `Decide` → `Roll` (jeden k20, sukces od 7 = 70%); Lacerating i reszta z ułatwieniem. Opisy Salwy I–III EN/PL („jeden rzut k20 bez ułatwienia”, v3). Testy `S.BV2.B12`, `ST.BV2.B18` (zestaw, 1 kość vs 2, odsetek 10 000 rzutów ≈ 70%). `check_mod` PASS, offline static 765/0, state 406/2.
- **Build 9 — B13 + B16 (poziomy), B14 + B15 (nerfy obrony), B17 (zwykły atak +1 Trick):** progresja: poz. 1 (oba wiersze) `-AT_Sentinel_I +AT_Evasion`; poz. 6 bez `AT_SentinelRank_II` i bez zdjęcia `AT_Sentinel_I`; poz. 7 `-AT_Evasion +AT_SentinelRank_II` (od razu ranga II: 2 użycia, 2 i 4 Tricki, kasuje Tempo — bez zmian w `Sentinel.lua`, ranga z pasywek); `AT_Sleight_I` z 3 na 4 (zdejmowana na 6 bez zmian). `AT_Sentinel_I` zostaje jako wpis (save; poza progresją i rejestrem; `!at_sync apply` zdejmuje). **B14** `Sentinel.lua`: `M.PER_ROUND = false` — ranga III liczy przechwycenia w walce (`uses`), `NewRound` nie zeruje progu; koszt 2 → 3 → 6 → 10 → 15 → 15 do końca walki (reset jak dotąd po walce). **B15** `AT_Interrupt_Vanish`: `Cooldown "OncePerCombat"` (wzorzec SharedDev `Interrupt.txt:1230`), `Vanish.lua` bez zmian (nie liczy użyć). **B17** `Tempo.lua` (`OWNS: Tempo`): `CastedSpell` spella z `R.lists.TEMPO` → +1 Trick (do maks. puli) w walce, raz na rundę walki (klucz rundy w ModVars `Tempo_basicKey_<uuid>`), także przy pudle, od poz. 1 (pasywka `AT_Tempo_Track`, teraz widoczna: „Trik z ataku”, ikona `Projectile_MainHandAttack`, opis EN/PL mówi wprost, że od 3 atak kasuje Tempo i zeruje pokaz); poza walką bez zwrotu; postać bez Tempo (1–2) czyści znacznik ataku na początku tury. Założenia (projekt): zwrot przy pudle tak, dodatkowy atak w tej samej rundzie bez drugiego zwrotu. **VERIFY w grze:** `CastedSpell` zwykłego ataku raz na atak (pudło, atak okazyjny). Loca: Sentinel III („w tej samej walce … aż do końca walki”), Znikający łucznik (przerwanie i pasywka: „Raz na walkę”), Trik z ataku (nazwa + opis). Rejestr: poziomy Evasion 1, Sentinel II/strzał/przerwanie 7, Szybka ręka 4, `AT_Sentinel_I` usunięta. Testy: `S.P3.PROG7`, `S.P3.SENTINEL.PROG`, `S.P5.AUDIT.EVASION_L1`, live `L4.SENTINEL` (min. poziom, próg zostaje w nowej rundzie), nowe `S.BV2.B13` (z B16), `ST.BV2.B14`, `S.BV2.B15`, `S.BV2.B17`, `ST.BV2.B17`. Symulacja B17 (`--exec`, poz. 1): poza walką 0 → 0; runda 1: +1, drugi atak bez; runda 2: +1; skill bez zmian. `check_mod` PASS, verify 0, offline static 773/0 (poz. 1/7/13/20), state 414/2.
- **Build 10 — loca opisów i domknięcie pakietu:** opisy Laceratinga (kontenery I–III i 6 wariantów: usunięty akapit o zwrocie Tricka) i Echa I–III (powrót 50/75/100%, 6 uchwytów), wersje uchwytów podbite w EN/PL i statach — **subagent Sonnet, zweryfikowane** (grep tekstów i wersji, `check_mod` PASS). Opis Splittinga nie podaje kosztu startu (koszt widać na pasku) — bez zmian. Pozostałe opisy zmieniono w buildach 2–9 (Tempo I/II, Detonator v7, Rozpęd v3 + status kary, Piercing I/II, Ranks III, Salwa I–III, Sentinel III, Znikający łucznik, Trik z ataku). Sekcja **BV2** w `docs/TESTY_ZBIORCZE.md`. Model: `python -I tools/balance_model.py --bv2` → 1: 7,8; 3: 8,5; 4: 29,0; 5: 39,1; 9: 60,7; 10: 57,0; 12: 73,4; 16: 91,7; 20: 142,9 (zgodne z projektem v4 w granicach szumu). Końcowo: `check_mod` PASS, `gen_registry --verify` 0 różnic, offline static 773/0 (SKIP 15: LevelMapy nieczytelne w atrapie), state 414/2 (znane). Build 15:33:29, zainstalowany (gra wyłączona), `backup/ArrowTrickster_BV2_build10.pak`. **Niezacommitowane** (commit na polecenie autora). Bez testu w grze.
- **Do potwierdzenia przez autora (wybory przy buildzie, nie decyzje projektowe):** (1) zasięg Detonatora 30 m (bonus dawnych rang II/III wprost w spellu) zamiast 24 m; (2) Piercing: rangi tylko przez nazwy w loca (ID `AT_Piercing_II/III`, `AT_PiercingRank_II` bez zmian); (3) kara Rozpędu trwa od rzutu przyspieszonego skilla do następnego rzutu bez przełącznika / końca tury (pocisk w locie ma karę; skoki Splittinga prawdopodobnie też); (4) zwykły atak +1 Trick: raz na rundę walki, także przy pudle, tylko w walce; (5) `AT_Tempo_Track` widoczny jako „Trik z ataku” (UI dla B17 od poz. 1).
- **Decyzje autora po buildzie 10 (2026-12-01, przekazane przez sesję nadrzędną; słowa autora: „1. zmieńmy zasięg na mniejszy 12m 2. nie przejmuj się save'ami, nie idziemy w półśrodki 3. skoki też mogą ją łapać 4. przy trafieniu. 5. ok”) — wprowadzone, BEZ buildu (autor testuje build 10 w grze; `build.ps1` dopiero po zamknięciu gry):**
  1. **Detonator 12 m:** `AT_Detonator.TargetRadius 12` (było 30 w buildzie 10, 24 przed BV2); testy `S.P4.DETO.RANGE`, `S.P4.DETO_TP.RANGE`.
  2. **Piercing — pełna zmiana ID, bez zostawiania starych:** `AT_PiercingRank_II` → `AT_PiercingRank_I` (poz. 8, zdejmowana na 11), spelle `AT_Piercing_II` → `AT_Piercing_I`, `AT_Piercing_III` → `AT_Piercing_II` (ranga II nadal przez `AT_Ranks_III` na 11; `using`, listy SpellId: Ace, Szybkie sztuczki, cień, Ostatni trik, Wielki pokaz, drabinka), `Piercing.lua`, rejestr (`ranga` 1/2, `zastepuje`), testy (P3/P4/live/BV2). Zamiana tokenów z granicą słowa w kolejności II→I, potem III→II. Stary save: `!at_sync` pokaże nadmiar `AT_PiercingRank_II`/spelli o starych ID → `!at_sync apply`.
  3. **Rozpęd:** skoki Splittinga mogą łapać karę — bez zmian w kodzie.
  4. **Zwykły atak +1 Trick tylko przy trafieniu:** hak `AT_Tempo_Track` (OnAttack) dostał drugi funktor `IF(not (IsMiss() or IsCriticalMiss())):ApplyStatus(SELF,AT_BASIC_HIT,100,0)` (wzorzec `AT_Ace` StatsFunctors), nowy status-znacznik `AT_BASIC_HIT` (czas 0, flagi pomocnicze); `Tempo.lua`: zwrot po `StatusApplied AT_BASIC_HIT` zamiast `CastedSpell` (raz na rundę walki, tylko w walce; kasowanie Tempo przez atak — także pudło — bez zmian). `check_mod` (`_tempo_logic_in_data`): hak może mieć tylko znacznik ataku i znacznik trafienia. Opis „Trik z ataku” EN/PL v2. Symulacja (`--exec`, poz. 1): poza walką 0; runda 1 trafienie +1, drugie bez; runda 2 +1.
  5. **„Trik z ataku” widoczny od 1:** OK, bez zmian.
  `check_mod` PASS, `gen_registry --verify` 0 różnic, offline static 774/0 (poz. 1/8/11/20), state 414/2. Sekcja BV2 w `TESTY_ZBIORCZE.md` i STAN zaktualizowane. **Następny krok: build 11 po zamknięciu gry.** Kto: sesja poboczna (Opus).
- **Build 11 (2026-12-01 16:25:19, zainstalowany przy zamkniętej grze, `backup/ArrowTrickster_BV2_build11.pak`) — decyzje autora po przejściu panelu awansu 1–20 na buildzie 10 (przekazane przez sesję nadrzędną) + poprawki panelu:**
  - **A. Detonator: 3 Tricki** (`UseCosts "AT_Tricks:3"`, rejestr, testy `S.P4.DETO.COST`, `S.BV2.B6.COST`); reszta bez zmian (poz. 10, raz na walkę, bez akcji, 2k10 bez limitu, 12 m). **Pytanie do autora:** Cienisty łucznik (−1 w cieniu) dotąd Detonatora nie zniżał (koszt 1); przy koszcie 3 — zniżać do 2 w cieniu? Teraz: bez zniżki.
  - **B. Strażnik mroku: 2 rangi, pełna zmiana ID** („usuwamy poziom 1, i poziom 2 staje się 1 poziomem, a 3 poziomem 2”): `AT_Sentinel_I` usunięty całkiem (wpis + 2 uchwyty loca), `AT_SentinelRank_II` → `AT_SentinelRank_I` (poz. 7), `AT_SentinelRank_III` → `AT_SentinelRank_II` (poz. 13, zdejmuje I); `Sentinel.lua`: `COSTS = {[1] = {2, 4}, [2] = {2, 3, 6, 10, 15}}`, `UNLIMITED[2]`, `cancelTempo = rank < 2`, `RANK1`/`RANK2`; nazwy „Strażnik mroku I/II”; rejestr, testy P3/P5/BV2/live (numeracja 1/2). Zasada autora: co wchodzi pierwszy raz, wchodzi jako ranga I.
  - **Panel awansu:** (1) rangi I widoczne: `AT_Lacerating_I`, `AT_Volley_I`, `AT_UmbralStep_I` (nowe uchwyty, bo nazwa/opis były wspólne ze spellem), `AT_Echo_I`, `AT_Sleight_I`, `AT_Aimed_I`, `AT_PiercingRank_I`: `IsHidden` → `Highlighted`, nazwy „X I”, opis „Zyskujesz zdolność X (ranga I). Na poz. 6 ewoluuje do rangi II, a ta wersja znika z paska” (LSTag do spella) — wzorzec vanilla `RageUnlock` / `RageFrenzyUnlock` (Shared `Passive.txt:1272`, `:1288`: widoczna pasywka z `UnlockSpell`, zamiana przez `PassivesAdded`/`PassivesRemoved`, Shared `Progressions.lsx:64-65`). (2) poz. 3: `AT_Tempo` ukryte (znacznik dla Lua i cel LSTag, opis ogólny z tabelą rang), widoczny jeden wpis `AT_Tempo_I` z pełną regułą; Tempo II z odwołaniem do Tempo. (3) opisy rang II/III: „ewoluują … wersje rangi I/II znikają z paska” + lista „X I → II” / „X II → III”, Piercing I → II. **Mechanizmu „strzałki” w progresjach vanilla nie ma** (selektory w Gustav/Shared: `AddSpells`, `SelectSpells`, `SelectPassives`, `SelectSkills(Expertise)`, `SelectAbilityBonus`, `SelectEquipment`, `ReplacePassives` = wybór zamiany, nie ulepszenie) — **ryzyko:** strzałka tylko w tekście. (5) pula trików: opisy progresji per wiersz (`ProgressionId`, wzorzec vanilla Shared `ProgressionDescriptions.lsx:1023-1024`): poz. 1 (oba wiersze) „Triki”, poz. 5/9/17 „Większa pula trików” / „Twoja maksymalna liczba trików rośnie o 2” (nowe UUID w `uuid_registry.md`); **VERIFY:** czy wpis z `ProgressionId` bez `Type` się wyświetla. Ikona wpisu z `Boosts` nie jest polem danych (vanilla też nie ma) — **ryzyko:** ikona puli może zostać ta sama. (7) ikony: Tempo II `PassiveFeature_FastMovement`, Przepływ `Action_Monk_FlurryOfBlows`, Rozpęd `…Metamagic_TwinnedSpell`, Ostatni trik `…Metamagic_HeightenedSpell`, Wielki pokaz `Action_Perform_Violin`, Mistrzostwo trików III `PassiveFeature_Generic_Magical`, Strażnik II `PassiveFeature_Sentinel_OpportunityAdvantage`, Wielki finał `Action_Perform_Drum` (był = Showman); skrypt panelu 1–20: **0 duplikatów ikon** wśród widocznych wpisów i skilli z `AddSpells`. Lista panelu: `tmp/panel_1_20.txt`.
  - `check_mod` PASS, `gen_registry --verify` 0, offline static 771/0 (poz. 1/7/13/20), state 413/2 (znane). Kto: sesja poboczna (Opus).
- **Decyzja autora (2026-12-01, „prostsze rozwiązanie wybierz”):** Cienisty łucznik **nie** obniża kosztu Detonatora (zostaje 3 Tricki także w cieniu) — wariant bez zmian w danych. Ikona wpisu puli trików: bez dalszych zmian (zostaje, co pokaże gra).

## 2026-12-01 — test BV2-N (nowa gra), panel awansu v2, build 12
Sesja poboczna (Opus) prowadząca test BV2 od nowej postaci (lista: `docs/TEST_BV2_AWANS.md`, wyniki: `docs/TESTY_ZBIORCZE.md` BV2-N).
- **Decyzje autora:** Detonator **bez akcji bonusowej** (zostaje 3 Tricki, bez akcji); ekwipunek startowy (długi łuk + sztylet zamiast 2× łuk + rapier), dodatkowy feat (wojownik 6 / łotrzyk 10 w vanilli, Shared/SharedDev `Progressions.lsx` `AllowImprovement`) i „mniej wpisów na poziom” — **na przebudowę** (lista „Do przebudowy” R1–R4). Po BV2 klasa budowana od zera (save'ów z AT brak).
- **Panel awansu v2 (wybory autora z wariantów):** (1) jedna ramka „Akcje” na poziom — panel rysuje osobną ramkę dla każdej widocznej pasywki z `UnlockSpell` (screen poz. 2: dwie ramki), więc nowe `AT_Unlock_L2` (Salwa + Krok w mroku) i `AT_Unlock_L4` (Echo + Szybka ręka), a `AT_Volley_I/UmbralStep_I/Echo_I/Sleight_I` to ukryte znaczniki rang bez Boosts; poz. 6 zdejmuje też `AT_Unlock_L2/L4`. (2) Rangi 6/11 jak w Nightbringerze (`SummonNightEyeII_NB438`: widoczna pasywka bez Boosts, opis = co nowego; `Target_SummonNightEye_NB438`: jeden spell bez cyfry): widoczne nowe `AT_Mastery_II/III` (nazwa „Mistrzostwo trików II/III”, opis = lista „skill: co nowego” z LSTag do spella rangi), `AT_Ranks_II/III` ukryte z `UnlockSpell` (Lua dalej czyta rangę z nich). **VERIFY:** ukryta pasywka z `UnlockSpell` nie rysuje ikon w panelu (wniosek z buildu 10, gdy rangi I były ukryte). (3) Nazwy skilli bez cyfr rang („w grze cyfr też nie ma być widać”): nazwy spelli rang I–III, wariantów (Lacerating, Salwa, Powrót echa) i pasywek rang I (w tym Strażnik mroku, Przebijający strzał, Tempo) bez „I/II/III”; cyfry zostają w pasywkach ulepszeń (Mistrzostwo II/III, Strażnik mroku II, Tempo II) i w poziomach debuffów (Krwawa rana II). Opisy `AT_Lacerating_I`/`AT_Aimed_I`/`AT_Unlock_*`: „wzmacnia się na 6 i 11 (Mistrzostwo trików II i III)”. Stare opisy rang II/III i rang I usunięte z loca. Pełny wzorzec Nightbringera (jeden spell na skill) = przebudowa (R2).
- **Pula trików w panelu (tabelka jak HP):** zasób przyznawany jak ki mnicha (`ActionResource(AT_Tricks,2,0)`, `ShowOnActionResourcePanel`; vanilla Shared `ActionResourceDefinitions.lsx`, `KiPoint`), więc czy panel rysuje ramkę, decyduje silnik — do sprawdzenia na poz. 5 i porównania z mnichem.
- Pliki: `Passive.txt` (4 nowe wpisy, 6 ukrytych), `Progressions.lsx` (poz. 2/4/6/11), `at_registry.json`, loca EN/PL (8 nowych uchwytów, 4 usunięte, nazwy), testy `S.P3.STEP.RANK1` (→ `AT_Unlock_L2`), nowy `S.BV2.PANEL2`. `check_mod` PASS, `gen_registry --verify` 0, offline static 792/0 (poz. 1/6/11/20), state 413/2 (znane). **Build 12** 2026-12-01 17:43:11, zainstalowany (gra wyłączona), `backup/ArrowTrickster_BV2_build12.pak`. Kopie plików sprzed zmian: `backup/pre_panel2/`. Niezacommitowane. Kto: sesja poboczna (Opus).

## 2026-12-01 — plan budowy klasy od zera (`docs/plan_od_zera.md`), decyzje autora (bez zmian w kodzie moda)
Sesja poboczna (Opus), na polecenie sesji nadrzędnej. Plan: inwentarz (przenosimy / przepisujemy / wyrzucamy, z plikami), architektura (rejestr v2 generuje listy i progresję, wzorce vanilli łotr/łowca z plikiem i linią w `UnpackedData`), pakiety P0–P6, decyzje, ryzyka. Decyzje autora:
- **D1:** nowe UUID wszędzie (mod, folder, klasa, progresje, listy, zasób); nazwa „Arrow Trickster” i prefiks `AT_` zostają.
- **D2:** **nowe repo** (prywatny GitHub). Stary folder i repo → `ArrowTrickster_old` (archiwum i źródło narzędzi), nowy folder i repo dostają nazwę `ArrowTrickster`.
- **D3:** niezacommitowane zmiany BV2 (build 12) commitowane jako stan końcowy starej klasy — na polecenie autora, przed P0.
- **D4 (R1):** ekwipunek startowy jak łowca: długi łuk + sztylet, pancerz skórzany, buty, 2 mikstury, Revivify, ubrania obozowe (wzorzec `EQP_CC_Ranger`, Shared `Equipment.txt:242`).
- **D5 (R2):** rangi **jak dziś** (osobny spell na rangę, nazwy bez cyfr, Mistrzostwo trików II/III w panelu); wzorzec „jeden spell na skill” (Nightbringer) odrzucony.
- **D6 (R3, R4):** **mniej wpisów na poziom** (projekt progresji poz. po poz. przed P1); **bez dodatkowego featu** — featy 4/8/12/16.
- **D7:** `at_sync` tylko suchy przebieg (bez automatu i `apply`).
- **D8:** „mój debuff” i Moc w Lua (warunek znika z danych; dziś 21 kopii w 14 polach).
- **D9:** biegłości: łuki, kusze, sztylety + broń prosta (bez rapiera i miecza półtoraręcznego).
- **R5:** klik w kontener tylko otwiera listę wariantów (wzorzec do znalezienia w P0).
- **R11:** wskaźnik Tempa — zostaje jak jest; autor wróci przy oprawie skilli i ikon.
- **R14:** Salwa: **koszt 2 Tricki, strefa 3 m** (z 4 m). Otwarte: strefa rangi III (dziś 6 m).
- Otwarte przy swoich pakietach: R12 (warunek Detonatora, P4), R15 parametry jednej rangi Strażnika (P3), R16 tabela Wielkiego finału (P5), R17 ruch Tempa II (P4). Błędy R6, R7, R8, R10 naprawiane w przenoszonym kodzie.
- Kod moda bez zmian, bez commitu. **Kto:** sesja poboczna (Opus), bez subagentów.

## 2026-12-01 — projekt progresji 1–20 nowej klasy (`docs/projekt_progresji.md`), decyzje autora (bez zmian w kodzie moda)
- **Scalenia:** Trik z ataku → opis zasobu Triki; As w rękawie → Atut sztukmistrza (Ace od poz. 1); Wymierzony + Rozszczepiony strzał w jednej ramce na 5 (R7).
- **Odskok zostaje na 1, Strażnik mroku na 7.**
- **Tempo II i Przepływ usunięte:** Tempo +3/+2 (1. tura +1) od 3 do 20, bez rang; bez +3 m ruchu (R17 zamknięte). Model (`balance_model.py --bv2` + `tempo_add` 10–13): 10: 57,0 → 58,7; 11: 67,7 → 71,5; 12: 73,4 → 77,4; 13: 75,8 → 79,1 (ok. 93–105% topki); od 14 bez zmian (model już liczył +3/+2). Wcześniejsza moja uwaga „115–132% na 10–13” była z modelu sprzed zmian Detonatora — nieaktualna.
- **Progresja przyjęta (wersja 1):** 1 Triki, Rozdzierająca, Atut, Odskok; 2 Tarcza, Salwa + Krok; 3 Showman, Tempo; 4 feat, Szybkie sztuczki, Echo + Szybka ręka; 5 Wymierzony + Rozszczepiony, Drabinka, pula; 6 Mistrzostwo II; 7 Cienisty łucznik, Strażnik; 8 feat, Przebijający; 9 Znikający, Teleportujący, pula; 10 Detonator; 11 Mistrzostwo III; 12 feat, Baśniowa łowczyni; 13–14 puste; 15 Długi pokaz; 16 feat; 17 Ostatni trik, pula; 18 Wielki pokaz; 19 pusty; 20 Wielki finał. Wpisy 1–12: 23 (BV2: 29).
- Do przeliczenia przy P1: Ace od poz. 1. **Kto:** sesja poboczna (Opus); model uruchomiony z repo (`tools/balance_model.py`, bez zmian w skrypcie).

## 2026-12-01 — progresja nowej klasy, wersja 2 (decyzje autora; bez przeliczania modelem na polecenie autora)
- **Szkielet na łowcy:** `ClassDescription` z tagiem klasy łowcy `37a733c1-a862-4157-b92a-9cff46232c6a` (Shared `ClassDescriptions.lsx:415`; dziś AT ma tag łotra), tożsamość łowcy w dialogach dozwolona. Klasa od początku.
- **Przesunięcia:** Tarcza ze sztuczek 2 → 3, Drabinka zwrotów 5 → 8, Strażnik mroku 7 → 10, Znikający łucznik 9 → 14.
- **Wybór na 3: Tempo albo Długi pokaz; na 11 druga opcja** (wzorzec łowcy: `SelectPassives` z tej samej listy na kolejnych poziomach, SharedDev `Progressions.lsx:1861/1871/1904/1942`).
- **Kierunek:** więcej wyborów „1 z 2–3” w progresji (miejsca do ustalenia).
- Otwarte: usunięcie Strzały echa (plusy/minusy przedstawione), osłabienie Strzału teleportującego (dziś: wróg lub sojusznik w zasięgu broni, cel do 15 m, bez rzutu obronnego, raz na turę, 2 Tricki; `Spell_Teleportation.txt:12-31`), R12 warunek Detonatora.
- Tabela v2: `docs/projekt_progresji.md`. **Kto:** sesja poboczna (Opus).

## 2026-12-01 — progresja nowej klasy, wersja 3 (decyzje autora)
- **Korekta:** szkielet klasy na **łotrze** (nie na łowcy; autor pomylił klasy): tag łotra `f8a0608b-…` (Shared `ClassDescriptions.lsx:475`), tożsamość łotra w dialogach. Ekwipunek D4 bez zmian.
- **Strzała echa usunięta z klasy** (R8 nieaktualne).
- **Salwa: strefa 3 m na wszystkich rangach.**
- **Detonator (R12):** warunek dostępności trudniejszy — decyzja; szczegóły (liczba/rodzaj debuffów) do doprecyzowania.
- Pomysły do wariantów (bez decyzji): Strzał teleportujący heal/damage/utility od poz. 1; drobny heal z wskrzeszaniem; kara za dobre wyposażenie; druga opcja wyboru na 3.
- Tabela i szczegóły: `docs/projekt_progresji.md` (wersja 3). **Kto:** sesja poboczna (Opus).
- **Uzupełnienie (decyzje autora po wariantach):** Tempo stałe na 3 (nie w wyborze). Wybór na 3: **Długi pokaz / Publiczność / Kurtyna**, na 11 jedna z pozostałych. **Strzał teleportujący (wariant A) na poz. 1 zamiast Echa:** 1 Trick, raz na walkę, przeniesienie maks. 6 m; sojusznik bez rzutu, leczenie 1k4 + Cha, podnosi powalonego (wzorzec Pomoc, Shared `Spell_Target.txt:2205`); wróg rzut na Cha, 1k4, przeniesienie przy porażce; jako 1. skill w turze wróg z utrudnieniem. **Detonator: 3 różne Twoje DoT-y na celu, zabójstwo zwraca 3 Tricki.** **Kara za sprzęt → stałe kości skilli** (własna kość + Zr zamiast `MainRangedWeapon`; wartość przy P1). Tabela v3: `docs/projekt_progresji.md`.

## 2026-12-02 — progresja nowej klasy, wersja 4 (decyzje autora)
- **Strzał teleportujący: poz. 3, zasięg celowania 9 m, przeniesienie maks. 6 m, bez rang.**
- **Dwa wybory naraz na 3** (wzorzec łowcy, Shared `Progressions.lsx:761`): **A: Tempo / Showman** (druga opcja na 9); **B: Kurtyna / Ukłon / Publiczność / Długi pokaz** (druga na 9, trzecia na 13 tylko z UnlockLevelCurve, jedna niewybrana). Ewentualny brak Tricków bez Tempa na 3–8: po przeliczeniu, np. większa pula na wczesnych poziomach (autor).
- **Stała kość skilli: 1k8 + Zr + `AT_SkillBonus` +1/+2/+3 od 5/9/12**; Salwa i Przebijający 1k6, Rozszczepiony 1k8 − 2.
- Tabela v4: `docs/projekt_progresji.md`. **Kto:** sesja poboczna (Opus).

## 2026-12-02 — krok przed P0 (na polecenie autora)
- Commit `c890ceb` (stan BV2 build 12 + plany), tag `bv2-final`, push. Repo na GitHubie przemianowane: `PiotrKarys/ArrowTrickster` → `ArrowTrickster_old` (prywatne bez zmian), `origin` w tym folderze wskazuje na `_old`.
- Nowe prywatne repo `PiotrKarys/ArrowTrickster` (commit startowy `a2878df`), lokalnie tymczasowo w `Documents\BG3Mods\ArrowTrickster_new`.
- **Do zrobienia przez autora:** zmiana nazw folderów (ten folder → `ArrowTrickster_old`, `ArrowTrickster_new` → `ArrowTrickster`) — Windows blokuje, dopóki sesje Claude/terminale mają folder otwarty; usunięcie starego paka z `Mods\` i Mod Managera po zamknięciu gry (gra była uruchomiona).
- Wybór B na 13: jedna z 2 ostatnich opcji (potwierdzone). **Kto:** sesja poboczna (Opus).

## 2026-12-02 — P0 fundament (nowe repo `PiotrKarys/ArrowTrickster`, folder `ArrowTrickster_new`)
Na polecenie autora („Tak, P0”). Główna sesja (Opus), bez subagentów.
- **Szkielet moda** `ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896`, nowe UUID: mod, zarezerwowane klasa/tabela progresji/zasób (P1), atlas ikon (`uuid_registry.md`).
- **Przeniesione 1:1** (plan pkt 1a): `Core/Log`, `Core/Util`, `Core/Events`, `Config.json`, most, `Tests/Spawn.lua`, `tools/` (bridge, modele balansu, ikony, gen_buildinfo, gen_gui_metadata, offline, se, cache vanilli), `art/`, `docs/`, `decyzje_i_zmiany.md`, koncept v6. Efekty DA (MEI, Content, lsfx) wracają razem ze swoim skillem (Przebijający, Strzał teleportujący), nie w P0 (bez nieużywanych zasobów).
- **Zmienione:** `Util.lua` bez migracji PersistentVars (save'ów brak); runner testów bez zależności od mechanik (haki `T.Hook(startCase|prepTricks|cleanup)`, `T.SetCostProbe`); most: biała lista `at_test`, `at_spawn`, `at_bridge` (reszta wraca z mechanikami); test mostu `S.BRIDGE.NO_SYNC_APPLY` działa też bez `at_sync`; `gen_progression_lua.py` bez klasy = pusta tabela; atrapa offline bierze mod i UUID z drzewa/`Constants.lua`, pasywki gospodarza z `ProgressionData`.
- **Nowe:** rejestr v2 + generator danych (`tools/stats_src` → `Public/…/Stats`, makra list, `--check`), `check_mod` v2 (ogólne reguły + D8 + `gen_registry --check`; negatywnie sprawdzone), bramka `check_mod` w `build.ps1`, `Tests/Probe.lua` (`!at_probe`), `Tests/Cases/Core.lua`, nowy `CLAUDE.md`, `docs/STAN_PROJEKTU.md`, `docs/TEST_P0.md`.
- **Próba R5:** 3 kontenery `AT_Probe_R5_A/B/C` (A jak stara klasa z `IsAttack`, B bez `IsAttack`/`WeaponTypes`, C jak vanillowy `Projectile_ChromaticOrb`). Podstawa: żaden kontener w vanilli nie ma `IsAttack` (grep `IsLinkedSpellContainer`). Wynik: test P0.
- Build 2026-12-02: `check_mod` PASS, offline static 13/0, state 1/1 (manekin tylko w grze). Zainstalowany, bez testu w grze. Niezacommitowane.
- **Test P0 w grze (2026-12-02, most):** `at_bridge status` OK, `at_test static` PASS 13 / FAIL 0 (postać bez klasy, AT poz. 0 — klasa dopiero w P1). Błąd: `at_probe` poza białą listą mostu → dopisany w `Mechanics/Bridge.lua` (wejdzie w następnym buildzie; do tego czasu `!at_probe give` ręcznie w konsoli).

## 2026-12-02 — klasa 1–20 napisana w całości (P1–P5 naraz, bez testu w grze)
Na polecenie autora (przez sesję nadrzędną): cała klasa wg `docs/plan_od_zera.md` i `docs/projekt_progresji.md` v4, potem audyt. Sesja poboczna (Opus), bez subagentów (dane wygenerowane jednym skryptem rusztowania, żeby uchwyty loca, UUID i listy były spójne; potem źródła w repo).
- **Dane:** `ClassDescriptions` (łotr: tag `f8a0608b-…`, `SoundClassType Rogue`, pasek 5/9/2, `SpellCastingAbility 0`), `ActionResourceDefinitions` (`AT_Tricks`), `Progressions` (1–20 + multiclass; featy 4/8/12/16; pula 2/+2 na 5, 9, 17; wybory A na 3/9, B na 3/9/13), `ProgressionDescriptions` (pula, biegłości, selektory `AT_PerformanceStyle` / `AT_StageAct`, wzorzec MW `ProgressionDescriptions.lsx:207`), `Lists` (Spell L3/L10/L20, Passive A/B, Skill), `DefaultValues`, `LevelMapValues` (`AT_Moc` 1k4/2k4/3k4 od 1/5/9, `AT_MocHalf`, nowa `AT_SkillBonus` 0/1/2/3 od 1/5/9/12; wartość „0” jak vanilla `WildShapeDamageLow`), ekwipunek jak `EQP_CC_Ranger` z długim łukiem i sztyletem. 47 nowych UUID + efekty DA (UUID zasobów bez zmian, ścieżki na nowy folder) w `uuid_registry.md`.
- **Staty (`tools/stats_src`):** stała kość skilli (wzorzec `Gustav Spell_Target.txt:507`), Moc tylko jako zdarzenie `AT_MOC_EV`/`AT_MOC_HALF_EV` (D8), As w rękawie przez `AT_ACE_EV`, koszty w danych w warstwach: Ukłon (`AT_BOW_FREE/_Q`) > Szybkie sztuczki (`AT_QUICK_COST_N`) > cień (`AT_QUICK_SHADOW_N`, `AT_IN_SHADOW`), Strażnik jedna ranga (próg 4), Detonator `AT_DETONABLE` + zwrot `AT_DETO_REFUND`, Strzał teleportujący jako `Teleportation` z `OriginSpellRoll/Success/Fail` (wzorzec SharedDev `Spell_Teleportation.txt:99-111`).
- **Generator:** `gen_registry.py` — listy z filtrem `koszt_trikow`, `flagi`, `wewnetrzne`; `Equipment.txt` ze `stats_src` do `Stats/Generated/`; Registry.lua: `debuffFamilies`, `choices`, `interrupts`, `koszt_trikow`. `gen_progression_lua.py`: pole `selectors`.
- **Lua:** patrz `docs/STAN_PROJEKTU.md`. Poprawka R6 (Tempo): `EnteredCombat` nie zeruje stanu, gdy `TurnStarted` zapisał tę walkę (`Tempo.R6Keep`).
- **check_mod:** wykrywacze `OWNS_DATA` dla 26 mechanik + reguły: koszt dane = rejestr, zdarzenie Mocy jako pierwszy funktor wg rejestru, zadania `AT_DREQ_*`, progi Rozszczepionego, kontenery bez `IsAttack`/`WeaponTypes`; wyjątki literałów Lua: `SelectorId`.
- **Próba R5 usunięta** (rejestr `probe`, `stats_src/AT_PROBE_R5.txt`, loca); kontenery wg wariantu C, VERIFY w grze.
- **Do decyzji autora:** A1–A15 w `docs/AUDYT_DO_ZROBIENIA.md` (m.in. Strażnik 2/4 Tricki, Wielki finał 0/0/0/1/2/4/8, Kurtyna, Ukłon, Publiczność raz na rundę, kości Salwy i Przebijającego z Zr).
- `check_mod` PASS, offline static 251/0 (poz. 1/3/5/9/10/12/20), state 25/1 (manekin). Build zainstalowany (gra wyłączona). Bez testu w grze, bez mostu. Niezacommitowane.

## 2026-12-02 — porównanie ze starą klasą i wersja v1.0
Na polecenie autora („porównaj ze starą wersją, dopracuj, daj v1.0”). Sesja poboczna (Opus) + subagent Sonnet (przeniesienie testów; wynik sprawdzony: patrz niżej).
- **Porównanie** (skrypty: staty po `using`, funkcje/komendy Lua, panel awansu, testy): raport `docs/PORÓWNANIE_v1.0.md`. Wpisy tylko w starej klasie (55) i różnice pól (46 wpisów) wynikają z decyzji autora albo z przeniesienia Mocy do Lua. Średnie obrażenia: stała kość = łuk +1/+2/+3 (bez zmian), Salwa +2…+4 na cel (dodane Zr, koszt 2), Wymierzony i Przebijający −1…−3.
- **Regresje poprawione:** `AT_Split_Hop5` bez `ExtraProjectileTargetConditions ""` (jak stara klasa); PL: biernik w wariantach Rozdzierającej, „połowę Atutu sztukmistrza” w Salwie.
- **Dopracowanie:** `check_mod` — reguły strukturalne przeniesione ze starej klasy w wersji v4 (warstwy kosztów Ukłon / Szybkie sztuczki / cień z listami z rejestru, Showman, Ostatni trik, Wielki pokaz, drabinka, zwroty widoczne w dzienniku, flagi statusów pomocniczych, panel: jedna ramka „Akcje” na poziom i unikalne ikony); `at_watch` na białej liście mostu; symulacja offline `tools/offline/sim_klasa_v1.lua` (19 sprawdzeń: Moc, As, Detonator, Ukłon, 1. skill, Publiczność, Kurtyna — PASS); `build.ps1 -Release <etykieta>` (kopia w `release\`); `docs/WYDANIE_v1.0.md`.
- **Wersja:** `meta.lsx` 1.0.0.0 (bez zmian), etykieta wydania v1.0.

## 2026-12-02 — audyt v1.0: decyzje autora A1–A14 (główna sesja)
- **Zmiany:** A2 Wielki finał 0/0/0/1/4/8; A4 Ukłon bez Detonatora (Detonator zawsze 3 triki); A6 Salwa 1k6 + premia bez Zręczności (Przebijający z Zr); A10 bez średniego pancerza (tylko lekki). Wdrożenie: sesja `at-budowa-1-20` (dane, Lua, testy), teksty: `at-loca-v1`.
- **Zatwierdzone jak wdrożone:** A1 Strażnik 2 przechwycenia (2, potem 4 triki), kasuje Tempo; A3 Kurtyna (2 triki, limit 4 × poziom); A5 Publiczność raz na rundę; A7 Strzał teleportujący 1k4 wrogowi zawsze; A8 As w chwili trafienia; A9 drabinka „4. skill” także bez Showmana; A11 Detonator: DoT-y od dowolnej postaci AT; A12–A14 nazwy, panel poz. 1, ikony z vanilli.
- **A15** (ekonomia bez Tempa): przeliczenie modelu w sesji `at-balans-v4` (`docs/BALANS_v1.0.md`).
- Praca równoległa (autor: „dziś kończymy klasę”): `at-budowa-1-20` (dokończenie v1.0, build, testy live), `at-balans-v4` (model), `at-loca-v1` (tooltipy, Sonnet).

## 2026-12-02 — przegląd tooltipów EN/PL (v1.0)
Kto: sesja Sonnet (tylko `Localization/*/english.xml`, `polish.xml` + numery wersji uchwytów w `tools/stats_src/*.txt`). Sprawdzone: wszystkie 256 uchwytów względem danych i Lua (koszty, kości 1k8/1k6 + Zr + premia, Moc, Split 0/1/2/2/0, Szybkie sztuczki, Strażnik 2/4, wybory 3/9/13, statusy 1k4/2k4, Prędkość ruchu −3/−6, 18 m Strażnika i Cienistego łucznika), `LSTag` wskazują istniejące wpisy, `[1]` zgodne z `DescriptionParams`. Żaden tekst nie wspomina Strzały echa, Rozpędu, Tempa II, rang Detonatora ani Strażnika. Zmiany (każda = `version` +1 w EN, PL i w odwołaniu):
- `h6622c265…` (opis `AT_DROLL_*`, 20 statusów): „k20 z ułatwieniem” → „k20” — Salwa rzuca bez ułatwienia (`DebuffRoll.NO_ADVANTAGE`), opis kłamał. EN: „Trick roll: a d20.” (v2).
- `he9930d28…` (Detonator): „Twoje krwawienie, zatrucie i podpalenie… Potem zdejmuje z celu…” → „Twoja Krwawa rana, Toksyna i Rozżarzenie zadają od razu wszystkie pozostałe obrażenia, po czym wszystkie twoje negatywne efekty znikają z celu.” (nazwy statusów jak w grze moda, bez zdania bez podmiotu). EN analogicznie: „Your Bleeding, Poisoned and Ignited deal… then all your debuffs are removed from the target.” (v2).
- `h3f442c60…` (Show II, PL): „każdy kolejny inny skill” → „każda kolejna inna zdolność” (słowniczek: skill = zdolność). (v2)
- `hf1c7e504…` (dopłata Szybkich sztuczek, PL): „Twojej tury” → „twojej tury”. (v2)
- `hafb5c594…` (Wymierzony strzał III, PL): „szybkość ruchu” → „prędkość ruchu” (jak w reszcie moda i tooltipach Okulawienia). (v2)
- `h5180901a…` (Showman, PL): dodane „z rzędu” (jak w EN „in a row”). (v3)
- `h1ed088dc…`, `h1674c9ca…`, `hef0d5c96…` (opisy odblokowań Salwa/Krok, Rozdzierająca, Szybka ręka, PL): „Na poz. 6 i 11” → „Na poziomach 6 i 11” / „Na poziomie 6” (bez skrótu „poz.”, jak w opisie Wymierzonego). (v2, v2, v3)
- `h7af54364…` (EN): „Quick Tricks: surcharge 0” → „Surcharge 0” (jak statusy 1/2/4/8). (v2)

**Do decyzji autora (nie zmieniałem):**
- Nazwy „Salwa sztuczek”, „Tarcza ze sztuczek”, „Szybkie sztuczki”: słowniczek odrzucał „sztuczki” (w grze PL = Cantrips) na rzecz „Triki”, a trzy nazwy zasobu używają „sztuczek”. Zostawione jako nazwy zatwierdzone przez autora; do potwierdzenia.
- Teksty zależne od A1–A15, opisane zgodnie z wdrożeniem: Strażnik (A1, 2 i 4 Tricki), Kurtyna (A3, 2 Tricki, limit 4 × poziom), Ukłon (A4, bez kosztu następnej zdolności), Publiczność (A5, raz na rundę), Wielki finał (A2, 3 użycia bez dopłaty, potem 1/2/4/8), Detonator (A11, 3 DoT-y), Teleportujący (A7), Drabinka i Wielki pokaz (A9), Moc i As (A8), opisy poziomu 1 (A12), nazwy wyborów (A13).
- Opis Wymierzonego nie wspomina kosztu 3 m ruchu (`Movement:3` w `UseCosts`); koszt pokazuje pasek. Dopisać tylko, jeśli autor chce.
- `check_mod` kończy się FAIL (1): `Bridge.lua: at_watch na bialej liscie, ale nie ma Events.Command("at_watch")` — to praca innej sesji, poza zakresem loca (loca: 256/256/256, UUID OK).
Nie budowano, nie commitowano, nic nie wysłano do gry.

### Uzupełnienie przeglądu tooltipów (decyzje autora z audytu, 2026-12-02)
Kto: sesja Sonnet. Uwzględnione w loca (version +1 EN/PL/odwołanie): Wielki finał (`h0f36dc58…`, `he0b38a51…`): po 3 użyciach bez dopłaty „potem 1, 4, 8” (było 1, 2, 4, 8); Ukłon (`h8a2dce90…`, `h02963626…`, `hd310af42…`): „nie kosztuje trików, z wyjątkiem Detonatora”. Opisy Salwy nie podają kości, więc bez zmian (1k6 + premia z poziomu bez Zr widać w tooltipie obrażeń). Opis „Szybkich sztuczek” (1, 2, 4, 8, potem 8) dotyczy zwykłej drabinki i zostaje.
- **Średni pancerz:** w loca zostaje uchwyt `h6cbe1fcd…` („Biegłość w średnim pancerzu”, `ProgressionDescriptions.lsx:65`); usuwa się go razem z wpisem w lsx (sesja danych), potem z obu xml, żeby `check_mod` nie zgłosił nieużywanego uchwytu.

## 2026-12-02 — v1.0: poprawka Tempa, `!at_watch`, testy live/combo, build
Kto: sesja `at-budowa-1-20` (Opus). Bez commitów, bez komend do gry.
- **Poprawka (Tempo):** wykrycie zwykłego ataku przez Osiris (`Mechanics/Tempo.lua`, diagnostyka i tryb `DETECT = "osiris"`) czytało nieistniejącą listę `R.lists.TEMPO` (pusty zbiór, licznik `atkOsi` martwy) → `R.basicAttacks` (rejestr `zwykle_ataki`). Decyzja o Tempie (`DETECT = "status"`) bez zmian.
- **`!at_watch`** (`Tests/Watch.lua`, ze starej klasy): dziennik prawdziwych rzutów gracza z oczekiwanym kosztem wg warstw z danych (Ukłon > Szybkie sztuczki > cień; Krok w mroku 2./3. użycie; Strażnik 2 → 4; Rozszczepiony z dopłatami z Lua), listy z rejestru (`QUICK`, `QUICK_T1/T2`, `TRICKS`), blokada z `raz_na_ture` / `raz_na_walke`; spelle wewnętrzne dopisują się do otwartego wpisu. Stan: `ST.WATCH.*` (41, `Tests/Cases/WatchCases.lua`). Znika FAIL `check_mod` „`at_watch` na białej liście bez komendy”.
- **Testy live/combo** (`Tests/Cases/Live.lua`, `Combo.lua`): Rozdzierająca (koszt 1, Moc dopiero na 2. strzale, As w rękawie), Salwa (koszt 2, Moc na celach z moim debuffem), Szybkie sztuczki 1/2/4 w jednej turze, Ukłon, znacznik 1. skilla, Kurtyna, Wymierzony, Szybka ręka, Detonator (próg 3 DoT-ów, Niedola się nie liczy, cios `AT_DETO_D10_4` + Moc + tiki, czyszczenie, teleport, zabójstwo przez `Osi.ApplyDamage` → +3), Przebijający, Strażnik i Znikający łucznik (symulacja znacznika); combo: As + Wymierzony (ta sama tura i między turami: znacznik musi dotrwać), Szybkie sztuczki × każdy skill z `QUICK`, Ukłon + Szybkie sztuczki. Bilans Trickow toleruje tylko zwrot drabinki (wtedy SKIP z powodem). Ryzyko: `Osi.ApplyDamage` na manekinie może nie dać `KilledBy` z postacią jako zabójcą (wtedy SKIP).
- `check_mod` PASS, offline static 741/0, state 487/1 (manekin), symulacja 19/19. Build `-Release v1.0` przy wyłączonej grze.
- A2, A4, A6, A10: wdrożone w następnym wpisie.

## 2026-12-02 — wdrożenie decyzji autora A2, A4, A6, A10 (audyt v1.0)
Kto: sesja `at-budowa-1-20` (Opus), na polecenie sesji głównej. Teksty: `at-loca-v1` (uchwyt pancerza usunięty z obu xml). Bez commitów, bez komend do gry.
- **A2 Wielki finał:** od aktywacji dopłaty 0, 0, 0, potem 1, 4, 8 (dalej 8). `TurnCounter.lua`: `M.FINALE_COSTS = {1, 4, 8}` po `M.FINALE_FREE` (statusy progów `AT_QUICK_COST_1/4/8` już są). Testy `ST.TURN.FINALE`, `ST.TURN2.FINALE_QUICK.*`; `check_mod`: `FINALE_COSTS` ⊆ progi z danych.
- **A4 Ukłon bez Detonatora:** rejestr — flaga spella `bez_uklonu` (Detonator) i opcja listy `bez_flagi` w `gen_registry.lists()`; lista `TRICKS` bez Detonatora, więc `AT_BOW_FREE` go nie obejmuje; z `AT_BOW_FREE_Q` usunięty osobny wariant Detonatora. `Bow.lua`: Ukłon zużywa tylko skill z listy `TRICKS` (Detonator płaci 3 i zostawia Ukłon na następny skill). `!at_watch` bez wyjątku Detonatora. `check_mod`: spell z `bez_uklonu` nie może mieć wariantu kosztu 0 w warstwach Ukłonu. Testy `ST.TELE.FIRST`, `ST.P3N.BOW.CONSUMES.AT_Detonator`, `ST.WATCH.*DETONATOR_A4`.
- **A6 Salwa:** `DealDamage(1d6+LevelMapValue(AT_SkillBonus),Piercing)` bez Zr we wszystkich rangach i wariantach (`SpellSuccess`) i w `TooltipDamageList` (`AT_Volley_Base`, kontener); `DescriptionParams` Salwy nie podają kości. Przebijający bez zmian (1k6 + Zr + premia). Test `S.BAL.A6.*`. Średnio −1 na cel względem starej klasy (`docs/PORÓWNANIE_v1.0.md`).
- **A10 bez średniego pancerza:** usunięte `Boosts` `Proficiency(MediumArmor)` z poz. 2 (`Progressions.lsx`) i opis progresji `eea18782-…` (`ProgressionDescriptions.lsx`; w `uuid_registry.md` oznaczony jako usunięty); uchwyt `h6cbe1fcd…` usunęła `at-loca-v1`. Test `S.P5N.AUDIT.NO_MEDIUM` (żaden poziom ani wiersz multiclass).
- `docs/AUDYT_DO_ZROBIENIA.md` pkt 2: kolumna „Decyzja autora”; `docs/PORÓWNANIE_v1.0.md`: Salwa, Wielki finał, Ukłon, pancerz.

## 2026-12-02 — balans v1.0 (A15): decyzje autora po modelu `docs/BALANS_v1.0.md`
- **Ukłon: zdejmuje tylko koszt skilla w trikach, dopłata Szybkich sztuczek płatna** (zmienia interpretację A4; Detonator dalej bez Ukłonu). Model: przewaga Ukłonu nad innymi opcjami B spada z +14–29% do +1–15%. Wdrożenie: sesja `at-budowa-1-20`.
- **Showman bez Tempa na 3–8 zostaje** (model 48–57% topki vs Tempo 65–91%; autor świadomie akceptuje), **poz. 5 zostaje** (Tempo 65%, rozbieg; do oceny w grze).
- Uwaga: model liczony przed A2 (Wielki finał 0/0/0/1/4/8) i A6 (Salwa bez Zr); różnice małe (Salwa ok. −1 na cel). Kto: główna sesja + `at-balans-v4` (Opus).

## 2026-12-02 — Ukłon: dopłata Szybkich sztuczek płatna (decyzja autora po modelu balansu)
Kto: sesja `at-budowa-1-20` (Opus), na polecenie sesji głównej (`docs/BALANS_v1.0.md`). Pozostałe dźwignie z modelu odrzucone (Showman na 3–8 i poz. 5 bez zmian). Bez commitów, bez komend do gry.
- **Zasada:** Ukłon zdejmuje tylko koszt skilla w Trikach; przy włączonych Szybkich sztuczkach skill kosztuje samą dopłatę bieżącego progu (0/1/2/4/8) i nie kosztuje akcji. Detonator dalej poza Ukłonem (A4). Cień przy Ukłonie bez znaczenia (Ukłon to najwyższa warstwa; interpretacja wdrożona najprościej).
- **Dane:** `AT_BOW_FREE_Q` usunięty; zamiast niego `AT_QUICK_BOW_0/1/2/4/8` (osobny status na próg, bo ten sam spell może być tylko raz w jednym polu `Boosts`, G7) — nakłada je i zdejmuje status progu `AT_QUICK_COST_N` (`OnApply/OnRemoveFunctors`, jak `AT_QUICK_SHADOW_N`): `IF(Szybkie i Ukłon): QUICK, Tricki = N, akcja 0`. `AT_QuickTricks.EnabledConditions` bez wyjątku dla Ukłonu (trzeba mieć na dopłatę).
- **Lua / testy:** `Bow.lua` (opis), `!at_watch` (Ukłon + Szybkie = N), `ST.WATCH.QUICK.BOW*`, `S.QUICK2.TOGGLE.FREE`, combo `C.BOW_QUICK` (koszt = dopłata). `check_mod`: reguła `AT_QUICK_BOW_N` (lista QUICK, Tricki = N, akcja 0, nakładanie z progu), `EnabledConditions` bez Ukłonu, brak `AT_BOW_FREE_Q`.
- **Teksty** (version 2 → 3, EN/PL i odwołania): `h8a2dce90…` (pasywka), `h02963626…` (spell), `hd310af42…` (status): dopisane „The Quick Tricks surcharge is still paid.” / „Dopłatę Szybkich sztuczek płacisz normalnie.”

## 2026-12-03 — dopracowanie bez gry (po commicie d6da638)
Kto: sesja `at-budowa-1-20` (Opus) + subagenci Sonnet (symulacja, teksty wydania; wyniki sprawdzone). Polecenie autora: „po kolei wykonywać pracę”.
- **Szybkie sztuczki w cieniu przy Ukłonie:** `AT_QuickTricks.EnabledConditions` — próg N w cieniu (N−1) tylko bez Ukłonu (`and not HasStatus('AT_BOW_FREE')`), bo przy Ukłonie koszt to pełna dopłata N (`AT_QUICK_BOW_N`). `check_mod` pilnuje obu warunków; test `S.QUICK2.TOGGLE.FREE`.
- **Symulacja offline** `tools/offline/sim_klasa_v1.lua`: +10 sprawdzeń (A2, A4 ze zdarzeniami, wyrocznia `!at_watch`, A6 w danych, A10) — 29/29.
- **`docs/projekt_progresji.md`:** sekcja „Doprecyzowania wersji 4 po audycie v1.0” (decyzje A1–A15 i Ukłon z płatną dopłatą; średni pancerz z wersji 1 nieaktualny).

## 2026-12-03 — więcej testów, przegląd ikon, tooltipy w stylu vanilli
Kto: sesja `at-budowa-1-20` (Opus) + 4 subagentów Sonnet równolegle (wyniki sprawdzone: `check_mod` PASS, offline na poz. 1/5/10/20). Polecenie autora: jak najwięcej testów bez jego udziału, przegląd ikon (bez tworzenia), zwięzłe tooltipy jak w vanilli.
- **Testy offline** `Tests/Cases/ExtraCases.lua` (+730 static, +683 state): brzegi funkcji czystych wszystkich mechanik, niezmienniki Tarczy, progi Szybkich sztuczek, spójność rejestru ↔ `Ext.Stats` ↔ progresja. Static 1480/0, state 1171/1 (manekin tylko w grze). Błędów moda nie znaleziono.
- **Testy w grze** `Tests/Cases/LiveMore.lua` (12): Publiczność (raz na rundę), Długi pokaz (3 tury, Rozdzierająca III: 4), Ostatni trik, Showman i Wielki pokaz, drabinka, Wielki finał 0/0/0/1/4, licznik Kroku w mroku (`UseSpellAtPosition`, VERIFY), cień (Salwa za 1), zwykły atak +1 raz na rundę, Moc na odbiciach Rozszczepionego, Szybka ręka III. Nieuruchomione w grze.
- **Ikony:** `docs/IKONY_PRZEGLAD.md` — tylko ocena i lista zmian (paleta, tło, kąt grotu, czytelność 64 px, ok. 55 wpisów na ikonach z gry; Salwa III EmbersBane pożycza ikonę Rozdzierającej Burn, Salwa BloodMist ma Hamstring Shot). Nic nie zmienione.
- **Tooltipy:** 43 uchwyty przeredagowane (efekt najpierw, warunki na końcu, „skill” → „ability/zdolność”), `version` +1 w EN/PL i odwołaniach. Liczby i mechanika bez zmian.
- **Wielki pokaz (sprostowanie):** wymaga Showmana, ale od poz. 9 każda postać ma Tempo i Showmana — wybór A na 3 i 9 to ta sama lista po 1 pasywce, a gra nie pokazuje już posiadanej (wzorzec vanilli: Fighter 1 / Champion 10, ta sama lista FightingStyle). Autor potwierdził (2026-12-03): na 18 obie pasywki, na 9 dostaje się tę niewybraną na 3. Test `S.EXTRA.CHOICE_A_BOTH`.
- **Do decyzji autora:** nazwy „Show”/„Showman”, „debuff” w EN, „Ranga I/II/III”, „przełącznik”, „dopłata” bez odpowiednika w grze.

## 2026-12-03: ikony autora usunięte, tymczasowo vanilla
- Decyzja autora: własne ikony (10 PNG w `art/icons/`) wyglądały jak AI slop; kierunek = ikony jak najbliżej vanilli (wzięte lub przerobione z gry).
- Usunięte: `art/icons/AT_Icon_*.png` (10), wygenerowane DDS `AT_Icon_*` (36), atlas `AT_Icons` pusty (0 ikon).
- Tymczasowe ikony z gry: Lacerating (kontener, baza, pasywka) `Action_ArcaneArcher_EnfeeblingArrow`; Bleed `Status_Bleeding`; Poison `Status_Poisoned`; Burn `Status_Burning`; Bane `Spell_Enchantment_Bane`; Slow `Spell_Transmutation_Slow`; Expose `statIcons_Exposed`; Moc `PassiveFeature_SavageAttacker`; Tempo `Spell_Transmutation_Haste`; Volley III Żar `Action_Multiattack_Volley`.
- Zasób `AT_Tricks`: 6 plików `AT_Tricks.DDS` = kopie `SuperiorityDie.DDS` z `Game.pak` (placeholder, poza gitem jak wcześniej).
- Źródła do przeróbek: `Game.pak` ma per ikonę `GUI/Assets/Tooltips/Icons/<MapKey>.DDS` (380 px), w tym `GenericIcon_DamageType_*` (żywioły).
- Grafika klasy autora usunięta (`art/ArrowTrickster_*px.png`); 3 pliki `AT_ArrowTrickster.DDS` = kopie `Ranger.DDS` z `Game.pak` (placeholder). Plan przekolorowania: `docs/IKONY_PLAN.md` (Detonator złoto, Zgnilizna ciemniejsza zieleń).
- Ikona klasy: projekt autora „as pik” wersja 1 (z wirami), decyzja autora 2026-12-03. Źródło `art/AT_ClassIcon_source.png` (1373×1145 RGBA); `art/ArrowTrickster_{300,144,152,112}px.png` = obiekt przycięty do alfy, dłuższy bok 84% płótna (jak `Ranger.DDS`: 0,84), wyśrodkowany; DDS przez `tools/png_to_class_icons.py`. Kierunek tożsamości (pomysł, nie decyzja): może kiedyś rzuty kartami zamiast łuku.

## 2026-12-03: nowe nazwy PL (EN bez zmian)
- Decyzja autora: zmieniamy tylko polskie nazwy, angielskie zostają. Tabela: `docs/NAZWY_PRZEGLAD.md` (sekcja „Nazwy ostateczne”). Szybka ręka → Przetasowanie: wybór Claude'a na prośbę autora.
- `polish.xml`: 111 tekstów (nazwy + odwołania w opisach, odmiana i rodzaj poprawione ręcznie), `version` +1 tych uchwytów w EN i PL oraz w `tools/stats_src/*.txt` i `ProgressionDescriptions.lsx`. `check_mod` PASS, offline static PASS (1483).
- Statusy: Krwawa rana → Krwawienie, Toksyna → Zatrucie, Niedola → Zguba (terminy z gry; uwaga: te same nazwy PL co statusy gry).
- Brief ikon dla osobnej sesji: `docs/IKONY_DO_ZROBIENIA.md`; narzędzie podglądu `tools/icons/preview_sheet.py`. Sprawdzenie ekranu awansu: `docs/AWANS_PRZEGLAD.md` (ryzyko: poz. 3 z Ukłonem).

## 2026-12-03: ikony kartowe rysowane od zera (wariant A)
- Decyzja autora: zamiast przekolorowanych ikon z gry **ikony rysowane od zera w motywie kart**, styl ikon vanilli (jasna linia + poświata) jako wzór; karty zamiast strzał; ikona ma oddawać nazwę umiejętności. Uchyla zasadę 1 z `docs/IKONY_DO_ZROBIENIA.md` („bez rysowania od zera”). Kolory, lustro wariantów i statusy dziedziczące ikonę zostają.
- Generator `tools/icons/card_icons.py` (tabela klucz → rysunek + kolor + lustro + ranga) → `art/icons/AT_Icon_*.png` 2048 px (rysunek wektorowy, więc bez skalowania 380 → PNG; `MIN_SIZE` bez zmian). Arkusz: `docs/ikony_arkusz/9_karty_wszystkie.png`.
- 52 ikony atlasu + `AT_Icon_Tricks` (zasób, jeden obraz do 6 plików jak dotąd). `data "Icon"` w 101 wpisach `tools/stats_src`; Unik (`AT_Evasion`) zostaje z ikoną z gry.
- Kwadracik rangi: **wariant A** (ciemne pole, turkusowa ramka, II/III) przyjęty roboczo, do potwierdzenia przez autora (zmiana = funkcja `badge`). Warianty kontenerów rang II/III (`AT_Lacerating_II_Bleed` itd.) dziedziczą ikonę wariantu bez kwadracika (kwadracik ma kontener).
- Ukłon pasywka (`AT_Bow`) = ta sama ikona co skill Ukłon.
- Uruchomiony tylko krok ikon `png_to_skill_icons.py` (atlas, `AT_Icons.lsx`, DDS w `Mods/`), bez `build.ps1`. `check_mod` PASS, offline static PASS (1483). W grze niesprawdzone.

### 2026-12-03: ikony, runda 4 (uwagi autora)
- **Kwadracik rangi:** II/III jako proste kreski w kolorze i stylu ikony (bez czcionki szeryfowej); pole i ramka bez zmian.
- **Ikony vanilli (decyzja autora):** Wielki pokaz = `Action_Song_BardDance`, Atut (`AT_Moc`) = `TadpoleSuperPower_CullTheWeak`, Migniecie = `Action_Monk_ShadowStep`, Oklaski = `Action_InspiringLeader`, Cien (ShadowArcher) = `PassiveFeature_Generic_Darkness`. Statusy tych zdolnosci dostaly te same klucze.
- **Zlozenia z vanilli** (zrodla 380 px w `tools/icons/vanilla_src/`, wyciete z Game.pak): Oddech = pieciolinia i nuty z Song of Rest + karta zamiast postaci; Rytm = smugi z Haste + karty zamiast buta + strzalka w gore; Strzal teleportujacy = Shadow Step w turkusie + karta; Migniecie II/III = Shadow Step + kwadracik.
- **Poprawki:** sztylet zamiast miecza (Prestiz, Odwrocenie uwagi), Gwozdz programu bez gwozdzia nad karta. Przerysowane: Pinned, Vanish, TakeABow, Showman (jak Panache), Curtain, LongShow, QuickTricks, Ace, ShieldOfTricks, FabledHuntress, LastTrick (nowy; stary rysunek `LastTrick_stary` czeka na miejsce, wskazane przez autora).
- Arkusze: `docs/ikony_arkusz/10_bez_zmian.png`, `11_po_uwagach.png`. Atlas 47 ikon. check_mod PASS, offline static PASS 1483. W grze niesprawdzone, build.ps1 nieuruchamiany.

### 2026-12-03: ikony, runda 5
- Kreski rangi II/III: **biale** (uwaga autora: kolorowe zlewaly sie z ikona).
- **Zatwierdzone przez autora:** wszystko z arkusza `docs/ikony_arkusz/12_zatwierdzone.png` (m.in. ikony vanilli z rundy 4, Oddech, Teleporting, Vanish, Showman, Curtain, LongShow, QuickTricks, Ace).
- **Do wyboru** (`13_do_wyboru.png`): Rytm (wieksze karty, strzalka na karcie), Aimed (dluzsze kreski poza okregiem), nowy sztylet A prosty / B wygiety (Detonator, Sentinel), Pinned A/B, Uklon A/B, ShieldOfTricks A/B, LastTrick A/B, FabledHuntress A/B. W atlasie roboczo warianty A; warianty B tylko w arkuszu (`PREVIEW_ONLY` w `tools/icons/card_icons.py`).

### 2026-12-03: ikony, runda 6
- Zatwierdzone dodatkowo: LastTrick (wachlarz kart-duchow, ostatnia swieci). Rytm = dawny rysunek LastTrick (decyzja autora).
- Poprawki do sprawdzenia (`13_do_wyboru.png`): Aimed z dluzszym blyskiem, Detonator (sztylet prosty, szczelina w miejscu wbicia), Sentinel (sztylet wygiety, iskra na krawedzi karty), Pinned (karta przybita 3 gwozdziami) + kandydaci z vanilli (Pin Down, Ensnaring Strike), ShieldOfTricks (szesciokaty jak w Frieren), FabledHuntress (Reliable Talent z vanilli, karta zamiast sztyletu; zrodlo w `tools/icons/vanilla_src/`), Uklon: kandydaci barda z vanilli (Perform Lute, Bardic Inspiration, Font of Inspiration, Perform Voice, Sing for Me); w atlasie roboczo dawny uchylony cylinder.

### 2026-12-03: ikony, runda 7
- Zatwierdzone dodatkowo: Rytm (dawny LastTrick), Aimed (+R2/R3), Detonator, Pinned (karta przybita 3 gwozdziami), ShieldOfTricks (szesciokaty), FabledHuntress (Reliable Talent + karta).
- Do wyboru: Sentinel A (cios w dwie karty, ostrze peka; w atlasie) / B (to samo + znak negacji); Uklon = uchylony cylinder (przerysowany, zeby nie wygladal jak kubek) na rece z Reliable Talent (vanilla).

### 2026-12-03: ikony, runda 8
- Sentinel: wariant A (cios w dwie karty, ostrze peka) zatwierdzony. Uklon: cylinder do gory dnem na rece z Reliable Talent, karta wychodzi z cylindra (do akceptu).

### 2026-12-03: ikony, runda 9
- Uklon (cylinder do gory dnem na rece) zatwierdzony.
- Migniecie (UmbralStep, +R2/R3) = dawny Teleporting: Shadow Step w turkusie z karta (`AT_Icon_UmbralStep` w spellu i statusie STEP_USED_1).
- Showman i Vanish: postac jak w Shadow Step (kaptur bez szyi, plaszcz z otwartych kresek), do akceptu.
- Teleporting: propozycje A (dawne Migniecie, roboczo w atlasie) / B (dawna Asysta) / C (Shadow Step z vanilli). QuickTricks: propozycje A (Haste + karty, roboczo w atlasie) / B (karta + blyskawica) / C (klepsydra + karty).

### 2026-12-03: ikony, runda 10
- Zatwierdzone: Showman (postac jak Shadow Step), Teleporting = dawne Migniecie (karta-duch -> karta).
- Do akceptu: Vanish (karty od polowy postaci), QuickTricks (karta + blyskawica, smugi dochodza do karty), Uklon (reka trzyma rondo cylindra).
- Ikony vanilli bez wariantow trzymaja kolorystyke klasy (sugestia autora): Atut = Cull the Weak w turkusie, Oklaski = Inspiring Leader i Wielki pokaz = Bard Dance w kolorach pokazu, Cien = Generic Darkness w granacie. Wracaja do atlasu jako `AT_Icon_*` (zrodla w `tools/icons/vanilla_src/`). Atlas 52 ikon.

### 2026-12-03: ikony, runda 11
- Kolorystyka (decyzja autora): pasywki w barwach pokazu (fiolet -> turkus), skille i ich statusy w turkusie, warianty efektow (Lacerating_*, Volley_*) w kolorach efektow. Granat wycofany (Vanish, Cien). Zbiory `PASSIVE`/`EFFECT` w `tools/icons/card_icons.py`.
- Uklon: wlasna reka z otwartych kresek, kciuk na rondzie, palce pod rondem (bez reki z Reliable Talent, ktora ma FabledHuntress). Do akceptu.
- Vanish, QuickTricks i ikony vanilli w kolorach klasy przyjete.

### 2026-12-03: ikony, runda 12
- Barwy pokazu (pasywki): gradient w przestrzeni ikony - dolna polowa fioletowa (#9b45c9), od polowy w gore przechodzi w turkus; jednakowo dla rysowanych i przemalowanych z vanilli (wczesniej mapa jasnosci dawala rozne odcienie).
- Uklon: dlon z Reliable Talent (jak w Sokolim oku) trzyma odwrocony cylinder za rondo, dorysowany kciuk na rondzie; cylinder mniejszy, nie wychodzi za prawa krawedz. Do akceptu.

### 2026-12-03: ikony, runda 13
- Kolorystyka pasywek zatwierdzona.
- Uklon: bez dloni; odwrocony cylinder narysowany od nowa (otwor, rondo z podwinieciem, wstazka, denko), dwie karty wpadaja do srodka - jedna tuz nad otworem, druga wyzej. Do akceptu.

### 2026-12-03: ikony zatwierdzone
- Autor zatwierdzil komplet: 52 ikony w atlasie + zasob Triki (`docs/ikony_arkusz/12_zatwierdzone.png`), Uklon jako ostatni. Zrodlo: `tools/icons/card_icons.py` (+ `tools/icons/vanilla_src/`). Niesprawdzone w grze (build.ps1 nieuruchamiany).

### 2026-12-03 Ikony runda 14: Rytm i Oklaski, teksty pod karty (do decyzji)
- Przegląd ikon vs opisy: autor: 3 (Sokole oko), 4 (Asysta), 5 (strzały w tekstach) poprawiamy tekstami; 1 (Rytm) i 2 (Oklaski) dopracowujemy ikonę.
- Warianty (tylko podgląd, `PREVIEW_ONLY`, poza atlasem): Rytm A metronom z kartą-ciężarkiem, Rytm B koło tury z kartami;
  Oklaski B zakapturzona publiczność, Oklaski C Inspiring Leader z kartami zamiast broni (jak oceny jury). Oklaski A (dłonie) odrzucone przy rysowaniu: nieczytelne.
  Arkusz: `docs/ikony_arkusz/14_rytm_oklaski.png`.
- Teksty: propozycja wariantów w `docs/TEKSTY_KARTY_PROPOZYCJA.md` (rekomendacja: 5A łuk zostaje, karta w opisie klasy i zasobu; 3A; 4B). Loca bez zmian do decyzji autora.
- **Decyzja autora (2026-12-03):** Rytm = wariant B (koło tury z kartami), Oklaski = wariant B (zakapturzona publiczność z kartą). Teksty zostają bez zmian (punkty 3–5 zamknięte bez zmian w loca). Warianty podglądowe usunięte z tabeli generatora.

## 2026-12-03: brak łuku na starcie (nowa klasa)

- Test autora: sztylet jest, łuku brak. Przyczyna: w nowym `EQP_CC_AT_ArrowTrickster` `WPN_Longbow` był jedną grupą na początku listy, a pierwsza grupa przepada (znana pułapka, wpisy z 2026-11-25 wyżej).
- Zmiana: `WPN_Longbow` ×2 jako dwie pierwsze grupy (to samo obejście co w starej klasie, wzór MW `Equipment.txt:107-112`). Założenie do slotu robi `QoL_AutoEquip.lua`.
- Do sprawdzenia w grze: nowa postać ma jeden długi łuk, założony w slocie dystansowym.
- Na prośbę autora zapas: trzeci `WPN_Longbow` jako osobna grupa po sztylecie (późniejsze grupy dochodzą pewnie). Możliwe 2 łuki na starcie: jeden w slocie, drugi w plecaku.

## 2026-12-03: dziennik walki `!at_clog`
- Nowy `Tests/CombatLog.lua` (diagnostyka, bez OWNS): na prośbę autora loguje do konsoli i `AT_ScriptLog.txt` linie `clog`: rzuty drużyny z Trickami, `AttackedBy` (kwota, typ, atakujący), zmiany HP/temp HP i Tricków (próbkowanie 300 ms; łapie też DoT ze statusów), statusy (`AT_*` i od/na śledzonych), zabójstwa, tury, walki.
- `AttackedBy = 7` wrócił do `Core/Events.lua` (Gustav `Act1a_FOR_Courier.txt:54`). `at_clog` na białej liście mostu.
- VERIFY: `Osi.GetDisplayName` + `ResolveTranslatedString` dla nazw (inaczej nazwa z GUID).

## 2026-12-03: diagnostyka dla agenta `!at_diag`, `!at_snap`
- Nowy `Tests/Diag.lua`: `!at_diag on` (flaga `DiagAuto` w ModVars; po wczytaniu save'a sama włącza `at_clog` + `at_watch`), `!at_snap [opis]` (migawka postaci AT: poziomy, HP, KP, Zr/Cha, Tricki, broń w slotach, pasywki/spelle/statusy AT z turami, różnica od poprzedniej migawki). Automatycznie przy włączonej diagnostyce: kreator, wczytanie, awans (+ `at_sync`), respec, start/koniec walki.
- `CombatLog`: trafienie podaje ostatni skill atakującego.
- VERIFY: slot `Melee Offhand Weapon`; `GetLevel` w SE. Wzorce API Osiris w nagłówku pliku.

## 2026-12-03: manekin z nazwą
- Zgłoszenie autora: manekiny mają puste nazwy w dzienniku walki i dużo pustych linii (w zwykłych walkach tego nie ma). Przyczyna: vanillowy `Humans_Female_Teaser` (dc0bfbbe-…) nie ma `DisplayName` (sprawdzone w Shared `_merged.lsf` po konwersji).
- Nowy szablon `AT_TestDummy` (ad225e96-…, dziecko tamtego, sam `DisplayName`; wzór vanilla „Tadpole Supreme”), uchwyt EN „AT Test Dummy” / PL „Manekin AT”, `C.TEMPLATES.DUMMY` na nowy UUID. `check_mod`: DUMMY z naszego szablonu sprawdzany (rejestr UUID, `DisplayName`) zamiast WARN.
- Do sprawdzenia w grze: nazwa w dzienniku; czy puste linie znikły (hipoteza: to wpisy z pustą nazwą).

## 2026-12-03: most wykonał zaległą komendę
- Po `!at_bridge on` most wykonał `at_probe give` z 2026-12-02 01:10 (id `20261202-011031-203073b6`), który zostal w `AT_Cmd.json`. Wtedy odrzucony (spoza listy), ale odrzucone id nie trafialo do wykonanych; po dopisaniu `at_probe` do listy wykonal sie. Postac dostala `AT_Probe_CardShot`, `AT_Probe_CardShotBig`; zdjete przez most `at_probe remove` (2/2).
- Poprawka (`Mechanics/Bridge.lua`): `reject` zapisuje id do wykonanych (poza "powtorka id"). check_mod PASS, offline static PASS. Do builda przy wylaczonej grze.

## 2026-12-03: krótki łuk, ukryte nośniki rang (decyzje autora)
- Test nowej gry: z układem longbow ×2 + zapasowy longbow po sztylecie dochodziły 2 łuki (potwierdza: przepada tylko pierwsza grupa). **Decyzja autora: jeden łuk, krótki.** `EQP_CC_AT_ArrowTrickster`: `WPN_Shortbow` ×2 jako dwie pierwsze grupy (sprawdzony układ z testu 2025-11-25 22:49: jeden łuk), bez zapasowego. `C.TEMPLATES.LONGBOW` → `SHORTBOW` (`c5403c1d-…`, Shared `Weapon.txt:424`), `QoL_AutoEquip` szuka krótkiego łuku. CLAUDE.md zaktualizowany.
- **Decyzja autora: nośniki rang niewidoczne w pasywkach postaci.** `IsHidden` zamiast `Highlighted`: `AT_Lacerating_I` („Rozdanie”), `AT_Unlock_L2`, `AT_Sleight_I`, `AT_Unlock_L5`, `AT_PiercingRank_I`. Widoczne zostają opisy rang Mistrzostwo II/III. Test `S.BAL.PANEL` przepisany (nośniki ukryte). **Ryzyko:** ekran awansu na 1, 2, 4, 5, 8 może nie pokazywać tych skilli (pasywka ukryta); do sprawdzenia w grze, ewentualnie osobny opis w panelu.
- `S.CLASS.HOST_SYNC` FAIL w grze: `Ext.Require` wewnątrz funkcji testu. Przeniesione na górę pliku; `check_mod` ma nową regułę (wcięte `Ext.Require` = FAIL).
- Migawka: `KP nil` (`U.ArmorClass` nie czyta KP w grze) — do poprawy.

## 2026-12-03: nazwy wyboru A i Tarczy (decyzja autora, T3/T4)
- `AT_Tempo` = „Tempo” (było „Rytm”), `AT_Showman` = „Rytm” (było „Mistrz ceremonii”), `AT_ShieldOfTricks` = „Mistrz ceremonii” (było „Dym i lustra”), widoczna w pasywkach (nie ukrywamy). EN: Tempo / Rhythm / Master of Ceremonies.
- Opis wyboru A: wstęp RPG „Jak podtrzymujesz występ? Rytmem albo tempem.”, bez wzmianki o poziomie 9 (T2, T5).
- Zbiorcze poprawki po teście 2026-12-03 (lista i stan: `docs/TEST_2026-12-03_UWAGI.md`): kontenery bez `IsLinkedSpellContainer` (U5, ryzyko: VERIFY w grze), teleport z zapasem pozycji przy `UsingSpell` (U7), `!at_res` (U9), poprawki runnera (U2, U3, U11, U17, U19), `GainTemporaryHitPoints` w opisach (T6), `Resistances.AC` (U1).

## 2026-12-03: usunięty Strzał teleportujący (decyzja autora)
- Rzutu wroga przed teleportem nie da się zrobić w danych (typ Teleportation zawsze przenosi), więc autor: „usuwamy całkowicie teleport, i tak jest za dużo skilli”. Usunięte: `AT_Teleporting`, `AT_TELE_RESIST`, `AT_FIRST_SKILL`, lista `1427e7c6` (poz. 3), `Mechanics/Teleporting.lua`, `at_tele`, testy, ikona, model balansu. Poz. 3 bez nowego skilla (Tarcza + wybory A i B). Zostały nieużywane MEI `AT_Mark_*`/`AT_Door_*` (bez wpływu).
- Rozszczepiony: autor zostawia obecny model (skoki silnika, dopłaty po łańcuchu; tak samo w wersji old). Porażki testów na poz. 14/20 = teren (U17).
- 2026-12-03 (autor): w pasywkach widoczne tylko efekty bierne, nie skille do rzucenia. Ukryte także `AT_Mastery_II/III` (opis rang) i `AT_Bow` (Ukłon). Ryzyko Ukłonu: w vanilli brak ukrytej pasywki w `SelectPassives`; jeśli zniknie z wyboru na poz. 3, cofamy.
- 2026-12-03 (test autora, poz. 20): kontenery bez `IsLinkedSpellContainer` rozpadły się na osobne skille → flaga wraca (U5 otwarte). Mignięcie: zasięg 18 m na każdej randze (jak Mglisty krok). Strażnik mroku nie kasuje Tempa (decyzja autora). Wyparowanie: 1 Trick to koszt reakcji z danych (U15 zamknięte). Pula 9 na poz. 20 = jak w old (2+2+2+2 + mod).
- Animacje i efekty wszystkich spelli są 1:1 jak w wersji old (porównanie skryptem 56 spelli).

## 2026-12-03: ekran awansu, pasywki informacyjne (decyzja autora)
- Autor: „Tak, ale tylko przy awansie”. Nowe skille widać na ekranie awansu przez widoczne pasywki `AT_Info_*` (`Highlighted`, bez Boosts; nazwa, opis i ikona = uchwyty spella). Dodawane na poziomie skilla, zdejmowane na następnym (`PassivesRemoved`): `AT_Info_Lacerating` 1→2 (oba węzły poz. 1, też multiclass), `AT_Info_Volley` i `AT_Info_UmbralStep` 2→3, `AT_Info_Sleight` 4→5, `AT_Info_Aimed` i `AT_Info_Split` 5→6, `AT_Info_Piercing` 8→9. Nośniki rang (`AT_Unlock_*`, `AT_*_I`, `AT_Ranks_*`) zostają ukryte.
- Korekta autora: `AT_Mastery_II` i `AT_Mastery_III` znowu widoczne. Mistrzostwo II od 6, zdejmowane na 11 (gdy wchodzi III); Mistrzostwo III od 11 do końca („widać, dlaczego skille mają poziomy”). Cofa ukrycie Mastery z wpisu „usunięty Strzał teleportujący”.
- Test `S.BAL.PANEL` przepisany: Info_* i Mastery widoczne, bez Boosts, poziomy dodania/zdjęcia z progresji, Info_Lacerating w multiclass. check_mod PASS, offline static 1529 PASS (2 SKIP), build zainstalowany.
- **Ryzyko:** pasywka zdjęta przez `PassivesRemoved` na następnym poziomie może mignąć w panelu awansu jako „usunięta”; do sprawdzenia w grze.
- **Test autora zaraz po buildzie:** skille na ekranie awansu widać jako pasywki, nie jako akcje („to się nie klei”). Przyczyna: ramkę „Akcje” rysuje tylko `AddSpells` albo widoczna pasywka z `UnlockSpell`; nośniki są ukryte, a `AddSpells` dla rang odpada (`Osi.RemoveSpell` nie trzyma). Warianty: widoczne nośniki rang I zamiast `AT_Info_*` albo wzorzec Nightbringera (jeden spell na skill, R2). **Autor: duży problem, osobny czat, na razie odłożone.** `AT_Info_*` zostają w buildzie.
- **Animacje (autor):** zaakceptowane wszystkie propozycje A z `docs/ANIMACJE_PROPOZYCJE.md`. Kod po decyzji o ekranie awansu (przy przebudowie spelli zrobić razem).
- **Ekran awansu i rangi (autor):** opcja A, czyli jeden spell na skill (`AddSpells` raz) i jedna widoczna pasywka Mistrzostwo II (6) / III (11), wzmocnienia przez `HasPassive` w danych, `UnlockSpellVariant` kosztów i Lua. Najpierw próba na jednym skillu, potem pełna przebudowa razem z animacjami. Start po zamknięciu otwartych tematów.
- **Strażnik mroku bez Tempa (sprzątanie):** usunięte `cancelTempo` z planu przechwycenia, `Tempo.CancelNext`, `opts.cancelled` w `Tempo.Gain`, pole stanu `cancel`, `!at_tempo cancel`, licznik `tempoCancel`, komentarze w `Interrupt.txt`. Testy: zamiast „Strażnik kasuje” sprawdzają brak `CancelNext` i brak pola `cancelTempo`. check_mod PASS, offline static 1529 PASS, state 1142 PASS / 1 FAIL (`ST.DUMMY.SPAWN`: offline nie ma `Osi.CreateAt`, warstwa SE). Build zainstalowany. Symulacja `sim_klasa_v1_brzegowe.lua` poprawiona (FAIL 0), `sim_klasa_v1` FAIL 0. Wzmianki w historycznych docs bez zmian.
- Stan uwag z testu (autor): T1 zrobione, U21 działa, U10/U12/U16 przy następnym teście.
- **Test autora (build ze sprzątaniem Strażnika):** Mignięcie 18 m OK, Strażnik OK, Mistrzostwa widoczne, KP w migawce OK. Dwa błędy:
  - **Kontenery:** klik w Rozdanie/Salwę przed wyborem wariantu zaczynał celowanie samym kontenerem, który strzelał jak zwykły atak (Salwa: `GROUND:ExecuteWeaponFunctors(MainHand)`, Rozdanie: pusty pocisk; tak samo w starej klasie). Autor: „kontener bez ataku”. `AT_Lacerating` i `AT_Volley` (rangi II/III dziedziczą): `TargetConditions "Self() and not Self()"` (cel niemożliwy), Salwa bez `SpellProperties`; koszt na pasku zostaje. **Ryzyko (VERIFY w grze):** vanilla nie ma wzorca warunku „nigdy” (kontenery vanilli dziedziczą pierwszy wariant, np. Shared `Spell_Projectile.txt:440`); sprawdzić, czy lista wariantów się otwiera i czy klik w ziemię nic nie rzuca ani nie pobiera kosztu. Test `S.BAL.CONTAINER`.
  - **Ukłon:** wybór „Numer sceniczny” nie pokazywał akcji, bo `AT_Bow` była ukryta. Autor: widoczna (`Highlighted`, wzorzec vanilla inwokacji `OneWithShadows`, Shared `Passive.txt`). Wyjątek od zasady „w pasywkach tylko efekty bierne”.
  - check_mod PASS, offline static 1550 PASS, build zainstalowany.
- **Test autora:** kontenery bez ataku działają (lista wariantów, klik kontenerem nic nie rzuca), Ukłon pokazuje akcję w wyborze. Oba zamknięte.
- **Bis = Długi pokaz + Ukłon (decyzja autora):** pasywka `AT_LongShow` („Bis”) daje lekkie debuffy 3 tury i `UnlockSpell(AT_TakeABow)`; opis v3: „…trwają 3 tury zamiast 2. Zyskujesz też akcję Ukłon” (szczegóły Ukłonu w ramce akcji wyboru). Usunięta pasywka `AT_Bow` (stats, rejestr, lista wyboru B `a9d677f5`, opis z loca; nazwa Ukłonu zostaje, bo używa jej spell). `Bow.lua`: `M.PASSIVE = "AT_LongShow"`. Testy `C.BOW_QUICK`, `L3.BOW` sprawdzają Bis; nowy `S.BAL.BIS`. Wybór B: 3 opcje (Kurtyna, Oklaski, Bis) na 3/9/13, więc na 13 zostaje jedna pozycja. **Otwarte:** co z wyborem na 13 (pytanie do autora). check_mod PASS, offline static 1545 PASS, build zainstalowany.
- **Wybór B na 13 (autor):** wariant (a) jako okno z jedną opcją: `SelectPassives` na 13 zostaje, gra pokazuje tylko ostatni niewybrany numer (bez kodu). Odrzucone: Lua `Osi.AddPassive` (ryzyko save/respec, progresja poza danymi) i wszystkie 3 w `PassivesAdded` (podwójne wpisy). `docs/projekt_progresji.md` v4 zaktualizowany (wybór B z 3 opcji, Bis, bez Strzału teleportującego).

## 2026-12-03: przebudowa rang (opcja A) wycofana

Decyzja autora po teście w grze: powrót do ostatniego działającego builda (commit `fb2eb33`). Powody z testu: Szybkie sztuczki i Mignięcie zablokowane na 5 mimo zasobu, opóźnienie przy teleporcie, wątpliwy modyfikator do obrażeń w tooltipie Wymierzonego. Cała przebudowa (dane, Lua, testy, loca, dokumenty, plan) zapisana poza repo w `archiwum_przebudowa_rang/` (`opcjaA_2026-12-03.patch`, `PRZEBUDOWA_RANG_PLAN.md`); nic z niej nie trafiło do commita. Zainstalowany pak = `fb2eb33` (check_mod PASS, offline static PASS 1545).

## 2026-12-03: opisy skilli na ekranie awansu przez Tag (próba, poz. 1-2)

Autor: ukryć pasywki skilli w karcie postaci („Rozdanie” w Cechach charakterystycznych), zostawić je widoczne tylko przy awansie; na razie poziomy 1 i 2.
- Usunięte `AT_Info_Lacerating`, `AT_Info_Volley`, `AT_Info_UmbralStep` (staty, rejestr, progresja 1-3).
- Progresja: `Tag(AT_SKILL_LACERATING)` w Boosts poz. 1 (oba węzły), `Tag(AT_SKILL_VOLLEY);Tag(AT_SKILL_UMBRALSTEP)` w Boosts poz. 2. Tagi w `Public/…/Tags/<uuid>.lsx` (kategoria tylko `Code`; wzór MindWeaver), build: krok 2f lsx -> lsf.
- `ProgressionDescriptions.lsx`: wpisy z `ExactMatch "Tag(...)"` + `ProgressionId` (wzorzec: nasz opis zasobu `ExactMatch "ActionResource(AT_Tricks,2,0)"`; `Tag(...)` w ExactMatch jest w vanilli, ale tam tylko z `Hidden`). Nazwy i opisy = uchwyty spelli; Krok w mroku ma nowy opis h90d46c7a z „18 m”, bo opis z `[1]` wymaga DescriptionParams.
- check_mod: każdy `Tag(AT_...)` z Boosts progresji musi mieć definicję w Tags i ProgressionDescription dla tego węzła; nazwy tagów na liście wyjątków literałów Lua. Test `S.BAL.PANEL.TAG.*`, `S.BAL.PANEL.MULTI.TAG`.
- **Ryzyko (do testu w grze):** czy gra pokazuje opis dopasowany do Tag (vanilla ma takie wpisy tylko ukryte), czy wpis ma ikonę, czy tag nie pojawia się w karcie postaci.
- check_mod PASS, offline static PASS 1512, build zainstalowany.
- **Próba 4 (2026-12-04, autor):** wpis z Tag dostaje ikonę klasy (ProgressionDescription nie ma pola Icon; `Type` = nazwa klasy/typ boosta). Próba bez wzorca: `PassivePrototype "AT_Lacerating_I"` (ukryta pasywka z `AT_Icon_Lacerating`) na obu wpisach Rozdania, bez `Hidden`. Cofnięcie: przywrócić `archiwum_przebudowa_rang/ProgressionDescriptions_przed_proba4.lsx` (albo usunąć 2 linie `PassivePrototype`) i build.
- **Wynik próby 4 (autor):** z `PassivePrototype` wpis Rozdania przy awansie znika razem z ikoną (skill działa). Cofnięte do wersji z Tag (ikona klasy), build zainstalowany. Wniosek: `PassivePrototype` ukrywa wpis, zgodnie z vanillą.

## 2026-12-04: widoczne nośniki rang na poz. 1-2 zamiast Tag (próba 5)

Autor: spróbować wariantu, którego jeszcze nie było: widoczne pasywki z `UnlockSpell`, które rysują ramkę „Akcje” (wzorzec Bis/Ukłon, vanilla `OneWithShadows`). Stan przed próbą zapisany w commicie `1aaa593` (wersja z Tag).
- `AT_Lacerating_I` (poz. 1, oba węzły) i `AT_Unlock_L2` (poz. 2) dostały `Properties "Highlighted"` (wcześniej `IsHidden`). Nazwy i opisy bez zmian: „Rozdanie” oraz „Deszcz sztuczek i Mignięcie” (opis wskazuje Mistrzostwo II/III).
- Usunięte z poz. 1-2: `Tag(AT_SKILL_*)` w Boosts i 4 wpisy `ProgressionDescription` z `ExactMatch "Tag(...)"`. Usunięty uchwyt opisu Kroku z „18 m” (h90d46c7a, używał go tylko wpis z Tagiem). Definicje tagów w `Public/…/Tags/` zostały w paku jako nieużywane.
- Test `S.BAL.PANEL`: oba nośniki widoczne, poz. 1-2 bez Tagów, multiclass poz. 1 ma `AT_Lacerating_I`. check_mod PASS, offline static 1517 PASS, build zainstalowany.
- **Do sprawdzenia w grze:** (1) ramka „Akcje” na poz. 1 i 2 z ikonami skilli; (2) wpis w karcie postaci w „Cechach”; (3) awans na 6: jak ekran pokazuje zdjęcie nośników (`PassivesRemoved`), czy na pasku zostają tylko spelle rangi II.
- Cofnięcie: próba jest niezacommitowana, więc wystarczy `git restore` zmienionych plików (stan `1aaa593`) i build.
- **Wynik próby 5 (autor):** skille wchodzą jako akcje przy awansie, ale pasywki zostają w karcie postaci.
- **Próba 6:** `AT_Lacerating_I` i `AT_Unlock_L2` mają `Properties "IsHidden;ForceShowInCC"`. Wzorzec flagi `ForceShowInCC` bez `Highlighted`: GustavX `Passive.txt:657` (`TouchOfDeath`, z `UnlockInterrupt`) i `:276`. **Ryzyko:** vanilla nie łączy jej z `IsHidden`. Sprawdzić: ramka „Akcje” na 1-2 oraz brak wpisu w karcie postaci. check_mod PASS, offline static 1511 PASS.
- **Wynik próby 6 (autor):** z `IsHidden;ForceShowInCC` skille znikają z ekranu awansu (`IsHidden` wygrywa). Autor: powrót do wersji z Tagami (commit `1aaa593`); próby 5 i 6 cofnięte (`git restore`), build zainstalowany. Wniosek: ramkę „Akcje” rysuje tylko widoczna pasywka (wtedy jest też w karcie) albo `AddSpells`.

## 2026-12-04: rezygnacja z rang, nowy kształt skilli (decyzje autora, rozmowa; kod jeszcze nie ruszony)

Autor: „zdecydowałem o usunięciu rang”. Skille przez `AddSpells` (przy awansie widać je jako akcje), bez pasywek w karcie postaci. Wyjątek: Mistrzostwo.
- **Mistrzostwo I / II / III (poz. 5 / 7 / 11):** widoczna pasywka z `UnlockSpell`, sama jest nośnikiem rang **Gwoździa programu i Przetasowania** (jedyne skille z rangami). Mistrzostwo I daje oba skille jako akcje (próba 5: widoczna pasywka z `UnlockSpell` rysuje ramkę „Akcje”), II i III zdejmują poprzednie (`PassivesRemoved`) i odblokowują `_II`/`_III`. Znikają `AT_Ranks_II/III`. Przetasowanie schodzi z 4 na 5. Nazwa Mistrzostwa I do ustalenia. Ryzyko: wygląd zdjęcia widocznej pasywki na ekranie awansu (7, 11).
- **Rozdanie:** tylko obecna ranga I (rangi II i III usunięte; przedłużenie pokrywa Bis). Debuffy: Krwawienie, Trucizna, Podpalenie, Zguba. **Spowolnienie i Odsłonięcie usunięte z klasy.**
- **Deszcz sztuczek (Salwa):** 3 warianty = 3 pary DoT-ów (Krwawienie+Trucizna, Trucizna+Podpalenie, Krwawienie+Podpalenie), pełny Atut, koszt bez zmian (akcja + 2 triki). Żar i zguba usunięty. Każdy cel w obszarze dostaje 2-3 strzały (losowo), każda strzała ma osobne, zmniejszone obrażenia i osobny rzut k20 na jeden DoT z pary.
- **„Kubek” DoT-ów (wzorzec vanilla Oszronienie `MAG_FROST`, GustavDev `Status_BOOST.txt:5174`, `StackType "Additive"`, próg w `MAG_Frost_Passive`, `Passive.txt:1154`):** każdy nałożony debuff (Salwa i Rozdanie) dodaje tury do już trwającego; przy **4+ turach** DoT wchodzi na poziom II. VERIFY: czy `Additive` sumuje czas przy `Osi.ApplyStatus` z Lua (próba przed budową).
- **Mignięcie:** bez rang; kolejne użycia w turze za triki (mechanizm statusu jak dziś, na jednym spellu).
- **Przebicie:** tylko ranga I.
- **Szybkie sztuczki:** mechanika dopłaty 1/2/4/8 zostaje, statusy progów (`AT_QUICK_COST_*`, `_SHADOW_`, `_BOW_`, też `AT_STEP_USED_*`) dostają `DisablePortraitIndicator` (koszt widać na skillu, nie przy portrecie).
- **Detonator:** liczby z rozmowy przyjęte (cios 2k10 na debuff + Moc + pozostałe tiki; Bis dokłada 1 tik na DoT).
- **„Mój debuff” bez sprawdzania źródła:** wystarczy status `AT_` na celu (awans I→II, Moc, As w rękawie, Publiczność, Detonator). Usuwa niepewny odczyt `U.StatusSource`. Debuffy z vanilli: decyzja odłożona.
- Balans: autor świadomie nie martwi się spadkiem mocy na 6/11 („klasa i tak ma za dużo skilli jak na DnD”).
- **Kubek, doprecyzowanie (autor):** każdy udany debuff = +1 tura; **Bis** = jedno nałożenie więcej (+2 tury zamiast +1; dawne „3 tury zamiast 2” znika). Pierwsze nałożenie: 1 tura (z Bis 2). Kubek do 4 tur → **poziom wyżej i reset do 2 tur**, poziomy I–V, tik 1k4/2k4/3k4/4k4/5k4. Ciężej zbudować wysoki DoT pod Detonator (autor: świadomie). Technika: kubek liczy Lua (odczyt tur, nałożenie statusu poziomu z czasem), bez zależności od `Additive`. Salwa: 1k4 na strzałę bez premii, rzut k20 od 10 (55%).
- **Zguba (autor, wariant a):** ładuje kubek jak DoT-y (+1 tura, przy 4 skok na II z 2 turami), maks. II (−1k4 / −1k6 do ataku i rzutów obronnych); na II tylko odświeżanie. Nazwa Mistrzostwa I: „Mistrzostwo trików I”.

## 2026-12-04: przebudowa bez rang, zadanie 1 (rangi i progresja; docs/PRZEBUDOWA_BEZ_RANG.md)

- **Progresja:** skille przez `AddSpells` (nowe listy, uuid4 w `uuid_registry.md`): poz. 1 oba węzły `AT_Lacerating` (74e64130), poz. 2 `AT_Volley;AT_UmbralStep` (7d0ccb84), poz. 5 `AT_Split` (fd0f9cb3), poz. 8 `AT_Piercing_I` (4c8b5c63). Poz. 6 pusta.
- **Mistrzostwo trików I / II / III** (5 / 7 / 11, `Highlighted`): I = `UnlockSpell(AT_Aimed);UnlockSpell(AT_Sleight)` + kara -1 Gwoździa rangi I (z dawnego `AT_Unlock_L5`), II = `_II` obu (zdejmuje I na 7), III = `_III` obu (zdejmuje II na 11). Przetasowanie z 4 na 5. Nowe uchwyty Mistrzostwa I (h3b1e7c52, h5c8a2f17), opisy II/III w wersji 4 (tylko Gwóźdź i Przetasowanie). Ikona Mistrzostwa I tymczasowo `AT_Icon_Aimed` (brak `AT_Icon_Mastery_R1`).
- **Usunięte:** spelle `AT_Lacerating_II/III` (+12 wariantów), `AT_Volley_II/III` (+5, w tym Żar i zguba), `AT_UmbralStep_II/III`, `AT_Piercing_II`; nośniki `AT_Lacerating_I`, `AT_Unlock_L2`, `AT_Sleight_I`, `AT_Unlock_L5`, `AT_PiercingRank_I`, `AT_Ranks_II/III`, `AT_Info_*`; osierocone `AT_PIERCE_PINNED` i `AT_DREQ_EMBERBANE`; Tagi `AT_SKILL_*` (pliki `Public/…/Tags/`, Boosts, 4 wpisy `ProgressionDescription`, krok 2f `build.ps1`, reguła Tagów w `check_mod.py`); 24 nieużywane uchwyty loca (EN i PL).
- **Salwa:** pełny Atut (`AT_MOC_EV`, rejestr `moc: pelna`, opis v4); warianty Krwawa mgła i Zgnilizna bez zmian (zad. 2/3).
- **Mignięcie:** jeden spell; statusy `AT_STEP_USED_*`/`AT_STEP_SHADOW_*` wskazują `SpellId('AT_UmbralStep')` (spell i tak zablokowany po 1. użyciu do zad. 4).
- **Lua:** `DebuffRoll` bez promocji II i przedłużenia III Rozdania (`LACERATING_II_PASSIVES`, `LACERATING_III_*`, `ExtendMine` usunięte), bez pakietu `AT_DREQ_EMBERBANE`; `UmbralStep.SPELLS` i `Watch.STEP_RANK` = sam `AT_UmbralStep`. `TurnCounter` bez zmian (Przetasowanie III dalej z flagi rejestru na `AT_Sleight_III`).
- **check_mod R7:** wyjątek dla `AT_Mastery_*` (poz. 5 ma ramkę Mistrzostwa obok `AddSpells(AT_Split)`, jak w specyfikacji). Usunięty w zad. 2 (Rozszczepiony na poz. 4).
- **Testy:** `S.BAL.PANEL` (AddSpells na 1/2/5/8/10/20 i multiclass, brak Tagów, Mistrzostwo I/II/III: widoczne, `UnlockSpell`, poziomy i `PassivesRemoved`, poz. 6 pusta, usunięte wpisy), `S.CLASS.RANKS`, `ST.SYNC.EXPECTED`, `S.EXTRA.REG.RANKS`, `S.P3N.STEP`, `S.P4N.PIERCING` i inne odwołania do rang. check_mod PASS, offline static 1184 PASS / 0 FAIL, state 1133 PASS / 1 FAIL (znany `ST.DUMMY.SPAWN`).
- **VERIFY w grze:** (1) poz. 5: dwie ramki „Akcje” (Mistrzostwo I + Rozszczepiony) i ich wygląd; (2) zdjęcie widocznego Mistrzostwa przy awansie na 7 i 11 (czy na pasku zostają tylko `_II`/`_III`); (3) ramki `AddSpells` na 1, 2, 8; (4) kara -1 Gwoździa znika na 7.
- **Rozszczepiony na poz. 4 (autor, 2026-12-04):** `AddSpells` z `AT_Split` przenosimy z poz. 5 na 4, więc na 5 zostaje jedna ramka „Akcje” (Mistrzostwo I). Wyjątek R7 dla `AT_Mastery_*` w `check_mod.py` z Zadania 1 do usunięcia, jeśli nie jest już potrzebny. `AT_Split_Track` razem ze skillem na 4.

## 2026-12-04: przebudowa bez rang, zadanie 2 (debuffy, kubek, Detonator, Bis; docs/PRZEBUDOWA_BEZ_RANG.md)

- **Usunięte:** Spowolnienie i Odsłonięcie (`AT_SLOWED_I/II`, `AT_EXPOSED`, `AT_DREQ_SLOW/EXPOSE`, warianty `AT_Lacerating_Slow/_Expose`, rodziny, priorytety Rozszczepionego, `FREE_REFRESH`, Okulawienie Rozszczepionego `Split.SLOW`). Rozdanie = 4 warianty. Salwa: Krwawa mgła = samo Krwawienie, Zgnilizna = sama Trucizna (zestawy zad. 3).
- **Poziomy:** DoT-y I–V (`AT_{BLEEDING,POISONED,BURNING}_III..V` nowe, tik 1k4..5k4, każdy poziom zdejmuje niższe), Zguba I–II. Rejestr: `rodziny_debuffow` ma `poziomy` (lista statusów), `split_priorytet`, `dot.typ`; kość tiku = numer poziomu (pola I/II/kosc_* usunięte).
- **Kubek (Lua, `Mechanics/DebuffRoll.lua`, VERSION `cup1`):** `DR.Cup(level, turns, add, maxLevel)`: brak = I na `add` tur (1, z Bis 2); jest = +`add`; suma ≥ 4 i poziom < max → poziom +1 na 2 tury; na max (V / II) maks. 4 tury. Czas jawnie przez `Osi.ApplyStatus` (bez `Additive`). Odczyt tur jak Detonator (`PickTurns`, min przy rozbieżności); status jest, tur nie da się odczytać → 1 (`TURNS_UNREAD`). Pamięć `pending` 1500 ms (odroczone nałożenia i serie strzał w jednej klatce).
- **API dla zad. 3:** `DR.CupApply(caster, target, famId, {dc = 10, advantage = false, why = "..."})` → wynik `Decide` (items, apply, lost, roll). Bis liczy się sam (`DR.AddFor` → `LongShow.Add`). Statusy wyniku `AT_DROLL_FAIL_07..09` dodane (DC 10).
- **Bis:** +2 tury zamiast +1 (nowy debuff 2 tury); przedłużanie po `StatusApplied` usunięte. Opis EN/PL zmieniony.
- **„Mój debuff” bez źródła:** sam `HasStatus` (DebuffRoll, Detonator, Splitting).
- **Detonator:** tiki wg poziomu (kości = poziom × tury), `TICK_MAX` 20, statusy `AT_DETO_TICK_*_1..20`. „Bis +1 tik” nie osobno (Bis daje tury w kubku).
- **Przebicie:** debuff przez kubek bez k20 (`noRoll`), czyli 1 tura albo +1 (wcześniej 2 tury / II) — decyzja samodzielna, najbliżej specyfikacji.
- **Rozszczepiony:** bez bazowego Okulawienia: 1. cel i skok bez przeniesienia nie rzucają k20; przeniesienie po poziomach rodziny.
- **Rozszczepiony na poz. 4 (dodatek):** `AddSpells(fd0f9cb3…)` i `AT_Split_Track` na poz. 4 (rejestr: `AT_Split`, `_Hop*`, `_Track` poziom 4); poz. 5 = sam Mistrzostwo I. Wyjątek R7 dla `AT_Mastery_*` w `check_mod.py` usunięty. `docs/projekt_progresji.md` nadal mówi „poz. 5: Rozszczepiony” (zmiana progresji poza zakresem zadania).
- **Testy:** kubek (tabela, sekwencje, Bis, cap), `ST.DROLL2.NO_SOURCE`, Detonator (poziomy, TICK_MAX), Splitting (przeniesienie bez Okulawienia), live: `L5.LONGSHOW` = Bis w kubku, `famOn` po poziomach.
- **VERIFY w grze:** (1) ponowne `ApplyStatus` tego samego statusu z innym czasem ustawia nowy czas (kubek); (2) odczyt tur po skoku poziomu; (3) napisy `AT_DROLL_FAIL_07..09`; (4) Rozszczepiony bez debuffu na 1. celu; (5) `StatusRemoved` czyści pamięć `pending`; (6) panel poz. 4 (Szybkie sztuczki + Rozszczepiony) i poz. 5 (sam Mistrzostwo I).

## 2026-12-04: przebudowa bez rang, zadanie 3 (Salwa / Deszcz sztuczek; docs/PRZEBUDOWA_BEZ_RANG.md)

- **Dane:** 3 warianty `AT_Volley` = 3 pary DoT-ów: Krwawa mgła `AT_Volley_BloodMist` (Krwawienie + Zatrucie), Zgnilizna `AT_Volley_Rot` (Zatrucie + Rozżarzenie), **Krwawy żar** `AT_Volley_Embers` (Krwawienie + Rozżarzenie, nowy; uchwyty h556b6d75, hec53ee46). Ikona Krwawego żaru tymczasowo `AT_Icon_Volley_EmbersBane` (pomarańczowa, po usuniętym Żarze i zgubie). 1. strzała w `SpellSuccess`: `DealDamage(1d4,Piercing)` bez premii (bez `AT_SkillBonus`), funktory broni zostają, Moc `AT_MOC_EV` raz na cel, na końcu zadanie `AT_VREQ_<PARA>`. Usunięte `AT_DREQ_BLOODMIST/ROT`; nowe `AT_VREQ_BLEED_POISON/POISON_BURN/BLEED_BURN` i `AT_VOLLEY_SHOT_2/3` (`OnApplyFunctors DealDamage(1d4,Piercing)`, wzorzec `AT_MOC_DMG`).
- **Lua `Mechanics/Volley.lua` (`-- OWNS: Volley`, VERSION `volley1`):** `StatusApplied(AT_VREQ_*)` → 2 albo 3 strzały (`Ext.Math.Random(2,3)`), każda wybiera losowo DoT z pary, strzała k ≥ 2 nakłada `AT_VOLLEY_SHOT_k`, każda woła `DR.CupApply(..., {dc = 10, advantage = false, why = "volley#k"})`. Strzały co 600 ms (napis wyniku k20 nie zlewa się; cała seria 1200 ms < pamięć kubka 1500 ms, odstęp > `STAGGER_MS` 350). Runner testów: bez odstępu. Komenda `!at_volley` (liczniki, ostatni plan, `force n a b c`) na białej liście mostu.
- **DebuffRoll:** bez pakietów Salwy i bez `NO_ADVANTAGE` (Rozdanie dalej 2×k20 od 7). Opis napisu wyniku k20 (h6622c265 v3): Rozdanie od 7, strzała Deszczu sztuczek od 10.
- **check_mod:** `OWNS_DATA['Volley']` (strzały w danych = `AT_VOLLEY_SHOT_*` nakładane z danych albo >1 `DealDamage` / `SpawnExtraProjectiles` w spellach `AT_Volley*`), reguła wariantów Salwy: jedno `AT_VREQ_*` na końcu `SpellSuccess`, `HELPER_STATUS_RE` + `VREQ_*`, `VOLLEY_SHOT_*`.
- **Loca EN/PL:** opis Salwy v6, Krwawa mgła i Zgnilizna v4, Krwawy żar v1 („2 lub 3 strzały po 1k4, każda może nałożyć jeden z DoT-ów pary, k20 od 10”).
- **Decyzje samodzielne (najbliżej specyfikacji):** (1) dodatkowe strzały nie rzucają na trafienie (trafienie rozstrzyga rzut Salwy na cel); (2) martwy cel = koniec strzał bez obrażeń; (3) funktory broni (`ExecuteWeaponFunctors`) tylko na 1. strzale; (4) nazwa „Krwawy żar” / „Blood Embers”; (5) Krwawa mgła i Zgnilizna zachowują nazwy i ikony, zmieniają pary.
- **Testy:** nowy `Tests/Cases/VolleyCases.lua` (static: dane, 3 różne pary, plan 2/3 i przycięcie, rozkład RNG ~50%, odstępy; state bez gry: strzały, obrażenia 2./3., DC 10 bez ułatwienia, kubek z Bis, martwy cel; state na manekinie i live `L2.VOLLEY3` w grze). Przeniesione/usunięte stare przypadki Salwy z `DebuffRollCases.lua`; dopasowane `S.BAL.A6`, `ST.BAL.B18`, `S.EXTRA` (PACKS 4, Salwa 3 warianty), `S.P4N.TARGETS`, `L2.VOLLEY` (9 wymuszonych k20), `sim_klasa_v1.lua` (1k4).
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS, offline static 1258/0 FAIL, state 1143/1 FAIL (`ST.DUMMY.SPAWN`). `sim_klasa_v1` 3 FAIL i `_brzegowe` 8 FAIL — wszystkie z Zadania 2 („mój debuff” bez źródła, Detonator `PlanTicks`), nie z Salwy; do przeglądu w głównej sesji.
- **VERIFY w grze:** (1) `AT_VOLLEY_SHOT_2/3` z czasem 0 zadaje obrażenia i liczba w dzienniku walki; (2) `Ext.Math.Random(2,3)` daje oba wyniki; (3) napisy k20 3 strzał co 600 ms czytelne nad głową; (4) kubek przy 3 strzałach na tę samą rodzinę (pamięć `pending`, np. I/1 → I/2 → I/3); (5) ikona i tooltip Krwawego żaru w kontenerze; (6) Moc raz na cel.

## 2026-12-04: przebudowa bez rang, zadanie 4 (Mignięcie i ukryte statusy kosztów; docs/PRZEBUDOWA_BEZ_RANG.md)

- **Mignięcie (wariant b):** `AT_UmbralStep` bez blokady po użyciu (`RequirementConditions` = tylko `AT_AIMED_ROOTED`). 1. użycie w turze = akcja dodatkowa (`UseCosts` bez zmian); po nim Lua nakłada `AT_STEP_USED_1` (wariant: akcja dodatkowa 0, +2 triki), który zostaje do końca tury, więc każde następne użycie kosztuje 2 triki, bez limitu. Cień jak dotąd dla 2. użycia: `AT_STEP_SHADOW_1` (+1 trik). Zasięg 18 m bez zmian.
- **Usunięte:** `AT_STEP_USED_2/3`, `AT_STEP_SHADOW_2` i ich 4 uchwyty loca (h138db3a2, h594af372, h0e489476, hc83670a0, EN i PL). Opis Mignięcia (hbee4b46c v3) i statusu `AT_STEP_USED_1` (h209fcf63, h9ee7be95 v3) zmienione w EN/PL.
- **`DisablePortraitIndicator`:** dodane do `AT_QUICK_COST_0/1/2/4/8` i `AT_STEP_USED_1` (`AT_QUICK_SHADOW_*`, `AT_QUICK_BOW_*`, `AT_STEP_SHADOW_*` miały już). Mechanika Szybkich sztuczek bez zmian.
- **Lua `Mechanics/UmbralStep.lua`:** `M.USED` = jeden próg, `M.NextCost(n, shadow)`, `M.EXTRA_COST = 2`; status nakładany tylko przy 1. użyciu; liczba użyć w turze tylko w pamięci (dziennik, `!at_step`). `Tests/Watch.lua`: `W.STEP_RANK` → `W.STEP`, oczekiwany koszt 2./kolejnych = 2 triki (cień 1), bez akcji dodatkowej.
- **check_mod:** `QUICK_COST_\d+` i `STEP_USED_\d+` w `HELPER_STATUS_RE` (flagi bez UI, w tym `DisablePortraitIndicator`); nowa reguła Mignięcia (brak `AT_STEP_*` w `RequirementConditions`, `UseCosts` = `BonusActionPoint:1`, progi tylko `AT_STEP_USED_1` + `AT_STEP_SHADOW_1`, warianty +2 / +1 w cieniu); `OWNS_DATA['UmbralStep']` = `AT_STEP_USED_[0-9]+`.
- **Testy:** `S.P3N.STEP` (bez blokady, warianty, usunięte progi), nowy `S.P3N.COST_HIDDEN` (15 statusów kosztu), `ST.P3N.STEP` (koszt, 10 użyć bez limitu), `ST.EXTRA.STEP`, `ST.WATCH.STEP.*` (2/0/0, cień 1/0/0, Ukłon i Szybkie sztuczki bez wpływu), live `C2.STEP` (1. użycie BAP, 2. i 3. po 2 triki, 3. przy BAP = 0, reset w nowej turze).
- **Decyzje samodzielne:** (1) nazwy `AT_STEP_USED_1`/`AT_STEP_SHADOW_1` zostają (mniej zmian w testach i Watch), choć jest jeden próg; (2) Ukłon nie zeruje 2 trików kolejnych Mignięć (Mignięcie poza listą `TRICKS`, jak było); (3) Szybkie sztuczki nie dotyczą Mignięcia (poza `QUICK`, jak było).
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS, offline static 1279/0 FAIL, state 1145/1 FAIL (`ST.DUMMY.SPAWN`), też `--level 2`. `sim_klasa_v1`: te same 3 FAIL co po zad. 3.
- **VERIFY w grze:** (1) 2., 3., 4. Mignięcie w turze bez akcji dodatkowej, po 2 triki (w cieniu 1), tooltip pokazuje koszt; (2) brak ikony statusów progów przy portrecie (Szybkie sztuczki i Mignięcie), a koszt na pasku się zmienia; (3) `!at_step` pokazuje liczbę użyć; (4) reset na początku tury.

## 2026-12-04: pakiet „bez rang” zebrany (główna sesja)
Zadania 1–4 z `docs/PRZEBUDOWA_BEZ_RANG.md` wykonane w osobnych sesjach i sprawdzone (diff, check_mod, testy). Symulacje `sim_klasa_v1*` dopasowane do nowych zasad: debuff `AT_` innego źródła się liczy, debuff spoza AT (vanilla) nie; Odsłonięcie/Spowolnienie zastąpione Zgubą/Krwawieniem; `TICK_MAX` 20. `docs/projekt_progresji.md`: dopisana wersja 5. check_mod PASS, static 0 FAIL, state tylko `ST.DUMMY.SPAWN`, symulacje FAIL 0.

## 2026-12-04: audyt kodu, poprawki A1–A7 (`docs/AUDYT_2026-12-04.md`)
- **A1 (decyzja autora): próba Card usunięta.** `probe.spells` w rejestrze = `[]`; `AT_PROBE_Card.txt` (stats_src i Generated) oraz szablony `1d62a4ba…`, `7421b3ba…` przeniesione do `backup/proba_card_2026-12-04/` (poza gitem). `uuid_registry.md`: oba UUID oznaczone jako usunięte. Czysty klon nie pada już na `check_mod` (literały `AT_Probe_CardShot*`).
- **A2: `build.ps1 -Release` odrzuca build z próbą** (krok 0d: `AT_PROBE_*.txt` w stats_src, szablony `AT_Probe_*`, niepusty `probe.spells`). Build testowy pakuje próby jak dotąd.
- **A3 (decyzja autora): `AT_Interrupt_Vanish` celowo bez `InterruptWhileInvisible`.** W ukryciu/niewidzialności Znikający łucznik nie pyta o przerwanie. Nie zgłaszać jako błąd.
- **A4 (decyzja autora): opis Szybkich sztuczek** (h962cc0f1 v4, EN/PL, `Passive.txt` `;4`): zamiast „widać na portrecie” → dopłata widoczna w koszcie zdolności na pasku. Statusy `AT_QUICK_COST_*` zostają ukryte.
- **A5 (decyzja autora): AutoEquip bez flagi „raz na postać”.** Próba po każdym kreatorze i respecu (ma broń dystansową = nic). Log wyniku każdej próby i liczby postaci po kreatorze. Autor: w nowej grze łuk i tak się nie zakłada (log z 2026-12-03 ma tylko respec Lae'zel „brak łuku”, kreator bez wpisu) → **VERIFY w grze:** po kreatorze w `AT_ScriptLog.txt` są linie `AutoEquip: koniec kreatora, druzyna: N` i `AutoEquip: … (kreator) -> <wynik>`.
- **A6: `.gitattributes`**: pliki generowane (`Stats/Generated/**`, `Registry.lua`, `ProgressionData.lua`, `BuildInfo.lua`) z `eol=lf` (świeży klon z autocrlf dawał DIFF w `gen_registry --check`).
- **A7:** log Wielkiego finału „potem 1/4/8” (było 1/2/4/8; kod bez zmian).
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS, static 1277/0 (2 sprawdzenia próby mniej), state 1145/1 (`ST.DUMMY.SPAWN`).

## 2026-12-04: audyt, decyzje autora do sekcji B (`docs/AUDYT_2026-12-04.md`)
- **B1 Detonator + Bis („+1 tik na DoT”):** na razie do zrobienia (`docs/AUDYT_DO_ZROBIENIA.md` pkt 6), razem z B6. Do tego czasu kod bez zmian (Bis działa tylko przez tury w kubku).
- **B2 Przebicie:** debuff **z rzutem k20** (ma nie wchodzić za każdym razem). Cofa `noRoll = true` z `Piercing.lua:39` (decyzja sesji `:2602`). Próg/ułatwienie do ustalenia z autorem przed kodem.
- **B3 Salwa:** **każdy strzał ma rzut na trafienie** (także 2. i 3.). Cofa decyzję sesji `:2617` w tej części. Pozostałe dwie decyzje sesji (efekty broni tylko na 1. strzale, martwy cel kończy serię) — do potwierdzenia przez autora.
- **B4 Mignięcie:** **Ukłon zeruje dopłatę** (zdejmuje `AT_STEP_USED_1`, następne Mignięcie znów za akcję dodatkową). Cofa decyzję sesji `:2628`.
- **B5 Strażnik mroku:** **bez sprawdzania źródła debuffu** (jak reszta klasy: „mój debuff” = sam status `AT_` z listy). Limit 2 przechwyceń na walkę bez zmian. Usunąć `U.StatusSource` z `Sentinel.lua` (`removeMine`), użyć `DR.HasMine`.
- **B6 Rozszczepiony (przeniesienie debuffu 2×k20 od 7):** później, do decyzji razem z Detonatorem (B1).

## 2026-12-04: audyt, wdrożenie decyzji B2–B5 (`docs/AUDYT_2026-12-04.md`)
- **B2 Przebicie (autor):** losowy debuff po oblanym rzucie na Siłę ma **rzut k20 od 10 bez ułatwienia** (jak strzała Salwy). `Piercing.lua`: `M.DC = 10`, `RollAndApply(..., {dc = 10, advantage = false})` (bez `noRoll`, z napisem wyniku k20). Loca: opis Przebicia `hfdb6380…` v5, napis rzutu triku `h6622c265…` v4 (EN/PL). Testy: `ST.P4N.PIERCE_PICK` (DC, sukces 10, porażka 9 jedną kością), `ST.EXTRA.PIERCING.CUP`, live `L4.PIERCE` wymusza k20 = 20 (komplet efektów przy oblanym rzucie). Opcja `noRoll` w `DebuffRoll` zostaje (nikt jej już nie używa; testy kubka).
- **B3 Salwa (autor):** 2. i 3. strzała **rzucają na trafienie w Lua** (opcja B z rozmowy; ukryty spell i spell z wieloma pociskami odrzucone: animacje na każdy strzał / wskazywanie celów po kolei). Rzut: k20 + mod. Zręczności + premia z biegłości (z poziomu postaci, **bez magii łuku**) przeciw KP celu (`U.ArmorClass`); 20 = trafienie krytyczne (`AT_VOLLEY_SHOT_CRIT`, 2k4), 1 = pudło; **KP nieczytelne = 13** (zapas, ostrzeżenie w logu, licznik `acFallback`). Pudło: bez obrażeń i bez k20 triku. Napisy nad celem `AT_VOLLEY_TXT_HIT/_CRIT/_MISS` (Trafienie / Trafienie krytyczne / Pudło; liczby rzutu tylko w logu), bez efektu wbicia strzały. K20 triku po napisie trafienia z odstępem `STAGGER_MS`. Obszar bez zmian (promień 3 m, autor). Funktory broni: zostają tylko na 1. strzale (dane Salwy bez zmian; autor: skille prawie nie korzystają z obrażeń broni). Martwy cel kończy tylko swoją serię, inne cele w okręgu dostają swoje strzały (jak było). `Volley.lua` VERSION `volley2`, `M.HitRoll`, `M.AttackBonus`, `M.ForceHits`, `!at_volley hits a b`; `Util.lua`: `U.CharacterLevel`, `U.ProficiencyBonus`. Nowe uchwyty loca: hdd90f5c9 (Trafienie), hae269089 (Pudło), h539baf99 (Trafienie krytyczne), hb5843b96 (opis napisu); opisy Salwy v7 i wariantów (v5, v5, v2). `check_mod`: `OWNS_DATA['Volley']` łapie też `AT_VOLLEY_TXT_*` i `_CRIT` nakładane z danych. Testy: `S.VOLLEY3.HITROLL`, `S.VOLLEY3.PROF`, `ST.VOLLEY3.SHOTS.{TXT3,HITROLL,MISS,CRIT,MISS_CUP,AC_FALLBACK}`, testy na manekinie i live z `ForceHits({20, 20})`.
- **B4 Mignięcie (autor, zmiana decyzji):** **bez zmian** — Ukłon nie dotyczy Mignięcia. Powód: Ukłon sam kosztuje akcję dodatkową, więc reset do „następne Mignięcie za akcję dodatkową” zwykle blokowałby Mignięcie za 2 triki. Kod i loca bez zmian.
- **B5 Strażnik (autor):** „mój debuff” bez źródła: `removeMine` przez `DR.HasMine` (zdejmuje każdy status z `R.myDebuffs`, bez `U.StatusSource`). Limit 2 przechwyceń na walkę bez zmian. Usunięty martwy kod rang: `M.Rank`, `UNLIMITED`, `PER_ROUND`, `NewRound` + `TC.Subscribe("TurnStart")`, pole `roundUses`; `M.COSTS = {2, 4}`, `M.Plan(usesBefore)`. Test `ST.EXTRA.SENTINEL.NO_SOURCE` (zdjęte tylko statusy AT, `StatusSource` nie wołany), `NO_RANK_CODE`; `Tests/Watch.lua` i live `L4.SENTINEL` dopasowane.
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS, static 1283/0 FAIL, state 1153/1 FAIL (`ST.DUMMY.SPAWN`, znany), też `--level 2`; `sim_klasa_v1` i `_brzegowe` FAIL 0.
- **VERIFY w grze:** (1) `U.ArmorClass` czyta KP (log `volley#k: trafienie … przeciw KP N`, bez „(zapas)”; licznik `acFallback` w `!at_volley`); (2) `U.AbilityModifier(Dexterity)` i poziom postaci dają poprawną premię (porównać z kartą postaci); (3) napisy Trafienie/Pudło/Trafienie krytyczne nad celem nie zlewają się z wynikiem k20 triku; (4) `AT_VOLLEY_SHOT_CRIT` zadaje 2k4; (5) Przebicie: napis k20 nad celem, debuff tylko przy ≥ 10.

## 2026-12-04: audyt, C5, D1–D11, E (`docs/AUDYT_2026-12-04.md`)
- **Decyzje autora:** (1) wydanie **bez logów w konsoli**, diagnostyka odłączalna; (2) gracz widzi zdarzenia skilli **w dzienniku walki**, nawet 40 wpisów z jednego skilla; (3) obrażenia broni na skillach **odłożone** („klasa ogólnie za mocna”, `docs/AUDYT_DO_ZROBIENIA.md`); (4) C5: status dopłaty Mignięcia nie może zostać po wczytaniu.
- **C5:** `UmbralStep.ResetOutOfCombat()` przy `LevelGameplayStarted` (+2500 ms): członkowie drużyny AT poza walką z `AT_STEP_USED_1` → `M.Reset`. Test `ST.P3N.STEP_LOAD`.
- **D1:** „mój debuff” tylko w `DebuffRoll` (`HasMine`/`HasAnyMine`); Detonator, Splitting, Sentinel wołają DR. **D2:** Detonator filtruje statusy na wejściu, `Refresh` z debounce per cel. **D3:** router statusów w `Core/Events.lua`: `Events.OnStatus(kind, filtr, fn)` (nazwa, lista, zbiór, `{prefix=}`), lookup per nazwa z cache; wszystkie mechaniki przeniesione, `Events.On("StatusApplied")` tylko diagnostyka. Test `S.CORE.STATUS_ROUTER`.
- **D4:** `U.PVGetMany`; TurnCounter, Tempo, Shield czytają/zapisują ModVars jednym kopiowaniem stanu. **D6:** cache `U.IsArrowTrickster` (czyszczony przy `LevelGameplayStarted`, `CharacterCreationFinished`, `U.ForgetAT`). **D7:** `Shield.Observe` wychodzi od razu przy niezmienionej puli. **D9:** `DR.ClearMemory`, `Audience.ClearMemory`, `Volley.last` czyszczone przy końcu walki i wczytaniu.
- **D5 (wydanie bez diagnostyki):** `gen_buildinfo.py --release [--out]` → `BuildInfo.release`; `Core/Log.lua`: `Log.Enabled()`/`SetEnabled`, w wydaniu Info/Warn/Error/File nic nie robią (konsola i pliki); dzienniki TurnCounter i Tempo za `Log.Enabled()`, Tempo zapisuje z opóźnieniem 2 s zamiast przy każdym zdarzeniu. `BootstrapServer.lua`: most i `Tests/` ładowane tylko gdy `release ~= true`. `build.ps1 -Release`: w stagingu `BuildInfo` z `--release`, usunięte `Tests/` i `Mechanics/Bridge.lua`, sprawdzenie listy paka. Test `S.CORE.RELEASE_GATE`.
- **D5, dziennik walki — nie wdrożone:** wpis statusu bez `DisableCombatlog` jest w grze pusty (2026-11-28 16:19), więc zdjęcie flagi z `AT_DROLL_*`/`AT_VOLLEY_TXT_*` nic nie da. Przeniesione do `docs/AUDYT_DO_ZROBIENIA.md` (próba w grze + decyzja autora).
- **D8 atrapa offline:** nieznane `Osi.X` = FAIL przebiegu („FAIL atrapy (D8)”), ModVars zwracają kopie, `Ext.Entity.Subscribe` trzyma i woła subskrypcje, `Ext.Utils.IsOfflineMock`; `ST.DUMMY.SPAWN` offline = SKIP (był znany FAIL).
- **D10 `check_mod`:** nowe reguły Lua: `-- OWNS:` w 1. linii pliku `Mechanics/` (wyjątek `LUA_NO_OWNS`: ShadowArcher), `RegisterListener` tylko w `Core/Events.lua`, zakaz `Events.On("StatusApplied/Removed")` w mechanikach, globalne przypisania i funkcje bez `local`, `Osi` przy ładowaniu pliku. Sprawdzone plikiem-pułapką (6/6 FAIL), kod klasy PASS.
- **D11 `gen_registry.lua()`:** klucze będące słowami kluczowymi Lua jako `["end"]`, znaki sterujące jako `\ddd`, `inf`/`nan` = błąd generatora. Wynik generowanych plików bez zmian (`--check` 0 różnic), przypadki brzegowe sprawdzone przez lupa.
- **E:** usunięte `AT_MOC_HALF_EV` (status, rejestr, `Power.EV`; połowa Mocy zostaje dla odbić Rozszczepionego przez `Power.Apply`), `Splitting.Hooks`/`callHook`, `Detonator.LIMIT`, `U.CharactersNear`; 10 nieużytych ikon → `art/icons/_nieuzywane/` (git mv; atlas przebuduje się przy buildzie, do tego czasu WARN w `check_mod`); `cleanup` w `Tests/Cases/Mechanics.lua` zeruje też `Volley.Force/SetRng/ForceHits`; poprawione komentarze (Power, Spell_Zone, TurnCounter „poz. 4”, Audience, Events KilledBy, Bridge, Bootstrap „Bis”, `uuid_registry.md` L5 Split = poz. 4, osierocony nagłówek `Passive.txt`). Zostawione (zmiana struktury, nie sprzątanie): Shield „tiers”, stałe tylko dla testów, `Volley.PAIRS`/`DR.PACKS` z rejestru, Sentinel w ModVars, szyny `TC`/`Tempo.Subscribe`. Dodatkowo `C.STAGGER_MS` w `Core/Constants.lua` (DebuffRoll, Showman, Sentinel; Showman bez `require` DebuffRoll).
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS (10× WARN ikon do buildu), static 1282/0 FAIL/2 SKIP, state 1154/0 FAIL/3 SKIP, `sim_klasa_v1` i `_brzegowe` FAIL 0. Bez buildu, mostu i commita.
- **Dziennik walki (autor, 2026-12-04, po audycie):** „zostawmy jak jest” — wyniki nad głową celu, bez prób z dziennikiem walki. Wpis w `docs/AUDYT_DO_ZROBIENIA.md` zamknięty.

## 2026-12-04: audyt, reszta (B1, B6, Strażnik, C1, C3, E; `docs/AUDYT_2026-12-04.md`)
- **Decyzje autora (pytania z wariantami):** B1 bez „+1 tiku Bisa” w Detonatorze; B6 przeniesienie debuffu na odbicie Serii = k20 od 10 bez ułatwienia; Strażnik mroku **zostaje** (przechwycenie zdejmuje wszystkie moje debuffy z atakującego); C1 zabezpieczyć w kodzie; C3 zabójstwo ciosem Detonatora liczy się do Publiczności (+3 i +1); E: martwy kod i stałe testowe, PACKS/PAIRS z rejestru, Strażnik w ModVars płasko, komenda `at_piercing`; szyny `TC.Subscribe`/`Tempo.Subscribe` zostają (opisane).
- **B1 zamknięte bez zmian w kodzie:** Bis działa tylko przez kubek (+2 tury zamiast +1, więc pośrednio podnosi tiki Detonatora: kości = poziom × tury). Decyzja z rozmowy „Bis dokłada 1 tik na DoT” (wpis „rezygnacja z rang”, punkt Detonator) **wycofana**. Opis Detonatora nie wspominał Bisa.
- **B6:** `Splitting.lua` `rollDebuffs` → `RollAndApply(..., {dc = M.CARRY_DC (10), advantage = false})`; usunięta martwa gałąź „szkic bez `VERSION`”; `M.RollDebuffs` dla testów. Loca: opis Serii `ha7c45840` v5 i napis rzutu triku `h6622c265` v5 (EN/PL). Test `ST.SPLIT2.CARRY_DC`.
- **Strażnik:** bez zmian w zachowaniu (opis `h0e175ebd`/`h88ddba84` zgodny). Autor świadomie zostawia konflikt z Detonatorem jako koszt przechwycenia.
- **C1:** `Power.lua`: statusy z `M.FRESH` (`AT_PRONE`) liczą się do Mocy dopiero, gdy ich `StatusApplied` przyszło ≥ `M.FRESH_MS` (500) wcześniej; brak zapisu = świeży (działa przy każdej kolejności zdarzeń Osiris). Zapis czyszczony przy `StatusRemoved`, końcu walki i wczytaniu. **Koszt:** przewrócenie sprzed wczytania save'a nie daje Mocy (1 tura). Licznik `freshSkipped` w `!at_moc`. Test `ST.EXTRA.MOC.FRESH_PRONE`.
- **C3:** `Audience.NoteRemoved(victim, caster)` (publiczne; zapas „debuff zdjęty” 2 s), `Audience.OnKill` (wydzielone z subskrypcji `Kill`, klucz ofiary przez `U.Guid`). `Detonator.OnHit` zgłasza zdjęte debuffy przed śmiercią celu. Test `ST.EXTRA.AUDIENCE.DETO_KILL`.
- **E:** Shield bez wariantu „tiers” (`TIER_MAX`, `TIERS_END_WRITE`, pole `tier`); `Volley.VARIANTS`, `Splitting.HOP_SPELLS`, `UmbralStep.NextCost/EXTRA_COST`, `DR.LACERATING` usunięte z mechanik (testy: `K.RequestsBySkill`, `K.SplitHops`, `K.StepNextCost`/`K.STEP_EXTRA_COST` w `Tests/CaseUtil.lua`; `Tests/Watch.lua` też). Rejestr: nowa sekcja `zadania_debuffow` (zadanie → skill, wariant, rodziny) → `R.debuffRequests`; `DR.PACKS` i `Volley.PAIRS` liczone z rejestru. `gen_registry.check_requests` (rodziny, wariant skilla, 1 zadanie na wariant), `check_mod`: zadanie w `SpellSuccess` wariantu = rejestr, zadanie istnieje w statach. Strażnik w ModVars: `AT_Sentinel_combat_<uuid>`, `AT_Sentinel_uses_<uuid>` (`PVGetMany/PVSetMany`; save'ów z AT brak, bez migracji). `!at_piercing` (liczniki, ostatni rzut) na białej liście mostu. Szyny opisane w komentarzach i `CLAUDE.md`. Test `ST.EXTRA.AUDIT_E`.
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS (WARN ikon do buildu), static 1282/0 FAIL/2 SKIP, state 1187/0 FAIL/3 SKIP (też `--level 2`), `sim_klasa_v1` 27/0, `_brzegowe` FAIL 0. Bez buildu, mostu i commita.
- **VERIFY w grze:** `docs/CHECKLISTA_TESTU_GRA.md` sekcja E (C1, C3, B6, Strażnik, Tarcza).

## 2026-12-04: plan po audycie, decyzje autora (`docs/PLAN_PO_AUDYCIE.md`)
- **Kolejność:** najpierw gracz — 1 Czytelność, 6 Odczucie (animacje), 2 Synergie (raport), 4 AI, 5 AutoEquip, 3 Środowisko, 7 MCM, 8 Wydanie, 9 Card Trickster.
- **Salwa:** rzut Lua 2. i 3. strzały zostaje (k20 + Zr + biegłość; bez magii łuku, Łucznictwa, Showmana, Błogosławieństwa, −5 Strzelca).
- **Strzelec wyborowy +10 na skillach:** do sprawdzenia w grze, decyzja w balansie.
- **AI:** pominięte (tylko notatka).
- **Tooltipy:** liczby, które gra liczy, przez `DescriptionParams`; liczby z Lua tekstem w jednym miejscu.
- **Napisy nad głową:** nazwa efektu bez liczby (sukces = nazwa efektu, para Salwy = obie nazwy; porażka = „Odparte”). Moc bez napisu.
- **AutoEquip:** usunąć (gracz zakłada łuk sam).
- **Środowisko:** multiclass oraz respec / wczytanie / Honor. Multiclass: `LevelMapValue` zostaje na poziomie postaci.
- **Animacje:** wszystkie warianty A z `docs/ANIMACJE_PROPOZYCJE.md`; dźwięk Detonatora i Finału przez efekt vanilli z dźwiękiem.
- **MCM:** nie teraz. **Wydanie:** v2.0, opis EN + PL. **Card Trickster:** Faza A po wydaniu.

## 2026-12-04: obszar 1 — czytelność (`docs/PLAN_PO_AUDYCIE.md`)
- **Tooltipy:** `DescriptionParams` (wzorzec vanilla `BURNING`, Shared `Status_BOOST.txt:695-696`, „Odnosi [1] na turę”) w 15 statusach DoT (`AT_BLEEDING/POISONED/BURNING_I..V`: `DealDamage(Nd4,Typ)`), Gwoździu programu I–III (`DealDamage(1d8+Level+2×Zr+Nd8, Piercing)`, w tekście `[1]` + wzór w nawiasie) i Salwie (kontener, baza, 3 warianty: `[1]` = 1k4, `[2]` = krytyk 2k4). Loca EN/PL, wersje uchwytów +1. Bez zmian (świadomie tekstem): Zguba (vanilla Bane też tekstem), Szybka ręka +1k4 (jak Bless), Mistrzostwo I–III (porównanie 2k8→3k8), dopłaty Lua 1/2/4/8 i progi k20.
- **Napisy rzutu triku (decyzja autora: nazwa efektu bez liczby):** sukces = brak osobnego statusu, nad celem pojawia się nazwa samego debuffu (statusy DoT i Zgubę gra pokazuje nad głową, bez `DisableOverhead`); porażka = nowy `AT_DROLL_FAIL` („Odparte” / „Resisted”, uchwyt `he81041eb…`, opis = zasada rzutu `h6622c265`). Usunięte 23 statusy `AT_DROLL_OK_07..20` / `FAIL_01..09` i ich uchwyty. `DebuffRoll.ShowStatus` zwraca `nil` przy sukcesie; liczba k20 tylko w logu (`!at_droll`). Salwa: „Trafienie”/„Pudło” bez zmian. Moc bez napisu.
- **VERIFY:** ponowne nałożenie tego samego stopnia (dodanie tury) też pokazuje nazwę nad głową; plan B = status-napis z nazwą rodziny. Checklista sekcja F.
- **Wynik:** gen_registry --check 0 różnic, check_mod PASS (loca 222/222), static 1282/0, state 1187/0.

## 2026-12-04: obszar 5 — AutoEquip usunięty (decyzja autora, `docs/PLAN_PO_AUDYCIE.md`)
- Usunięte: `Mechanics/QoL_AutoEquip.lua`, jego `Ext.Require` w `BootstrapServer.lua`, `C.TEMPLATES.SHORTBOW` (`Constants.lua`), wpis `OWNS_DATA['QoL_AutoEquip']` i sprawdzenie `SHORTBOW` w `check_mod.py`. Zostaje: `EQP_CC_AT_ArrowTrickster` (`initialweaponset "Ranged"`, krótki łuk ×2 jako pierwsze grupy, bo pierwsza przepada) i `C.SLOT_RANGED` (diagnostyka `Tests/Diag.lua`). Gracz zakłada łuk sam.
- Wynik: check_mod PASS, static 1282/0, state 1187/0.

## 2026-12-04: obszar 6 — animacje i efekty, warianty A (`docs/ANIMACJE_PROPOZYCJE.md`, decyzja autora)
Pola oprawy przepisane z vanilli (wartości czytane skryptem z `UnpackedData` z dziedziczeniem `using`; nad każdym wpisem komentarz ze źródłem plik:linia). Mechanika, koszt, opis bez zmian. `check_mod`: 42 UUID efektów istnieją.
- **Rozdanie** (animacja łuku bez zmian, inny pocisk na wariant): Krwawienie ← `Projectile_HamstringShot` (Shared `Spell_Projectile.txt:594`), Trucizna ← `Projectile_ArcaneShot_GraspingArrow` (GustavX `:136`), Podpalenie ← `Projectile_ArrowOfFire` (Shared `:2295`), Zguba ← `Projectile_ArcaneShot_EnfeeblingArrow` (GustavX `:112`): `PrepareEffect`, `CastEffect`, `Trajectories` (+ `CastSound` przy Krwawieniu i Podpaleniu). `HitEffect` z bazy (Przebijający strzał) zostaje.
- **Seria (Rozszczepiony)** ← `Projectile_ArcaneShot_BurstingArrow` (GustavX `:68`): efekty i pocisk; odbicia dziedziczą.
- **Mignięcie** ← `Target_ShadowStep` (SharedDev `Spell_Target.txt:10691`): animacja, efekty, dźwięki (pętla przygotowania usunięta), `PositionEffect` celu zostaje.
- **Szybka ręka (Przetasowanie I–III)** ← `Shout_SongOfRest` (Shared `Spell_Shout.txt:4760`). **Ukłon** ← `Target_Countercharm` (SharedDev `Spell_Target.txt:3254`; `CastEffect` pusty, bo źródło go nie ma).
- **Przebicie** ← `Zone_ArcaneShot_PiercingArrow` (GustavX `Spell_Zone.txt:1`): animacja Łucznika Arkanicznego, efekty, `HitEffect`. Źródło nie ma dźwięków: usunięte dźwięki przygotowania (Glif/Mind Blast), `CastSound` = `Action_Cast_PiercingShot` (jak Przebijający strzał BM, Shared `Spell_Projectile.txt:616`), `TargetSound` bez zmian.
- **Detonator, cios** ← `Target_ShadowStrike_Instant` (SharedDev `Spell_Target.txt:4623`): animacja, efekty, **dźwięk ciosu z cienia** (decyzja: dźwięk z efektu vanilli). Skok Detonatora bez zmian.
- **Znikający łucznik, skok** ← `Shout_HideInPlainSight` (SharedDev `Spell_Shout.txt:945`).
- **Wielki finał** ← `Shout_Bladesong` (GustavX `Spell_Shout.txt:31`): animacja, efekty, **dźwięki Pieśni ostrza** (przygotowanie, pętla, rzut, trafienie).
- **Strzał wartownika** ← `Projectile_DreadAmbusher` (SharedDev `Spell_Projectile.txt:191`): `PrepareEffect`, `CastEffect`, `CastSound`; `TargetEffect` z Ominous Bite usunięty; animacja reakcji bez zmian.
- **Bez zmian:** Gwóźdź programu (A = zostaw). **Nie zrobione:** Salwa — inny `TargetEffect` na wariant (A: „do dobrania”) wymaga obejrzenia efektów w grze; zostaje vanilla `Target_Volley`.
- **Ryzyka:** GustavX = patch 8 (bez niego brak animacji, bez crasha); animacje Target (Kontrurok) na Shoucie (Ukłon) do obejrzenia; Strzał wartownika jako Target bez pocisku. Test: checklista sekcja F.
- Wynik: gen_registry --check 0 różnic, check_mod PASS, static 1282/0, state 1187/0.

## 2026-12-04: obszar 8 — wydanie v2.0 (szkic; decyzja autora: v2.0, EN + PL)
- `docs/WYDANIE_v2.0.md`: opis na Nexusa EN i PL wg obecnych nazw z loca (bez rang, Rozdanie/Deszcz sztuczek/Mignięcie/Seria/Prestiż…), changelog v1.0 → v2.0, wymagania (Patch 8 — zależność GustavX w `meta.lsx`; BG3SE v33+ z `Config.json`; UnlockLevelCurve dla 13–20), znane ograniczenia (AI, rzut 2./3. strzały Salwy, łuk zakładany ręcznie), lista zrzutów dla autora, kroki `build.ps1 -Release v2.0`. Pula 2/4/6/8 (poz. 1/5/9/17) i featy 4/8/12/16 sprawdzone w `Progressions.lsx`.
- `meta.lsx`: `Version64` i `PublishVersion` 1.0.0.0 → **2.0.0.0** (`72057594037927936`).
- **Do uwagi autora:** w PL „Atut” to jednocześnie nazwa Mocy klasy (Trickster's Edge) i oficjalna nazwa featów w grze — w opisie featy oznaczone „Atut (feat)”. Ewentualna zmiana nazwy = decyzja autora.
- `docs/WYDANIE_v1.0.md` zostaje jako historia. Build i publikacja: po teście w grze, na polecenie autora.

## 2026-12-04: gotowość do wydania, decyzje autora
- v1.0 nigdy nie była publiczna: zasada „brak save'ów z AT, bez DEPRECATED” zostaje; v2.0 = pierwsze publiczne wydanie.
- Czytelność testuje tylko autor; uwagi graczy po publikacji.
- Deklaracje zgodności w `docs/WYDANIE_v2.0.md`: Patch 8, tryb Honor, multiclass (premie od poziomu postaci), inne mody klas. Honor i multiclass sprawdzić w teście dymnym wydania.
- Obszary 1, 5, 6, 8 z `docs/PLAN_PO_AUDYCIE.md`: commit + push przed testem w grze (decyzja autora); przy złym wyniku testu commit do cofnięcia (`git revert`).

## 2026-12-05: po teście w grze 2026-12-04, decyzje autora (plan: `docs/PLAN_NAPRAWCZY_2026-12-05.md`)
- **Animacje:** wszystkie skille wracają do animacji ze starej klasy (`ArrowTrickster_old`, tam działały bez 6 s opóźnienia). Bez próby A/B (W3). Skille bez odpowiednika w starej klasie: `AT_TakeABow` (Ukłon) zostaje jak jest; `AT_Volley_Embers` dziedziczy po `AT_Volley_Base`.
- **Mignięcie (W4):** stan cienia sprawdzany po zatrzymaniu postaci (po teleporcie), przed atakiem; tak jak w starej klasie. Znacznik `AT_IN_SHADOW` nie może zostać z poprzedniej pozycji.
- **Wyparowanie (W13):** koszt 1 Trik (stan obecny poprawny; poprawić oczekiwanie w `at_watch`/testach).
- **Rzut k20 debuffa (W2):** decyzja oddana Claude: **wariant (a)**, wpis w dzienniku walki z liczbami k20 (status pomocniczy z opisem, bez nakładki nad celem); zgodne z zasadą wydania „wszystkie zdarzenia skilli w dzienniku walki”.
- **Zguba (Z4):** `AT_BANE` liczy się do gotowości Prestiżu (4. rodzina obok BLEEDING, BURNING, POISONED).
- **Lecące strzały w Deszczu (V3):** odłożone do czasu, gdy wszystko inne działa.
- **Wyparowanie, częstotliwość:** zostaje raz na walkę (`OncePerCombat`, reakcja, wyzwalacz `OnPreDamage`). Poprawić opis i diagnostykę, żeby było jasne, czemu nie wchodzi przy każdym ataku.
- **Prestiż (W7):** skill = teleport do celu + cios, nic więcej. Skill sam nie może przesuwać postaci po teleporcie (dziś ląduje „kawałek” od celu i podchodzi/odchodzi, co prowokuje atak okazyjny). Atak okazyjny tylko po ruchu gracza. Do naprawy: miejsce lądowania w zasięgu ciosu, cios bez ruchu, animacja ze starej klasy.
- **Ukłon (Z1):** następny skill bez Tricków i bez akcji; przy włączonych Szybkich sztuczkach Ukłon wygrywa (brak dopłaty, próg nie rośnie).
- **Tempo (Z2):** status na turę „Tempo +N” (N = zwrócone Tricki 1/2/3) na portrecie, znika na koniec tury, wpis w dzienniku walki.
- **Szybkie sztuczki (Z3):** status na portrecie z bieżącą dopłatą (1/2/4/8, w cieniu o 1 mniej), opis mówi, ile Tricków trzeba.
- **Komórka „Sztuczki” na pasku (U20):** zamknięte. Pochodzi z rasy (wysoki elf dostaje sztuczkę), nie z klasy.
- **Seria:** bez zmian (pudło w 1. cel kończy łańcuch).
- **Ostatni trik (W11):** ułatwienie tylko na pierwszy skill w turze; sprawdzić i naprawić zdejmowanie.
- **Porównanie z `ArrowTrickster_old` (polecenie autora: old jako wzorzec, tam wszystko działało):** 6 s opóźnienia wprowadził commit `083a25f` (obszar 6, „animacje A”: Shadow Strike / Shadow Step / Arcane Shot itd.). Stara klasa miała ten sam problem przy Shadow Strike i usunęła go poprawką F4 (old `decyzje_i_zmiany.md:2060`). Lua Prestiżu i Mignięcia jest prawie taka sama jak w old, różni się oprawa w danych. Wraca oprawa z old dla: `AT_Detonator_Strike`, `AT_UmbralStep`, `AT_Piercing_Base`, `AT_GrandFinale`, `AT_Vanish_Step`, `AT_Sleight`, `AT_Sentinel_Shot`, `AT_Lacerating_*`, `AT_Split_Base` (pełna tabela: `docs/PLAN_NAPRAWCZY_2026-12-05.md`, Etap 1). Wpis „animacje A” z obszaru 6 (2026-12-04) wycofany.

## 2026-12-05: wdrożenie planu naprawczego (po teście w grze 2026-12-04)
Polecenie autora: „Tak, wdrażaj”. Jeden build na całą paczkę.

**Dane**
- Oprawa skilli 1:1 ze starej klasy (W3, W7, W13, V4); szczegóły w `docs/PLAN_NAPRAWCZY_2026-12-05.md`, Etap 1.
- `AT_BOW_FREE`: także `ActionPoint 0`. `AT_QUICK_BOW_n`: `Replace,AT_Tricks,0`, czyli Ukłon wygrywa z Szybkimi sztuczkami (Z1).
- Progi Szybkich sztuczek (`AT_QUICK_COST/SHADOW/BOW`) mają wspólne StackId z Overwrite.
  - `AT_QUICK_COST_n` są widoczne na portrecie i mają opis (Z3).
  - `check_mod` wyłącza je z reguły statusów pomocniczych.
- `AT_SHADOW_CHECK` (Honour, `Status_BOOST.txt:814`): `IF(HasObscuredState)` nakłada albo zdejmuje `AT_IN_SHADOW` (W4).
- Nowe statusy:
  - `AT_TEMPO_TXT_0..3`: Tempo na turę (Z2).
  - `AT_DROLL_OK_07..20` i `AT_DROLL_FAIL_01..09`: wpis k20 w dzienniku walki (W2, uchwyty z `083a25f^`).
- Opisy EN/PL: Prestiż (Zguba się liczy), Ukłon, przełącznik Szybkich, Salwa (krytyk 19 z Sokolim okiem).

**Lua**
- `TurnCounter.lua`: użycie bez `CastedSpell` cofane po `ABORT_MS` tylko wtedy, gdy nic nie zmieniło. W przeciwnym razie czeka do `LATE_MS` 15 s (`stats.late`).
- `Shield.lua` (W8): Kurtyna raz na walkę także bez identyfikatora walki (`CURTAIN_ANY`). `EndCombat` czyści znacznik.
- `ShadowArcher.lua` (`-- OWNS: ShadowRecheck`): `AT_SHADOW_CHECK` 300 ms po teleporcie (Mignięcie, Znikanie, Prestiż) i na początku tury. Nowa komenda `!at_shadow check`.
- `LastTrick.lua` (W11): stan w pamięci, zdjęcie zawsze po 1. skillu.
- `Volley.lua` (W10): próg krytyka 19 z `AT_FabledHuntress`.
- `Detonator.lua` (Z4): gotowość przy 3 z 4 rodzin (z Zgubą).
- `DebuffRoll.lua`:
  - W7a: sekundy → tury zaokrąglane w górę.
  - W2: status wpisu do dziennika.
- `QuickTricks.lua` (Z1): przy `AT_BOW_FREE` licznik pominięty (`stats.bowSkip`).
- `Tempo.lua` (Z2): status `AT_TEMPO_TXT_n` po wypłacie.
- `Splitting.lua` (W5):
  - `przeniesione` pokazuje faktyczny wynik k20 na skokach.
  - Przy `no_event` w logu: co zamknęło łańcuch i jaki był 1. cel.

**Testy i diagnostyka**
- V1: SKIP przy polu nil, `check_mod` sprawdza funktory `AT_STEP_USED_1`.
- V2: dowolny poziom rodziny w `L2.VOLLEY3.DOTS`.
- V5:
  - `L4.PIERCE.HIT_ALL`: oczekiwane z geometrii strefy Square (`U.InZoneLine`).
  - `L2.VOLLEY.MOC`: oczekiwane z faktycznie trafionych manekinów (spadek PW).
  - `L2.VOLLEY3.SHOTS`: liczony plan tego celu (`Volley.Last`).
- V6: rzut dopiero po pojawieniu się `AT_QUICK_ON` (Combo, Live, LiveMore).
- V7: `L2.SHIELD2.ONE` sprawdza nadanie Tarczy i zapis gry, a nie odczyt sprzed rzutu.
- W6: `at_watch` dolicza zwroty z tego samego rzutu (`W.REFUNDS`, `W.SameCastRefund`).
- `Watch.lua`, `WatchCases`, `C.BOW_QUICK`: oczekiwania „Ukłon wygrywa” (0/0/0).

**Wynik:** `check_mod` PASS, offline static 1291/0, state 1196/0, `build.ps1` PASS.

**Otwarte**
- U21: do decyzji autora.
- VERIFY w grze: niepusty wpis dziennika walki dla DROLL i Tempo; `dtUse` ≤ 2,5 s; Prestiż bez kroku po teleporcie.

## 2026-12-05: U21 i Szybkie sztuczki: przełącznik zawsze dostępny, dopłata tylko w podpowiedzi skilla (decyzja autora)
- **Diagnoza U21** (log `142079101`): to nie kontener.
  - Po 3 użyciach Szybkich sztuczek dopłata wynosiła 8, a postać miała 2 Tricki, więc Rozdanie i Seria były szare.
  - Klik w szary skill nic nie wybiera, a klik we wroga to zwykły atak (UI gry).
  - Kontenery (R5, `Self() and not Self()`) bez zmian.
- **Decyzja autora:**
  - Szybkie sztuczki zostają włączone, skille są wtedy niedostępne, a dopłatę widać po najechaniu na skill.
  - Przełącznik można zawsze włączyć i wyłączyć.
  - Informacji o dopłacie nie ma przy portrecie.
- **Zmiany:**
  - `AT_QuickTricks` bez `EnabledConditions` i `EnabledContext`.
  - `AT_QUICK_COST_n` znów z `DisablePortraitIndicator`, czyli Z3 cofnięte; opis `hf1c7e504` v5 = tekst v3.
  - `check_mod`: `QUICK_COST` znów w statusach pomocniczych, a nowa reguła zabrania blokady przełącznika.
  - Testy `S.QUICK2.TOGGLE.ALWAYS` i `S.P3N.COST_HIDDEN` (z progami `QUICK_COST`); usunięty `S.P5N.FINALE.ENABLED`.
  - Wspólne StackId progów (jeden próg naraz) zostaje.
- **Wynik:** `check_mod` PASS, offline static 1284/0, state 1196/0, build zainstalowany.

## 2026-12-05: przegląd wszystkich skilli w jednym przebiegu (prośba autora)
- Nowy plik `Tests/Cases/SweepCases.lua`, poziom `combo`, w walce; filtr `!at_test combo sweep`.
- **Zakres:** każdy skill postaci, osobny przypadek `C.SWEEP.<spell>`.
  - Najwyższa posiadana ranga, a kontener = każdy wariant.
  - Bez spelli wewnętrznych i przerwań.
  - Wielki finał na końcu.
- **Sprawdzane:** `CAST` (przyszło CastedSpell), `DT` (≤ 2500 ms), `NO_ABORT`, `COST` (minimum w oknie wg warstw `at_watch`), `AP`/`BAP`, `DMG` (spadek PW przy `zadaje_obrazenia`), `LUA` (brak nowych linii `E` w logu).
- **Przygotowanie przed każdym skillem:**
  - pełna pula Tricków, akcja i bonusowa 1;
  - bez Ukłonu, Szybkich sztuczek i unieruchomienia;
  - przed Prestiżem 3 DoT-y na manekinie;
  - teleporty (Mignięcie, Prestiż) wracają na pozycję sprzed rzutu.
- `W.FlagsOf` udostępnione z `Tests/Watch.lua`.
- Test state `ST.SWEEP` sprawdza plan z rejestru (rangi, warianty, cele, kolejność) oraz funkcje `FindDt` i `CountErrors`.
- **Wynik:** `check_mod` PASS, offline static 1284/0, state 1204/0, build zainstalowany.

## 2026-12-05: pierwsze przebiegi automatów przez most (poz. 20, świeża postać, build 01:03)
- `static`: 1150 PASS, 0 FAIL.
- `combo sweep`: 70 PASS, 2 FAIL, a COST/AP/BAP = N/A (`cost=runner`: `Osi.UseSpell` nie pobiera kosztu).
  - **Wszystkie 15 skilli kończy rzut w 0,3–1,8 s** (było ok. 6 s): W3 potwierdzone w grze.
- **Prestiż (W7, nadal otwarte):**
  - teleport działa, ale cios `AT_Detonator_Strike` zaczyna się (UsingSpell) i silnik go nie kończy (brak CastedSpell);
  - po 3 s zapas z Lua zadaje obrażenia bez animacji;
  - dane ciosu, teleportu i kod Lua są 1:1 ze starą klasą, a sztylet jest w ręku (`at_snap`);
  - nowa próba `C.DETO_STRIKE`: sam cios oraz Prestiż z odstępem 50 / 800 / 1500 ms;
  - w przeglądzie Prestiż ma okno 5,6 s i sprawdzenie `STRIKE` (cios bez zapasu).
- `live`: 80 PASS, 4 FAIL.
  - **Kurtyna (W8), prawdziwy błąd:** `Shield.M.Plan` budował nowy stan bez pola `curtain`, więc każdy wydany Trick kasował znacznik i Kurtyna odpalała się na każdym początku tury (w teście ograniczał to limit Tarczy). Poprawka: `nst.curtain = st.curtain`; testy `ST.SHIELD2.CURTAIN.AFTER_SPEND` i `.PLAN_KEEPS`.
  - **Tempo `AFTER_ONE`, błąd testu:** wynik tury przychodził po powrocie `NextTurn`, krok go pomijał, a następny czytał stary wynik. Teraz czeka do 4 s na nowy wynik.
  - **Przebicie `HIT_ALL` (do sprawdzenia w grze):** geometria strefy obejmuje 3 manekiny, a trafiony jest 1. Strefa (Square, Base 2, FrontOffset 1, Range 20) jest taka sama jak w old.
- `combo` pełne: 96 PASS, 30 FAIL.
  - Większość to jeden problem testowy: po `NextTurn` (runda 1 → 2) przez ok. 80 s żaden `UseSpell` się nie wykonał (`casted 48 -> 48`), potem rzuty poszły hurtem.
  - Dotyczy `C.QUICK_X.*` (COUNTED), `C.BOW_QUICK` i `C.SWEEP.*` od Rozdania do Serii. Do zbadania: gotowość postaci po `NextTurn`.
- Pozostałe FAIL do oceny po naprawie powyższego: `C2.LASTTRICK.CONSUMED`, `C2.STEP.1/2` (BAP przy `ap=runner`).
- **Prestiż (W7), przyczyna znaleziona (próba `C.DETO_STRIKE`, poz. 20):**
  - sam cios działa (CastedSpell po 1,4 s);
  - po teleporcie odstęp 50 ms = gra nie kończy ciosu, a 800 i 1500 ms = cios z animacją (odległość po teleporcie 2 m).
  - Animacja i dane ciosu zostają 1:1 ze starej klasy, zmienia się tylko `Detonator.STRIKE_DELAY_MS`: 50 → 800 ms.
  - Wymaga builda i powtórki w grze.
- **`live` po buildzie 01:42:**
  - Tempo 6/6 PASS.
  - Kurtyna nie wraca już co turę (poprawka `Shield.Plan` działa). FAIL `L3.CURTAIN` to artefakt testu: `L2.SHIELD2` woła `EndCombat` w trakcie walki i kasował znacznik. Test teraz go przywraca.
  - `L4.DETO.BANE_NOT_DOT` zastąpione `L4.DETO.BANE_COUNTS` (Z4).
  - Do oceny: `L4.PIERCE.HIT_ALL` (0 z 3), `L5.AUDIENCE.REFUND/COUNT` (flaky).

## 2026-12-05: Prestiż — porównanie z old pole po polu, W4 wycofane (decyzja autora)
- Wzorzec: repo `ArrowTrickster_old` (łuk + rapier na starcie; kopia z 30.11 w `BG3Mods/Nowy folder` ma ten sam cios i 50 ms).
- Dane `AT_Detonator` i `AT_Detonator_Strike`: identyczne z old (różnią się tylko ikona i nazwa). Lua ciosu też, poza odstępem 800 ms (próba).
- Różnica tylko w new: W4 (`ShadowArcher.lua`, `AT_SHADOW_CHECK`) nakładał status na postać 300 ms po teleporcie Prestiżu, w trakcie ciosu. Wszystkie nieudane ciosy z 2026-12-05 były z W4.
- **Decyzja autora:** cień sprawdzany tylko w chwili rzutu skilla (pasywka w danych, jak w old), nie po dotarciu do celu. W4 usunięte w całości: `ShadowArcher.lua` = wersja sprzed W4 (tylko `!at_shadow`), bez `AT_SHADOW_CHECK` i reguły `check_mod` `ShadowRecheck`.
- `Detonator.STRIKE_DELAY_MS` z powrotem 50 ms (1:1 old).
- Próba `AT_Probe_Strike_*` + test `C.DETO_PROBE` (warianty bez `WeaponTypes Melee`, pomiar ruchu postaci) zostaje do testu w grze; usunąć po próbie.
- VERIFY w grze: Prestiż = teleport, cios z animacją bez kroku, bez zapasu (`C.DETO_STRIKE`, `C.DETO_PROBE`, `C.SWEEP.AT_Detonator`).
- **Wynik próby `C.DETO_PROBE` (gra, poz. 20, build 02:27):**
  - cios z `WeaponTypes Melee`: brak CastedSpell, zapas po 3 s (także ręczny rzut autora: postać „odchodzi”, dostaje atak okazyjny);
  - oba warianty z `WeaponTypes None`: CastedSpell po 1,2 s, cios bez zapasu; odległość przy ciosie 1,3 m.
  - Ruch 0,71 m po wydaniu ciosu w każdym wariancie (także udanym), przyczyna nieznana: do oceny na oko.
- **Zmiana (autor: „możemy zmienić animację, ważne żeby logika była zachowana”):** `AT_Detonator_Strike` `WeaponTypes "None"` (wzorzec GustavX `Spell_Target.txt:998` `Target_RightBehindYou_Specter`); animacja pchnięcia, `Sheathing Melee`, logika bez zmian. Próba `AT_Probe_Strike_*` usunięta; `C.DETO_PROBE` sprawdza teraz sam Prestiż (cios z CastedSpell, ruch w logu).
- Jeśli autor zapisał save z nadanymi spellami próby: znikną po buildzie (wpisy usunięte).

## 2026-12-05: kubek debuffów: próg skoku 5 tur (decyzja autora)
- **Decyzja autora:** skok poziomu o 1 turę później. Na pasku widać jeszcze 4 tury, przy 5 rośnie poziom.
- `DebuffRoll.CUP_UP` 4 → 5. `CUP_RESET` (2) i `CUP_MAX` (4 na najwyższym poziomie) bez zmian.
- Skutek: bez Bis skok co 4 nałożenia (od I), z Bis co 2. DoT V bez Bis od 14. nałożenia (było 10.).
- Loca EN/PL: 19 opisów „przy 4 turach” → „przy 5 turach” (wersje uchwytów +1, odwołania w stats_src/lsx też).
- Testy offline: 20 przypadków przestawionych na próg 5 (tury startowe 3 → 4, z Bis 2 → 3; sekwencje kubka i Salwy z Bis).
- Zguba liczy się do detonacji Prestiżu (Z4, bez zmian).

## 2026-12-05: Prestiż — w grze ręcznie cios dalej nie wychodzi; ślad do konsoli
- Gra ręczna autora (po `WeaponTypes None`): po teleporcie postać dalej się odsuwa, dostaje atak okazyjny, cios przez zapas. W testach na manekinach cios wychodzi (manekiny pewnie bez ataku okazyjnego).
- Hipoteza: teleport ląduje za blisko/na celu, silnik wypycha postać (~0,5–0,7 m, zgodne z pomiarem 0,71 m), wyjście z zasięgu wroga = atak okazyjny przerywa cios.
- Warianty naprawy (do decyzji autora): (a) teleport z Lua na wolny punkt obok celu (`FindValidPosition` + `TeleportToPosition`, wzorzec `Vanish.lua`); (b) krótki status z `IgnoreLeaveAttackRange()` na czas ciosu (wzorzec Shared `Status_BOOST.txt:81` DISENGAGE).
- **Ślad (prośba autora):** `Detonator.lua` loguje do konsoli i `AT_ScriptLog` linie `deto-trace +N ms` od startu Prestiżu do końca ciosu: pozycje postaci i celu co 100 ms (przesunięcie, odległość), UsingSpell/CastedSpell, ataki (AttackedBy), statusy Prestiżu, wydanie ciosu, zapas. Domyślnie włączone; `!at_deto trace on|off`. Diagnostyka, do wyłączenia przed wydaniem.

## 2026-12-05: drobne poprawki po pełnym przebiegu testów
- `Audience.lua`: zdjęcie statusu bez sprawcy AT (np. koniec czasu) też liczy się do okna zabójstwa (klucz `*`, GRACE 2 s) — flaky `L5.AUDIENCE.*`.
- `Live.lua` `L4.PIERCE`: diagnostyka na manekin (odległość wzdłuż/w poprzek strefy, w strefie, HP przed/po) — do oceny `HIT_ALL`.
- `LiveMore.lua` `C2.STEP`: sprawdza status i licznik użyć zamiast kosztu (runner omija koszt i BAP).

## 2026-12-05: Prestiż — teleport z Lua na wolny punkt obok celu (decyzja autora: wariant (a))
- `AT_Detonator` w danych bez `GROUND:TeleportSource(true,true)` (sama oprawa: animacja, dźwięki, efekty, koszt, cel bez zmian).
- `Detonator.lua` po `CastedSpell` Prestiżu: `M.TeleportTo` = punkt `TP_DIST` 1,5 m od celu w stronę postaci (`M.Beside`), `FindValidPosition` (promień 1 m), punkt przyjęty tylko 0,9–2,4 m od celu w poziomie (`M.SpotOk`); zajęty → obrót ±45°, ±90°; brak miejsca → cios bez teleportu z logiem. `TeleportToPosition` jak `Vanish.lua` (Gustav `Act1b_CRE_Brewery.txt:197/199`, S6 potwierdzone). Dziennik `deto_teleport`.
- Cios (`Osi.UseSpell`) dopiero gdy gra widzi postać ≤ 2,7 m od celu (sprawdzenie co 100 ms, maks. 8 razy), żeby UseSpell nie liczył drogi ze starej pozycji.
- Logika ciosu, zapas 3 s i ślad `deto-trace` bez zmian; ślad loguje też wynik teleportu i odrzucone punkty.
- `check_mod` `OWNS Detonator`: Teleport w `AT_Detonator` = podwójna implementacja (FAIL). Testy: `S.P4N.DETO.NO_LUA_TP` → `LUA_TP`, nowe `BESIDE`, `SPOT`.
- VERIFY w grze: ręczny Prestiż na wroga z atakiem okazyjnym — postać nie odsuwa się, cios bez zapasu (ślad `deto-trace`).
- **Gra po wariancie (a):** teleport ląduje dobrze (1,5–1,8 m od celu), ale po `UsingSpell` ciosu postać cofa się o ~0,6 m (do 2,25 m), wróg rzuca `Target_UnarmedAttack` (atak okazyjny), cios przepada, zapas po 3 s. Autor: postać ląduje tyłem do celu. Poprawka: po `TeleportToPosition` od razu `SteerTo(postać, cel, 1)` (Gustav `GLO_HagHonourMode.txt:269`). Ślad loguje obrót Y (`GetRotation`, `Act1b_CRE_StatuePuzzle.txt:223`) i kierunek do celu. Zapas, gdyby nie pomogło: wariant (b) (`IgnoreLeaveAttackRange` na czas ciosu) — decyzja autora.
- **Gra po SteerTo:** bez zmian. Ślad: obrót przed rzutem i po teleporcie ten sam (-105 przy kierunku do celu 75, czyli postać zwrócona do celu w konwencji gry); dopiero animacja ciosu obraca i cofa postać o ~0,7 m (1,50 → 2,21 m), potem `Target_UnarmedAttack` wroga i zapas.
- **Decyzja autora:** wyłączyć atak okazyjny wrogów na czas ruchu i teleport bliżej.
  - Nowy status `AT_DETO_NOAOO` (`Boosts IgnoreLeaveAttackRange()`, wzorzec Shared `Status_BOOST.txt` `DISENGAGE`, ukryty): Lua nakłada przed teleportem, zdejmuje 800 ms po detonacji (cios albo zapas); 6 s w danych jako zapas. `check_mod`: status w danych = FAIL (Lua).
  - Teleport `TP_DIST` 1,5 → 1,0 m; punkt przyjęty 0,5–1,8 m od celu.
  - SteerTo zostaje (nie szkodzi).

## 2026-12-05: pełny przebieg testów po naprawie Prestiżu (build 14:58)
- Prestiż w grze ręcznej autora działa: teleport 1,0 m, bez ruchu, bez ataku okazyjnego, cios 1,4 s po teleporcie, bez zapasu.
- `static` 1153/0, `state` 1238/0. `live` w całości 25 FAIL, ale blok L2 padł w jednym oknie ~80 s bez rzutów (zastój jak wcześniej); osobno: L2 54/2 (Rozszczepiony 2 z 3 manekinów, łańcuch `stopped`), L3 6/0, L4 22/1, L5 7/2. `combo` 134/6 (było 96/30).
- **Publiczność (błąd mechaniki):** zabójstwo celu z moim debuffem bez zwrotu („ofiara bez mojego debuffa”, zapas grace też nie zadziałał) — śmierć czyści statusy bez `StatusRemoved`. Poprawka: `Audience.lua` pamięta ostatnie nałożenie mojego debuffa (`StatusApplied`); nałożenie bez późniejszego zdjęcia = debuff był w chwili śmierci (`M.HeldAtDeath`, licznik `held`). Test `ST.EXTRA.AUDIENCE.HELD.*`. Wymaga builda i `live L5`.
- **Przebicie `HIT_ALL` (błąd testu):** strefa `Base 2` = ±1,0 m od osi; manekin 1,03 m w bok słusznie bez obrażeń. Test liczył ±1,5 m → ±1,0 m.
- **`C.DETO_STRIKE.D1500` (artefakt próby):** odstęp 1500 ms + teleport z Lua przekracza zapas 3 s; wariant usunięty (D50 = bieżący przebieg, PASS).
- Do zbadania (prawdopodobnie test, nie skill): `C.QUICK_X` — po `NextTurn` dwa pierwsze rzuty z Szybkimi sztuczkami nie liczą się (pierwszy bez śladu rzutu, drugi bez `quick: uzycie`), kolejne tak; `C2.LASTTRICK.GRANTED` — tura zaczęła się z 1 Trickiem zamiast 0 (przygotowanie testu).
- **Przyczyna zastoju ~80 s i `C2.LASTTRICK` (combo 2026-12-05):** w turze manekina AI się rusza, postać wyprowadza atak okazyjny (`Target_MainHandAttack`): reakcja czeka na gracza, a Tempo liczy ją jak zwykły atak (+1 Trick, tura zaczyna się z 1 zamiast 0). Poprawka tylko w testach: `Ctx:Dummies` nakłada manekinom `C.DUMMY_FREEZE` (`ActionResourceBlock` ruchu, akcji, akcji dodatkowej, reakcji; wzorzec Shared `Status_BOOST.txt:266` SURPRISED, przez `Osi.AddBoosts`, bez nowych danych). Żaden test nie każe manekinowi atakować (Tempo symuluje znacznik ręcznie).
- **`C.QUICK_X.*.COUNTED`:** licznik Szybkich sztuczek liczy z opóźnieniem ~1,2 s (defer, zgodnie z projektem); test sprawdzał od razu. Teraz czeka do 3 s.
- **Rozszczepiony `L2.SPLIT2.HITS`:** powtórka 17/0 (3 cele); w nieudanym przebiegu m3 stał 0,6 m wyżej (teren). Bez zmian.
- Otwarte pytanie do autora: czy atak okazyjny w turze wroga ma dawać +1 Trick z Tempa jak zwykły atak (teraz daje). VERIFY: As w rękawie przy strzale zabijającym (śmierć czyści statusy bez `StatusRemoved`, jak przy Publiczności).

## 2026-12-05: wyniki testów w grze po buildzie 15:38 (sesja testowa)
- `static` 1153/0. `state` 1242/0. `combo` 141/0, 7 SKIP, 82 N/A (290 s; było 134/6): `C.QUICK_X.*` i `C2.LASTTRICK.GRANTED` PASS, czyli oba były błędem testu.
- `live` w całości: 66 PASS, 5 FAIL, 140 s (zastój ~80 s zniknął, manekiny zamrożone `C.DUMMY_FREEZE` działają). `L4.PIERCE.HIT_ALL` PASS (±1,0 m; m4 1,66 m w bok poza strefą, bez obrażeń).
- `L2.VOLLEY3.SHOTS/DOTS`: FAIL w pełnym przebiegu (1 cel z 3, 2 strzały), osobno `live L2.VOLLEY3` 3/0 PASS: niestabilność terenu/ułożenia manekinów, nie skill.
- **`L5.AUDIENCE` dalej FAIL** (CLEAN_COUNT 1→2, REFUND 9 zamiast 10, COUNT 2 zamiast 3). Log pełnego przebiegu: 1. zabójstwo (m2, czysty cel) dało „+1 Trick”, kolejne dwa (m3, m4 z moim debuffem) „bez zwrotu (ofiara bez mojego debuffa)”. Poprawka `M.HeldAtDeath` nie wystarcza lub działa na nieaktualnym `seen`. Dodana diagnostyka `publicznosc[diag]` w `OnKill` (hasAny, wiek `seen`, wiek zdjęcia) do ustalenia przyczyny; osobny przebieg `live L5.AUDIENCE` dał SKIP (teren: m3 1,7 m wyżej, autor musi stać na płaskim).
- Dodany test `L2.ACE.KILL` (As w rękawie przy strzale zabijającym; sam pomiar, bez poprawki).
- Atak okazyjny a Tempo: bez zmian, czeka na decyzję autora.

## 2026-12-05: Publiczność — diagnostyka z gry i poprawka (build 15:55)
- Ślad `publicznosc[diag]` (pełny `live`): zabójstwo czystego m2: `seen` 14,5 s temu, zdjęcie 810 ms temu → zapas grace dał zwrot. To **błąd testu**: `CleanDummy` zdejmuje statusy 800 ms przed zabójstwem. Test czeka teraz `GRACE_MS + 700`.
- m3/m4 (moj debuff nałożony `ctx:Apply`): `seen` −2585 ms, zdjęcie −2577 ms, czyli `StatusRemoved` 8 ms **po** `StatusApplied` (odświeżenie statusu); `HeldAtDeath` uznawał debuff za zdjęty. **Błąd mechaniki:** zdjęcie w oknie `M.REFRESH_MS` (250 ms) po nałożeniu nie liczy się. Testy state: `HELD.REFRESH`, `HELD.REMOVED_AFTER` (odstęp 900 ms).
- Pełny `live` (build 15:55): 87 PASS, 5 FAIL (te same: VOLLEY3 ×2 flaky, AUDIENCE ×3 przed poprawką), 10 SKIP.
- `LayoutProblem`: limit 7,0 m od m1 był za mały dla 4 manekinów (m4 stoi 7,5 m), więc `L5.AUDIENCE` zawsze SKIP przy osobnym przebiegu; limit zależy teraz od `n`.
- `L2.ACE.KILL` i `L2.ACE.*` (pudło Asa): SKIP „strzał trafił mimo KP 110” także w istniejącym teście `L2.LACERATING`, czyli wymuszenie pudła (`AC(100)` na manekinie) nie działa dla tego skilla. Pomiar Asa przy zabójstwie niewykonany, do zbadania osobno.

## 2026-12-05: wynik po poprawce Publiczności (build 16:xx, gra)
- `live L5.AUDIENCE` osobno: 7 PASS, 0 FAIL (CLEAN, CLEAN_COUNT, REFUND, COUNT, ONCE, ONCE_COUNT). Ślad: czysty cel bez zwrotu; cel z debuffem `seen` −4485 ms, brak zdjęcia → +1 Trick; trzeci „już w tej rundzie”.
- Pełny `live`: 102 PASS, 2 FAIL, 8 SKIP, 10 N/A. Zostaje tylko `L2.VOLLEY3.SHOTS/DOTS` (1 cel z 3 trafiony, 2 strzały); osobno `live L2.VOLLEY3` 3/0 PASS, w pełnym przebiegu pada za każdym razem (3 z 3) — zależność od stanu po poprzednich testach (ułożenie manekinów lub tura), nie od skilla; do zbadania osobno.
- Do zrobienia: `L2.ACE.*` pudło (wymuszone `AC(100)` nie daje pudła), przez to As przy zabójstwie niezbadany; diagnostyka `publicznosc[diag]` i `deto-trace` do wyłączenia przed wydaniem.

## 2026-12-05: atak okazyjny, Tempo i Ostatni trik (decyzje autora)
- **Atak okazyjny** liczy się jak zwykły atak: +1 Trick (B17, raz na rundę) i zeruje Rytm (Show). **Nie blokuje odzysku Tempa** na początku następnej tury: `Tempo.lua` zdejmuje znacznik `AT_TEMPO_ATTACKED` nałożony poza turą postaci (`M.CountsAttack(inTurn)`, stan `inTurn`), Osiris (`atkOsi`) też go nie liczy. Wcześniej atak okazyjny w turze wroga dawał +1, a odbierał +2/+3 odzysku.
- **Ostatni trik:** liczy się koniec poprzedniej własnej tury (0 Tricków), nie start tury: Trick zdobyty w turze wroga nie odbiera ułatwienia. `Tempo` podaje subskrybentom `tricksEnd`, `LastTrick.TricksFor` (bez zapisu końca tury, np. pierwsza tura walki: stan przed wypłatą Tempo).
- **Opisy:** Ostatni trik EN/PL (v4) wg nowej reguły. Tempo EN/PL (v5): usunięte „albo przechwycenie Odwrócenia uwagi” — opis przeczył kodowi i decyzji z 2026-12-03 (Strażnik mroku bez wpływu na Tempo). Bez wzmianki o ataku okazyjnym (decyzja autora).
- Testy state: `ST.EXTRA.*TRICKS_FOR.*`, `GRANT.OFFTURN`, `TEMPO_COUNTS.*`. `check_mod` PASS, offline static 1287/0, state 1220/0.
- **Wersja grywalna (decyzja autora):** wydanie bez logów (`build.ps1 -Release`; diagnostyka wyłączona przez `BuildInfo.release`, bez `Tests/` i mostu). Najpierw build deweloperski i testy w grze.

## 2026-12-05: testy w grze po zmianach Tempa / Ostatniego triku (build 16:41, sesja testowa)
- `static` 1153/0, `state` 1250/0, `live` 102/2 (tylko `L2.VOLLEY3.SHOTS/DOTS`, jak wcześniej; osobno 3/0), `combo` 141/0 (295 s). Brak regresji Tempa i Ostatniego triku (`C2.LASTTRICK.*`, `C.QUICK_X.*`, Tempo w combo PASS).
- Scenariusz „atak okazyjny w turze wroga” nie jest pokryty testem w grze: manekiny zamrożone (`C.DUMMY_FREEZE`) nie ruszają się, więc okazyjnego ataku nie ma; w logu 0 linii „tempo: atak poza tura”. Pokrycie: testy state (`GRANT.OFFTURN`, `TEMPO_COUNTS.*`). Do sprawdzenia ręcznie przez autora.
- Otwarte bez zmian: `L2.VOLLEY3` w pełnym przebiegu; As przy zabójstwie (wymuszone pudło nie działa).

## 2026-12-05 — tooltipy w stylu vanilli (polecenie autora)
- Opisy EN/PL skrócone, bez żargonu (Show → Rytm, dopłata → koszt, debuff → condition / efekt); zasady przeniesione z opisów skilli tylko tam, gdzie zmieniają decyzję gracza. Usunięte „There is more to come / Na tym się nie kończy” z progresji.
- Nazwy EN dopasowane do motywu scenicznego PL (PL bez zmian): Aimed Shot → Showstopper, Lacerating Arrow → Dealer's Choice, Detonator → The Prestige, Umbral Step → Flicker, Umbral Sentinel → Misdirection, Shadow Archer → Lights Out, Fabled Huntress → Hawkeye, Trickster's Edge → Trump Card, Vanishing Archer → Vanishing Act, Refund Ladder → Standing Ovation, Last Trick → Nothing Up My Sleeve, Long Show → Encore, Audience → Applause, Sleight of Hand → Shuffle; statusy Show N → Rhythm N, Surcharge → Cost; PL: Show → Rytm, Zwrot → Owacja, dopłata → koszt.
- 128 uchwytów z podbitą wersją; check_mod PASS, offline static/state PASS.
- Autor zatwierdził nowe nazwy EN (2026-12-05).

## 2026-12-06: liczby balansu i obrażenia z broni
- Wartości obrażeń objętych zmianą są w `tools/balans.json`, rozwijane w źródłach statów przez `{{VAL:KLUCZ}}`. `TRICKS_PER_LEVEL=3`; przyrost puli jest na poziomach 1, 4, 8, 12 i 16, także w wierszu multiclass na poziomie 1; premia `AT_TricksPool` pozostaje bez zmian.
- Rozdanie (5 wariantów), Gwóźdź programu (3 rangi), pierwszy cel Serii, Przebicie i pierwszy strzał Deszczu sztuczek zadają obrażenia i typ obrażeń głównej broni dystansowej. Gwóźdź nie dodaje Zręczności drugi raz.
- Statusowe strzały 2/3 Deszczu sztuczek i skoki Serii zachowują wcześniejsze stałe obrażenia zapisane jako makra balansu. To, czy statusowe `OnApplyFunctors` mogą użyć `MainRangedWeapon`, pozostaje do sprawdzenia w grze; nie zakładamy, że mogą.
