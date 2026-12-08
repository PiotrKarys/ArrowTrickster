# Raport: warstwa 1, po pierwszym teście w grze (2026-11-25)

Dla: agent planujący/analizujący. Kontekst projektu: `CLAUDE.md`, `Arrow_Trickster_koncept_v3.md` (pkt 16), `decyzje_i_zmiany.md`, `uuid_registry.md`.

## 1. Stan
- Warstwa 1 (szkielet) zbudowana i zainstalowana jako `ArrowTrickster.pak`. Poprawki przedtestowe (debug skill, ujednolicenie `RestoreResource`, reset Tempo na `OnCombatStarted`) są w paku.
- Test w grze: **nowa gra** (nie respec). Mod ładuje się sam, klasa jest wybieralna, postać startuje, pula Tricks działa zgodnie z projektem (2 z poziomu + bonus z modów Dex/Cha).

## 2. Potwierdzone testem
| Element | Wynik |
|---|---|
| Ładowanie moda, wybór klasy, start postaci | działa |
| Pula Tricks: 2 + bonus z `GetModifier(Dex)+GetModifier(Cha)` | działa (ryzyko z `GetModifier` zamknięte) |

## 3. Niezweryfikowane (nie zgłoszone w teście)
Tempo (+1 w turze, reset na wejściu w walkę, kolejność `OnCombatStarted` / `OnAttack` / `OnTurn`), odnowa 50% na krótkim odpoczynku (połowa maksimum czy brakującego), spell debugowy `AT_Debug_SpendTrick` (pusty `SpellProperties`), awans do poz. 13. Wymagają osobnego scenariusza testowego.

## 4. Problemy z testu

### A) Ikony: "not found" / brak metadanych tekstur
- **Klasa. Przyczyna pewna:** brak plików ikon klasy. Mody referencyjne trzymają je pod nazwą równą `Name` klasy, bez rejestru w lsx (grep: nazwa klasy występuje tylko w ClassDescriptions, Progressions, loca):
  - Nightbringer: `GUI/Assets/ClassIcons/NIGHTBRINGER_NB438.DDS` (300×300), `…/hotbar/…` (144), `GUI/AssetsLowRes/ClassIcons/…` (152).
  - Duskblade: `GUI/Assets/ClassIcons/Duskblade.DDS` (300), `…/hotbar/` (112). Mind Weaver: `MindWeaver.DDS` + `hotbar/`.
  - Nasz `Name` = `AT_ArrowTrickster`, w `GUI/` mamy tylko 6× `Tricks.DDS`.
- **Zasób Tricks. Przyczyna nieustalona.** Pliki leżą w tych samych 6 ścieżkach co `SoulEssence.DDS` Mind Weavera, pod nazwą równą `Name` zasobu, i są jego kopiami. Hipotezy: (1) ten sam ekran co brak ikony klasy, (2) wiersz opisu `ActionResource(Tricks,2,0)`: nasze ProgressionDescriptions wiążą się przez `Type`, MW przez `ProgressionTableId` (słabsza, bo Nightbringer też używa `Type`), (3) komunikat z innego miejsca UI. Brak folderu `Logs` w katalogu gry. Potrzebne: gdzie dokładnie i jaki tekst komunikatu.
- **Proponowana poprawka (czeka na zgodę autora):** własne placeholdery klasy fiolet+złoto (nieskompresowane DDS 300/144/152 px) w 3 ścieżkach. Bez kopiowania cudzych ikon.

### B) Ekwipunek startowy
- Test na nowej grze zmienia diagnozę: **hipoteza o respecu odpada.** `ClassEquipment` zadziałał, bo postać dostała ekwipunek z naszej listy (rapier to nasza druga pozycja, `WPN_Rapier`).
- `Equipment.txt` jest strukturalnie zgodny z `EQP_CC_Ranger` (`Shared/.../Stats/Generated/Equipment.txt:242-269`), wszystkie nazwy istnieją w danych vanilli. Błędu składni nie znaleziono.
- Decyzja autora: rapier na starcie nie przeszkadza, ważne że ekwipunek jest.
- **Otwarte:** autor nie potwierdził, czy longbow leży w ekwipunku, ani dlaczego aktywny jest rapier mimo `initialweaponset "Ranged"`. Nie blokuje playtestu. Jeśli longbowa brak, najpierw sprawdzić nazwę/ścieżkę `WPN_Longbow` w danych modów (w vanilli istnieje: `Weapon.txt:282`).

## 5. Decyzje do podjęcia przez autora
1. Zgoda na placeholdery ikon klasy (fiolet+złoto) czy inne źródło ikon.
2. Szczegóły "not found" przy Tricks (miejsce + tekst), żeby domknąć A.
3. Czy `WPN_Longbow` jest w ekwipunku (sprawdzenie w grze, 10 s).

## 6. Rekomendowana kolejność
1. Domknąć A (ikony klasy) i diagnozę ikony zasobu.
2. Przejść scenariusz z pkt 3 (Tempo, krótki odpoczynek, spell debugowy, poz. 13).
3. Dopiero potem warstwa 2a (Lacerating, Moc, Trick Shot), potem 2b. Plan w `decyzje_i_zmiany.md`.

## 7. Przypomnienie: do usunięcia przed wydaniem
`AT_DEBUG.txt`, `AT_Debug_Unlock` w `PassivesAdded` (2 miejsca), 4 wpisy `[DEBUG]` w `english.xml`. Szczegóły w `decyzje_i_zmiany.md`.
