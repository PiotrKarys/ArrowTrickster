# Raport nocny, 2026-12-11 (03:30–ok. 05:00)

Wszystko jest zacommitowane **lokalnie**, bez wypychania. Nic z tej nocy nie było jeszcze testowane w grze.

## Gdzie co jest
- **`update/nowe-doty`** (katalog `ArrowTrickster_new`): poprawki bez decyzji projektowych. **Zainstalowany pak pochodzi z tej gałęzi.**
- **`nocne/rekomendacje`** (osobny katalog roboczy `C:\Users\piotr\Documents\BG3Mods\ArrowTrickster_rek`, baza `fc033a5`): rzeczy wymagające Twojej decyzji, wdrożone według mojej rekomendacji, po jednym commicie na pozycję. Opis: [`nocne_decyzje_do_przegladu.md`](nocne_decyzje_do_przegladu.md); plik jest tylko na tej gałęzi.

### Commity na `update/nowe-doty`
| Commit | Co |
|---|---|
| `b06f5a9` | Zgodność starych save'ów (puste `AT_Curtain` i `AT_QUICK_ON`, zdejmowane po wczytaniu), Twoje decyzje z 02:40, wyniki testów |
| `833164a` | Bis Wielkiego finału tylko na cel gotowy do detonacji; reset Gwoździa domyślnie trybem `remove`; diagnostyka Ukłonu `!at_bow`; ułamki w logach (Tempo i inne) |
| `498aeb1` | **Teleportujący strzał** (jeden skill; wróg: rzut na Charyzmę, sposób A; przełącznik `!at_tele mode a\|b\|c\|off`; bezpieczne lądowanie). **Nieprzyznany w progresji**: do testu użyj `!at_tele give` |
| `fc033a5` | 15 poprawek opisów i tooltipów według audytu ([`nocne_audyt_tooltipow.md`](nocne_audyt_tooltipow.md)) |
| `3e4f702` | Przeliczony model balansu `docs/BALANS_v7.md` |
| `052fb44` | Narzędzia testowe `!at_force miss on\|off\|once` (wymuszone pudło) i `!at_force oa` (próba ataku okazyjnego, z `--safe`) |

### Commity na `nocne/rekomendacje` (każdy da się cofnąć: `git revert <hash>`)
| Commit | Rekomendacja |
|---|---|
| `a7786dc` | R1: spowolnienie i unieruchomienie strzelca po Gwoździu tylko **do końca tury** (wcześniej zjadało połowę ruchu następnej tury; wzorzec DASH) |
| `bfb3956` | R2: reset Gwoździa po zabójstwie zdejmuje też karę ruchu i zwraca 3 m |
| `750a3cd` | R3: Teleportujący strzał przyznany na **poziomie 9** |
| `c3af592` | R4: status „Zręczne dłonie” przemianowany na „Przetasowanie: doping” (mylił się z „Szybkimi dłońmi”) |
| `4d1c024` | Dokument decyzji (też pozycje tylko opisowe: biegłości łuków, Teleport na listach Ukłonu, pasywka +3 m, Wyparowanie, kara za powtarzanie skilla) |

Żeby zagrać z rekomendacjami: przy wyłączonej grze uruchom `build.ps1` w `ArrowTrickster_rek`. Ta gałąź nie ma narzędzi `!at_force` ani nowego raportu balansu, bo powstała przed nimi; scalisz je, kiedy zdecydujesz.

## Bramki offline (puszczone przeze mnie na `update/nowe-doty` po ostatnim commicie)
- `gen_registry --check`: 0 różnic; `check_mod`: PASS
- static: 1585 PASS / 0 FAIL; state: 1321 PASS / 0 FAIL
- scenariusze: 14 PASS, 0 różnic; fuzz: 0 FAIL (400 sekwencji, seed 1; wcześniej 1000 sekwencji na kilku seedach)
- Na `nocne/rekomendacje`: static 1589 / state 1321, 0 FAIL. `check_mod` zgłasza tylko 6 FAIL o braku ikon `AT_Tricks.DDS`, które tworzy dopiero `build.ps1` (w nowym katalogu jeszcze go nie uruchamiano).

## Diagnozy
- **Ruch 5 m** ([`nocne_ruch_diagnoza.md`](nocne_ruch_diagnoza.md)):
  - Najpewniej przyczyną jest kara −50% po Gwoździu III. Zdejmuje się dopiero po odnowieniu ruchu na początku następnej tury, więc ta tura zaczyna się z połową ruchu.
  - Druga możliwość: mała rasa (7,5 m) z Obciążeniem daje dokładnie 5 m.
  - Rozstrzygnie to test 5-minutowy z dokumentu. Poprawka R1 jest na gałęzi rekomendacji.
- **Brak ruchu po resecie Gwoździa:** to nie błąd. Każdy Gwóźdź kosztuje 3 m, a III dodatkowo spowalnia o 50%, więc na drugi strzał zostaje za mało ruchu. Rozwiązanie: R2.
- **Ukłon przy 0 Trikach:** offline nie da się tego odtworzyć, po stronie Lua nic nie blokuje. Hipotezy:
  - (1) silnik sprawdza dostępność względem kosztu bazowego;
  - (2) po zużytej akcji obowiązuje płatna dopłata Szybkich sztuczek, bo jej warunek liczy się tylko przy nałożeniu.

  Próby w grze są niżej (U1).
- **Balans:** model daje AT ok. 135–140% Nightbringera na jednym celu (poz. 15: 116,8 obrażenia na turę, poz. 20: 138). W grze odczuwasz odwrotnie. Najpewniej to założenie modelu o pełnej puli Trików na start walki, a Ty wchodzisz z ok. 5. Warto policzyć model ze startem 5 Trików; to propozycja na następną serię balansu.

## Testy w grze (kolejność proponowana)
1. **Wczytanie starego save'a:** brak pętli CrashDump. W logu powinny być wpisy „zdjety stary status AT_QUICK_ON” i „zdjeta stara pasywka AT_Curtain”. Potem respec postaci (wybór B: Oklaski + Bis).
2. **Bis Wielkiego finału:** Prestiż odpala tylko na cel z „Gotowy do detonacji”. Bez takiego celu nic się nie dzieje.
3. **Gwóźdź po zabójstwie:** od razu dostępny ponownie (tryb `remove`).
4. **U1 Ukłon przy 0 Trikach** (`!at_bow` po Ukłonie):
   - próba A: akcja dostępna;
   - próba B: akcja zużyta.

   Wynik zapisz z logiem.
5. **Test ruchu:** z `nocne_ruch_diagnoza.md` (rasa, Obciążenie, ruch na starcie tury po turze z Gwoździem III i bez niego).
6. **Teleportujący strzał:** próby P1–P6 z `docs/CHECKLISTA_TESTU_GRA.md`, sekcja T. Wymagają manekinów, czyli `--safe` i bezpiecznego save'a testowego. Najpierw `!at_tele give`.
7. **Porażenie z bronią w ręce:** rozbrojenie (wcześniej manekiny nie miały broni). Jeśli rzut nie działa: `!at_shock fallback on`.
8. **Narzędzia testowe:**
   - `!at_force miss once` przed atakiem (As w rękawie);
   - `!at_force oa` z bronią wręcz w ręce (sekcja U checklisty).
9. **Opisy:** rzut oka na zmienione tooltipy (Mistrzostwo I–III, Wielki finał, Zgaszone światło, Deszcz, Przebicie).

## Do Twojej decyzji
- Rekomendacje R1–R4 (gałąź `nocne/rekomendacje`): przyjąć i scalić do `update/nowe-doty` czy cofnąć pojedynczo.
- Pozycje opisowe w `nocne_decyzje_do_przegladu.md`:
  - biegłości łuków i kusz;
  - Teleport na listach Ukłonu i Szybkich sztuczek;
  - pasywka +3 m ruchu;
  - koszt ruchu Gwoździa;
  - Wyparowanie;
  - narastająca kara celności.
- Audyt opisów, pozycje D:
  - opis Prestiżu „obok celu” → „za plecy celu” (dopiero po teście);
  - numeracja Rytmu.
- Czy przeliczyć balans ze startem ~5 Trików.

## Porządki
- `ArrowTrickster_rek` to katalog roboczy gita (`git worktree`). Po scaleniu albo odrzuceniu: `git worktree remove ..\ArrowTrickster_rek`.
- 202 pliki `CrashDump*.dmp` (ok. 130 MB) w `G:\SteamLibrary\steamapps\common\Baldurs Gate 3\bin`: do usunięcia, jeśli chcesz (nie ruszałem).
- `CLAUDE.md` wskazuje katalog `ArrowTrickster_main` i zakazuje `ArrowTrickster_new`. Agenci zgłaszali tę sprzeczność z bieżącą pracą. Do wyjaśnienia, który katalog jest teraz główny.

## Dopisek (rano, 2026-12-11): przegląd kodu i testy w grze
- `7199bd9`: 4 poprawki z przeglądu Lua:
  - koszt Szybkich sztuczek przelicza się po zwrocie akcji z Drabinki i od razu po wczytaniu save'a;
  - Teleport w trybie C ląduje bezpiecznie;
  - Teleport odtwarza swoje ustawienia po wczytaniu save'a bez restartu gry;
  - status resetu Gwoździa trwa 6 s (wcześniej znikał od razu).
- `004281a`: model balansu ma opcje `--start-tricks N` i `--out`. Przeliczenie odłożone, zostaje kod na przyszłość.
- `536e5ec`: automatyczne testy w grze:
  - 12 przypadków L6 z surowymi pomiarami silnika: ruch (H1), Ukłon przy 0 Trików, bis, Porażenie, Korozja, Okaleczenie, Kurtyna, Szybkie dłonie, As, Owacja, Teleport;
  - zrzut stanu `!at_obs` (tylko odczyt);
  - runner `tools/live_suite.py`, który bez `--safe` puszcza tylko obs i static.
- **Ukłon przy 0 Trikach** (przegląd danych), najbardziej prawdopodobna przyczyna:
  - warstwy płatne `AT_QUICK_COST_N` i `AT_IN_SHADOW` mają warunek `not HasStatus('AT_BOW_FREE')`, liczony tylko przy nałożeniu (T1.1), więc zostają aktywne obok darmowego wariantu z Ukłonu;
  - ewentualna poprawka w danych: `AT_BOW_FREE` bez `IF`, a jego `OnApplyFunctors` i `OnRemoveFunctors` nakładają warstwy płatne ponownie.

  Wstrzymane do pomiaru `L6.BOW_ZERO`, który to potwierdzi albo obali.
- Inne uwagi z przeglądu danych (do decyzji):
  - Teleport bez `IsHarmful`;
  - myląca nazwa `*_SLOW_PERCENT`: to „ruch do N%”, a nie „spowolnienie o N%”;
  - `SG_Condition` tylko w nowych DoT-ach;
  - koncept i progresja nadal piszą o „przełączniku” Szybkich sztuczek;
  - brak reguły `check_mod` łapiącej koszt 4 Trików, który cicho wypadnie z Ukłonu.
- Testy mutacyjne bramek: 4/4 zabite. Nowych mutantów dla nowych mechanik nie dopisałem.
