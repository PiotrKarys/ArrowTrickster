# Niezależny raport audytowy: Arrow Trickster

**Data audytu:** 4 grudnia 2026 r.  
**Repozytorium:** [`PiotrKarys/classoutside`](https://github.com/PiotrKarys/classoutside)  
**Sprawdzony snapshot:** commit `b405facf56` (`main`, 2026-12-04)  
**Oceniana wersja projektu:** progresja v5, przebudowa „bez rang” z 4 grudnia 2026 r.  
**Charakter raportu:** niezależna ocena mechanik, balansu, architektury i gotowości do wydania. Nie jest to raport z testu uruchomionej gry.

---

## 1. Werdykt wykonawczy

Arrow Trickster ma wyraźną tożsamość: łucznik-sztukmistrz, który przygotowuje cele debuffami, buduje sekwencje różnych umiejętności, zużywa zasób **Tricks** i odzyskuje go przez określone zdarzenia. To dobry fundament klasy, a nie tylko łotr z podmienionymi nazwami ataków.

**Nie ma podstaw, aby uczciwie nazwać całą klasę bezwarunkowo przepakowaną.** Ma jednak kilka elementów, które mogą dawać przewagę większą niż wynikałoby z samego obrażenia jednego skilla:

1. **Bardzo wczesny Odskok (Evasion) na poziomie 1**, zamiast standardowego poziomu 7.
2. **Tarcza ze sztuczek**, która zamienia wydawanie zasobu ofensywnego w tymczasowe punkty życia. To znaczy, że część kosztu każdej sztuczki wraca jako obrona.
3. **Salwa z 2–3 strzałami i osobnym rzutem na DoT dla każdej strzały**, co skaluje się z liczbą celów w obszarze.
4. **Detonator**, który łączy natychmiastowy burst, pozostałe tiki DoT-ów i Moc w jednym użyciu bez zużycia akcji.
5. **Ekonomia dodatkowych akcji i zasobu**: Szybkie sztuczki, Drabinka, Tempo, As w rękawie, Publiczność, Ukłon i Wielki finał mogą się wzajemnie wzmacniać.

Największy problem audytowy nie polega jednak na znalezieniu jednej liczby do nerfa. **Aktualny model balansu nie odzwierciedla już obecnej wersji mechanik.** `tools/balance_model.py` i `docs/BALANS_v4.md` opisują starszą wersję: zawierają Echo, stare rangi, stare statusy, poprzedni model Salwy i starszą ekonomię. Ich procentów nie należy używać jako dowodu, że obecna wersja v5 jest dobrze zbalansowana.

**Moja ocena:** projekt ma dobry rdzeń i sensowną architekturę modułową, ale przed uznaniem go za zbalansowany lub gotowy do publikacji potrzebuje nowego modelu v5, pełnego testu w BG3 po przebudowie z 4 grudnia i uporządkowania nieaktualnej dokumentacji.

### Ocena obszarów

| Obszar | Ocena | Uzasadnienie |
|---|---|---|
| Tożsamość i pomysł klasy | Dobra | Motyw występu, trików, kart i sekwencji jest spójny z mechaniką. |
| Różnorodność mechanik | Wysoka | Klasa ma setup, mobilność, AoE, burst, defensywę i kontrolę. |
| Balans obrażeń | Niepotwierdzony | Model v4 jest nieaktualny dla v5, a nowa Salwa istotnie zmienia obrażenia grupowe. |
| Balans obrony | Ryzyko wysokie | Evasion L1 oraz Tarcza i Kurtyna mogą dawać bardzo mocną ochronę. |
| Ekonomia akcji i Tricks | Ryzyko wysokie | Wiele niezależnych źródeł odzysku i zwrotów może tworzyć silne łańcuchy. |
| Architektura techniczna | Dobra z zastrzeżeniami | Mechaniki są rozdzielone na moduły Lua, a rejestr jest źródłem list; istnieje jednak sporo zależności od kolejności zdarzeń i stanu silnika. |
| Testy offline | Dobre | Według dziennika: check_mod PASS, testy statyczne bez błędów, symulacje po zmianach bez błędów. |
| Testy w grze po przebudowie v5 | Niepotwierdzone | Nie znalazłem dowodu na pełny test nowego pakietu w działającej grze. |
| Gotowość do wydania | Jeszcze nie | Brakuje aktualnego modelu balansu v5, potwierdzonego testu runtime i spójnych dokumentów wydaniowych. |

---

## 2. Zakres i metoda audytu

Sprawdziłem aktualny snapshot repozytorium, w szczególności:

- progresję i selektory w `Public/.../Progressions/Progressions.lsx`;
- źródłowe pliki statystyk w `tools/stats_src/`;
- rejestr mechanik `tools/at_registry.json`;
- generowane i źródłowe pliki Lua w `Mechanics/` oraz kolejność ich ładowania w `BootstrapServer.lua`;
- aktualne opisy decyzji w `decyzje_i_zmiany.md`;
- specyfikację przebudowy bez rang `docs/PRZEBUDOWA_BEZ_RANG.md`;
- progresję `docs/projekt_progresji.md`;
- model balansu i raport v4;
- listę znanych problemów i testów zapisanych w dokumentacji projektu.

Wnioski oznaczam jako:

- **Potwierdzone w kodzie** – wynika bezpośrednio z aktualnych danych lub Lua.
- **Potwierdzone testami offline** – ma odzwierciedlenie w wynikach zapisanych w repozytorium.
- **Ryzyko / hipoteza balansu** – mechanika tworzy potencjalnie mocną interakcję, ale wymaga pomiaru w realnej walce.
- **Do weryfikacji w grze** – zachowanie zależy od BG3/Script Extendera i nie można go rozstrzygnąć samym odczytem kodu.

Nie modyfikowałem repozytorium, nie wykonywałem commitów ani pushy. Nie uruchamiałem BG3 i nie przeprowadzałem testu w działającej grze. W drzewie sprawdzonego repozytorium nie znalazłem gotowego pliku `.pak`, więc nie potwierdzam, że końcowy pakiet v5 został zbudowany i zainstalowany.

---

## 3. Aktualny projekt: co faktycznie zawiera wersja v5

### 3.1. Progresja poziomów

| Poziom | Aktualny element progresji |
|---:|---|
| 1 | Triki, Rozdanie, Atut sztukmistrza (Moc + As w rękawie), Odskok |
| 2 | Deszcz sztuczek (Salwa), Mignięcie |
| 3 | Tarcza ze sztuczek, wybór A: Tempo / Showman, wybór B: Kurtyna / Publiczność / Bis |
| 4 | Atut, Szybkie sztuczki, Rozszczepiony |
| 5 | Mistrzostwo trików I: Gwóźdź programu + Przetasowanie; większa pula Tricks |
| 6 | Brak nowej mechaniki klasy |
| 7 | Mistrzostwo trików II, Cienisty łucznik |
| 8 | Atut, Przebicie, Drabinka zwrotów |
| 9 | Większa pula Tricks, drugi wybór A i drugi wybór B |
| 10 | Detonator, Strażnik mroku |
| 11 | Mistrzostwo trików III |
| 12 | Atut, Baśniowa łowczyni |
| 13 | Ostatni wybór B; wymaga UnlockLevelCurve |
| 14 | Znikający łucznik |
| 15 | Brak nowej mechaniki klasy |
| 16 | Atut |
| 17 | Ostatni trik, większa pula Tricks |
| 18 | Wielki pokaz |
| 19 | Brak nowej mechaniki klasy |
| 20 | Wielki finał |

Wersja v5 usuwa większość rang umiejętności. Rangi pozostają dla dwóch umiejętności rozwijanych przez Mistrzostwo trików: **Gwoździa programu** i **Przetasowania**. Rozszczepiony został przesunięty na poziom 4. Przebicie, Rozdanie, Salwa i Mignięcie są pojedynczymi umiejętnościami bez drabinek rang.

### 3.2. Zasób Tricks

Zasób ma kilka źródeł:

- baza 2 Tricks na poziomie 1;
- wzrost puli o 2 na poziomach 5, 9 i 17;
- dodatkowa pula zależna od modyfikatorów Zręczności i Charyzmy: `floor((DEX mod + CHA mod) / 4)`;
- krótki odpoczynek przywraca 50% puli, długi odpoczynek pełną pulę;
- zwykły atak łukiem, jeśli trafi, zwraca 1 Trick raz na rundę;
- wybrane pasywki i zdarzenia mogą odzyskać Tricks.

To nie jest zwykła pula punktów many. To jednocześnie koszt ataków, paliwo dla mobilności, źródło dodatkowej obrony i część systemu kombinacji.

### 3.3. Najważniejsze umiejętności i koszty

| Umiejętność | Odblokowanie | Koszt / ograniczenia | Funkcja |
|---|---:|---|---|
| Rozdanie | 1 | Akcja + 1 Trick | Atak 1k8 + Zręczność + premia poziomowa; rzut na DoT z ułatwieniem. |
| Salwa | 2 | Akcja + 2 Tricks | Obszar 3 m; 2–3 strzały po 1k4 na cel; każda strzała osobno próbuje nałożyć jeden DoT z wybranej pary. |
| Mignięcie | 2 | Pierwsze użycie: akcja dodatkowa; kolejne: 2 Tricks bez akcji dodatkowej, 1 Trick w cieniu | Mobilność; bez limitu użyć poza pulą zasobu. |
| Rozszczepiony | 4 | Akcja + 1 Trick; dalsze skoki podnoszą łączny koszt | Łańcuch do pięciu celów, dodatkowe koszty za odbicia. |
| Gwóźdź programu | 5 / rangi z Mistrzostwa | Akcja + 2 Tricks + 3 m ruchu; raz na turę | Mocny atak pojedynczego celu, rosnący z rangą. |
| Przetasowanie | 5 / rangi z Mistrzostwa | Akcja dodatkowa; raz na walkę | Odzyskuje Tricks zależnie od Charyzmy; wyższe rangi dodają wsparcie. |
| Przebicie | 8 | Akcja + 2 Tricks | Atak liniowy, obrażenia i dodatkowy efekt po spełnieniu warunków rzutu. |
| Detonator | 10 | 3 Tricks, bez kosztu akcji, raz na walkę | Cios sztyletem, burst za debuffy i natychmiastowe pozostałe tiki DoT. |
| Wielki finał | 20 | Akcja dodatkowa, raz na walkę | Aktywuje trzy bezpłatne dopłaty Szybkich sztuczek, później koszty 1 / 4 / 8. |

Koszty i ograniczenia pochodzą z bieżących plików statystyk i rejestru. Szczegóły poszczególnych umiejętności zależą również od warunków, statusów i listenerów Lua.

---

## 4. Ocena balansu względem BG3 i D&D

### 4.1. Szkielet łotra i problem Odskoku na poziomie 1

Klasa korzysta ze szkieletu łotra, ale otrzymuje `AT_Evasion` już na poziomie 1. W danych jest to pasywka z `AreaDamageEvade()`, czyli mechanika unikania części obrażeń obszarowych przy odpowiednich rzutach obronnych, a nie ogólna redukcja każdego otrzymanego obrażenia.

W bazowym BG3 łotr otrzymuje Evasion na poziomie 7. W D&D 2024 łotr również otrzymuje tę cechę na poziomie 7. Arrow Trickster dostaje ją więc sześć poziomów wcześniej. To **potwierdzony odstęp od standardowego tempa progresji**, ale nie dowód przypadkowego błędu: decyzja o pozostawieniu Odskoku na poziomie 1 została wcześniej świadomie przyjęta.

Moja ocena: to największy pojedynczy bonus defensywny na wczesnych poziomach. W połączeniu z Tarczą ze sztuczek może sprawić, że klasa będzie znacznie trudniejsza do zabicia niż łotr, na którym bazuje. Nie rekomenduję automatycznego przenoszenia Evasion na 7 bez przetestowania klasy, ale trzeba świadomie uwzględnić tę przewagę w bilansie poziomów 1–6.

Źródła porównawcze: [BG3 Rogue](https://bg3.wiki/wiki/Rogue), [oficjalne zasady D&D 2024 – klasy](https://www.dndbeyond.com/sources/dnd/br-2024/character-classes).

### 4.2. Extra Attack i akcje

Łotr w BG3 nie otrzymuje standardowego Extra Attack. Wojownik, łowca, mnich i paladyn otrzymują je na poziomie 5, a wojownik dostaje ulepszoną wersję na poziomie 11, pozwalającą na trzy ataki w ramach akcji ataku.

Arrow Trickster nie powinien być porównywany wyłącznie liczbą zwykłych strzałów. Zamiast standardowego Extra Attack ma własne umiejętności, Szybkie sztuczki, sekwencje Showmana i zwroty akcji z Drabinki. To może być poprawny wybór projektowy, ale oznacza, że **ekonomia akcji jest centralnym elementem balansu klasy**.

Największe ryzyko nie musi wynikać z jednego wysokiego rzutu obrażeń. Może wynikać z wykonania wielu różnych skilli w jednej turze, przy częściowym odzyskiwaniu Tricks i odświeżaniu akcji dodatkowych.

Źródło: [BG3 Extra Attack](https://bg3.wiki/wiki/Extra_Attack), [BG3 Fighter](https://bg3.wiki/wiki/Fighter).

### 4.3. Poziomy 13–20

Podstawowa gra BG3 ma limit poziomu 12. Poziomy 13–20 wymagają zewnętrznego moda UnlockLevelCurve. `meta.lsx` opisuje to wymaganie w opisie klasy, ale ULC nie występuje jako twarda zależność modułu w `meta.lsx`.

To oznacza, że użytkownik bez ULC może korzystać z podstawowej części klasy, ale nie otrzyma pełnej progresji do 20. Nie jest to automatycznie błąd, lecz trzeba dobrze oznaczyć wymaganie na stronie moda i w instrukcji instalacji.

Źródło: [Larian – Community Update 20, limit poziomu BG3](https://baldursgate3.game/news/community-update-20-a-dragonborn-a-half-orc-a-monk-walk-into-a-tavern_76).

---

## 5. Najważniejsze ryzyka balansu

### 5.1. Tarcza ze sztuczek: zasób ofensywny staje się obroną

**Potwierdzone w kodzie:** każde wydanie Tricks podczas walki może wygenerować tymczasowe HP. Wartość na jeden wydany Trick to `max(1, DEX modifier + CHA modifier)`. Normalny limit sumy HP nadanych przez Tarczę wynosi `3 × poziom klasy`. Kurtyna podnosi limit do `4 × poziom` i na początku walki dodaje Tarczę jak za dwa wydane Tricks.

Przykład przy łącznym modyfikatorze DEX + CHA równym 8:

| Poziom klasy | Limit normalny | Limit z Kurtyną |
|---:|---:|---:|
| 3 | 9 | 12 |
| 5 | 15 | 20 |
| 10 | 30 | 40 |
| 20 | 60 | 80 |

Wartość początkowej Tarczy z Kurtyny jest dodatkowo ograniczona limitem. Przy poziomie 3 dwa Tricks dałyby 16 HP, ale limit Kurtyny wynosi 12.

To mocna synergia: używanie ofensywnych skilli, dopłacanie do Szybkich sztuczek czy kolejne Mignięcia daje jednocześnie efekt bojowy i osłonę. Zasób wydany na obrażenia nie jest więc w pełni „stracony”.

**Ryzyko techniczne:** BG3 przechowuje tymczasowe HP w jednej wspólnej puli. `Shield.lua` prowadzi własne śledzenie części tej puli i używa polityki `shield_last`, aby usuwać odpowiednią część po walce. Przy wielu źródłach tymczasowego HP, zmianie maksymalnego HP i obrażeniach między zdarzeniami może pojawić się różnica między tym, co mod uważa za własną Tarczę, a tym, co faktycznie pozostało.

**Rekomendacja:** nie zmieniać jeszcze wzoru w ciemno. Najpierw przetestować rzeczywistą wartość Tarczy, łączenie z innymi źródłami temp HP, kolejność pochłaniania obrażeń oraz sprzątanie po walce i po wczytaniu save'a. Dopiero potem decydować o obniżeniu wartości na Trick, limitu lub obu.

### 5.2. Salwa: największa zmiana obrażeń obszarowych w v5

Nowa Salwa jest istotnie inna niż wersja opisana w starszym audycie:

- pole działania ma 3 m;
- każdy cel otrzymuje 2 albo 3 strzały, losowo 50/50;
- każda strzała zadaje 1k4 obrażeń kłutych bez premii;
- każda strzała wykonuje oddzielny rzut k20 od 10, czyli 55% szans powodzenia;
- każda udana próba wybiera jeden DoT z pary przypisanej do wariantu i przechodzi przez Kubek;
- Moc jest aktywowana raz na cel, a nie raz na każdą strzałę;
- dodatkowe strzały są rozstrzygane przez Lua i statusy obrażeń, a nie jako niezależne pełne ataki broni.

Warianty to:

| Wariant | Rodziny DoT |
|---|---|
| Krwawa mgła | Krwawienie + Trucizna |
| Zgnilizna | Trucizna + Podpalenie |
| Krwawy żar | Krwawienie + Podpalenie |

Średnia liczba strzał na cel wynosi 2,5. Średnio na cel przypada więc 2,5 × 1k4 obrażeń początkowych oraz 2,5 × 55% ≈ 1,375 udanej próby nałożenia DoT, przed uwzględnieniem Kubka i odporności. Przy czterech celach w obszarze skala efektu jest wielokrotnie większa niż przy jednym celu.

To nie oznacza, że Salwa jest automatycznie za mocna. Oznacza, że jej nie da się rzetelnie ocenić na jednym manekinie. Trzeba mierzyć obrażenia i liczbę skutecznych aplikacji na grupie 3–5 wrogów.

**Rekomendacja:** w modelu v5 traktować Salwę jako osobny silnik obrażeń obszarowych i symulować zarówno liczbę trafionych celów, jak i rozkład 2/3 strzał oraz niezależne rzuty na DoT. Nie przyjmować jednego stałego mnożnika obrażeń.

### 5.3. Kubek DoT-ów: narastanie w czasie

Aktualny model Kubka:

1. Jeśli rodzina DoT nie występuje na celu, nakładany jest poziom I na 1 turę.
2. Każde kolejne udane nałożenie dodaje 1 turę.
3. Bis dodaje 2 tury zamiast 1; pierwsze nałożenie trwa wtedy 2 tury.
4. Przy 4 turach lub więcej, jeżeli rodzina nie osiągnęła maksimum, status awansuje o poziom i czas resetuje się do 2 tur.
5. Poziom maksymalny DoT wynosi V, a maksymalny czas na tym poziomie 4 tury.
6. Zguba ma poziomy I–II i działa jako kara do ataków oraz rzutów obronnych.

Obrażenia DoT rosną z poziomem: 1k4, 2k4, 3k4, 4k4 i 5k4 na tik. Oznacza to, że Salwa może równocześnie zadawać początkowe obrażenia i przyspieszać budowę długotrwałego DoT.

**Ryzyko techniczne:** Kubek ma pamięć krótkoterminową `pending` na 1500 ms, żeby kilka aplikacji w krótkim odstępie nie nadpisało sobie stanu. Salwa planuje kolejne strzały co 600 ms. Te wartości zostały dobrane tak, by współpracować, ale zachowanie musi być sprawdzone w rzeczywistym silniku przy trzech trafieniach tej samej rodziny, statusach odporności, zmianie poziomu DoT i śmierci celu.

**Rekomendacja:** podczas testu w grze obserwować dokładnie sekwencję I/1 tura → I/2 → I/3 → awans II/2 tury, a następnie analogiczne przypadki dla Bis i maksymalnych poziomów. Testy czystej funkcji Kubka nie potwierdzają jeszcze, że BG3 zawsze aktualizuje czas statusu tak, jak oczekuje Lua.

### 5.4. Detonator: bardzo wysoki sufit obrażeń

**Potwierdzone w kodzie:** Detonator jest dostępny raz na walkę, kosztuje 3 Tricks, nie zużywa akcji i wymaga trzech różnych rodzin własnych DoT-ów na celu. Wymaga sztyletu w głównej ręce i nie może być użyty przy aktywnym ograniczeniu z Gwoździa programu.

Po wykonaniu ciosu mechanika:

- nalicza 2k10 obrażeń za każdą grupę własnych debuffów na celu;
- dodaje Moc;
- natychmiast realizuje wszystkie pozostałe tiki własnych DoT-ów, których kość zależy od poziomu statusu i pozostałego czasu;
- usuwa własne debuffy;
- zwraca 3 Tricks, jeśli cios zabije cel w określonym oknie czasowym.

Przykładowy **teoretyczny pułap**, nie typowy wynik walki: trzy DoT-y na poziomie V, każdy z czterema pozostałymi turami, oznaczają 3 × 20k4, czyli średnio 150 obrażeń z tików. Jeżeli na celu są dodatkowo dwie inne grupy AT liczone do ciosu (np. Zguba i Powalenie), dochodzi 5 × 2k10, czyli średnio 55, oraz Moc 3k4, średnio 7,5. Łącznie około **212,5 średnich obrażeń** przed uwzględnieniem trafienia, odporności i innych zasad.

Ten scenariusz wymaga długiego przygotowania i bardzo sprzyjających warunków. Nie wolno przedstawiać go jako normalnego DPS klasy. Jest jednak wystarczająco wysoki, aby uzasadniał osobny test i sprawdzenie, czy wielokrotne przygotowanie DoT-ów rzeczywiście jest możliwe w typowej walce.

Ważny szczegół: warunek gotowości sprawdza trzy różne rodziny DoT, ale sam cios może liczyć także inne grupy statusów AT. To rozróżnienie powinno być jasne w tooltipie i w opisie umiejętności.

**Rekomendacja:** zachować fantasy „przygotuj cel, a potem zakończ występ”, ale nie wzmacniać jednocześnie obu składników burstu. Jeżeli w realnej walce liczby będą za wysokie, najczystsze warianty regulacji to limit tików detonowanych na rodzinę albo ograniczenie bonusowych grup debuffów liczonych do 2k10. Nie rekomenduję zmiany bez danych z gry.

### 5.5. Gwóźdź programu: silny burst pojedynczego celu

Na najwyższej randze formuła z aktualnych danych to `1d8 + poziom postaci + 2 × modyfikator Zręczności + 4d8`, raz na turę. Przy poziomie 11 i modyfikatorze Zręczności +5 daje to średnio:

- 1k8 = 4,5;
- poziom = 11;
- 2 × Zr = 10;
- 4k8 = 18;
- razem **43,5 średnich obrażeń** przed MOC, trafieniem, krytykiem i modyfikatorami ekwipunku.

Jeśli cel ma już debuff AT, Moc na poziomie 11 dodaje 3k4, czyli średnio 7,5. Łącznie to około **51 średnich obrażeń na trafieniu** przed odpornościami.

To mocny atak, ale ma koszt akcji, 2 Tricks, 3 m ruchu i ograniczenie raz na turę. Sam wysoki wynik nie rozstrzyga więc o przepakowaniu. Trzeba porównywać cały obrót klasy w turze i uwzględniać szansę trafienia, krytyki, koszt zasobu oraz konkurencyjne opcje.

Dodatkowe ryzyko: Mistrzostwo I nakłada karę -1 do rzutu ataku Gwoździa rangi I. Mistrzostwo II usuwa tę karę przez zastąpienie spella rangą II. Mistrzostwo III zwiększa kość celowania do 4k8. Należy sprawdzić w grze, czy status `AT_AIMED_SLOWED` na najwyższej randze działa dokładnie zgodnie z zamiarem i nie blokuje ruchu w nieoczekiwany sposób.

### 5.6. Szybkie sztuczki i Wielki finał

Szybkie sztuczki pozwalają kolejnym skilliom w turze nie zużywać akcji, ale doliczają rosnący koszt Tricks: 1 / 2 / 4 / 8. Wielki finał daje trzy pierwsze dopłaty bezpłatnie, a później kosztuje 1 / 4 / 8.

To skuteczny system ograniczający spam umiejętności, ale jego działanie zależy od kilku warstw naraz:

- podstawowego kosztu umiejętności;
- dopłaty Szybkich sztuczek;
- zniżki w cieniu;
- Ukłonu, który zeruje koszt bazowy Tricks dla następnego skilla, ale nie kasuje dopłaty Szybkich sztuczek;
- wyjątków takich jak Detonator i Mignięcie;
- Tarczy, która obserwuje faktyczne wydanie Tricks.

Największe ryzyko to nie sam koszt 1/2/4/8, tylko błędne nałożenie wariantu kosztu w interfejsie albo podwójne zastosowanie/ominięcie jednej z warstw.

**Rekomendacja:** testować rzeczywiste rzuty przez pasek akcji, nie tylko przez `Osi.UseSpell`. W dokumentacji projektu jest już informacja, że `Osi.UseSpell` w testach może omijać koszty i cooldowny. `!at_watch` powinien być podstawowym źródłem prawdy o koszcie w rzeczywistej grze.

### 5.7. Drabinka i zwroty akcji

Drabinka może przyznawać kolejno:

1. zwrot akcji;
2. zwrot akcji dodatkowej;
3. zwrot 1 Tricka.

Źródła obejmują między innymi krytyk, zabójstwo i czwarty skill w sekwencji. Kod ma ograniczenia użycia źródeł w turze; zwrot akcji nie przekroczy maksymalnego zasobu, jeżeli akcja nie została wcześniej wydana.

Mimo tych ograniczeń system wchodzi w interakcję z QuickTricks, Showmanem, krytykami Baśniowej łowczyni, zabójstwami i zasobem. To może dawać bardzo długie tury, szczególnie na poziomach 12–20.

**Rekomendacja:** testy kombinacji powinny rejestrować liczbę rzeczywiście wykonanych akcji, skilli i zwrotów na turę. Szczególnie ważne są tury z krytykiem, zabójstwem przez DoT i czwartym różnym skillem. Nie wystarczy testować każdego źródła Drabinki osobno.

### 5.8. Tempo kontra Showman: nierówny start wyboru A

Wybór A na poziomie 3 daje Tempo albo Showmana. Drugi element z tej samej listy odblokowuje się na poziomie 9. Do tego czasu są to realnie różne warianty:

- Tempo daje na początku pierwszej tury +1 Trick, a w kolejnych turach +3, jeżeli poprzednia tura zakończyła się z 0 Tricks, lub +2, jeżeli pozostał co najmniej 1 Trick. Zwykły atak w poprzedniej turze zeruje ten zwrot.
- Showman buduje premię za sekwencję różnych skilli, ale sam nie daje takiego stałego dochodu zasobu.

Poprzedni model v4 wskazywał, że Showman bez Tempa na poziomach 3–8 wypadał słabiej od wariantu z Tempem. To jest **sygnał ostrzegawczy historyczny, nie aktualny wynik dla v5**, ponieważ model nie uwzględnia obecnej wersji Salwy, Kubka i progresji.

Na poziomie 9 każdy ma już oba elementy A. Jeśli celem projektu są różne style gry, aktualne wybory nie tworzą trwałych specjalizacji. Jeśli celem jest tylko wybór kolejności odblokowania, obecne rozwiązanie może być poprawne.

**Rekomendacja:** podjąć świadomą decyzję projektową, czy wybory A/B mają budować trwałe archetypy, czy tylko określać kolejność uzyskiwania narzędzi. Nie zmieniałbym selektorów wyłącznie dlatego, że oba warianty są ostatecznie dostępne.

### 5.9. Podwójne skalowanie DEX + CHA

Klasa ma kilka systemów korzystających z obu cech:

- DEX wpływa na ataki, AC i obrażenia części skilli;
- CHA wpływa na Showmana, Wielki pokaz, Przetasowanie i pulę Tricks;
- Tarcza ze sztuczek liczy sumę modyfikatorów DEX i CHA.

To mocna synergia. Może być zamierzona, ponieważ wymusza inwestowanie w dwie cechy, ale w BG3 ekwipunek i premie do cech mogą znacząco zmniejszyć koszt takiego rozwoju.

**Rekomendacja:** w modelu v5 policzyć kilka profili statystyk, a nie jeden idealny zestaw. Minimum: DEX priorytet, DEX/CHA zbalansowane, build z talentem ofensywnym zamiast maksymalizacji CHA. W obliczeniach obronnych uwzględnić też wpływ na AC i Tarcze.

### 5.10. Strażnik mroku i Znikający łucznik

Strażnik mroku ma postawę przełączaną i dwa przechwycenia na walkę: pierwsze za 2 Tricks, drugie za 4. W danych przerwanie jest `OnSpellCast`, obejmuje pobliskie i dalsze cele, ma zasięg 18 m i używa `Counterspell()`. W pliku przerwania nie ma jawnego kosztu `ReactionActionPoint`, w przeciwieństwie do Znikającego łucznika.

Znikający łucznik korzysta z `OnPreDamage`, kosztuje standardową reakcję oraz 1 Trick i ma cooldown raz na walkę.

To istotna różnica. Strażnik może potencjalnie przechwytywać ataki bez standardowego kosztu reakcji, ale ma ograniczenie do dwóch aktywacji i koszt zasobu. Komentarze w źródłach również wskazują, że Strażnik nie zużywa punktu reakcji.

**Do weryfikacji w grze:** czy Strażnik rzeczywiście nie zużywa reakcji BG3, czy może być aktywowany w sytuacjach, w których gracz wykorzystał już reakcję, jak działa z niewidzialnością, zasięgiem i linią widzenia oraz czy `Counterspell()` kończy wszystkie odpowiednie ataki. To może być mocna cecha obronna, ale nie należy zakładać jej pełnego zachowania na podstawie samego opisu.

### 5.11. „Mój debuff” oznacza status AT, nie konkretnego autora

W przebudowie z 4 grudnia sprawdzanie źródła statusu zostało celowo uproszczone. Mechaniki takie jak Moc, As, Publiczność i Detonator rozpoznają statusy klasy AT przez `HasStatus`, a nie przez identyfikację konkretnej postaci, która je nałożyła.

W praktyce w kooperacji lub przy kilku postaciach AT debuff założony przez inną postać tej klasy może być traktowany jako „mój”. To jest aktualna decyzja implementacyjna, ale sformułowanie „mój debuff” może być mylące.

**Rekomendacja:** w opisach używać precyzyjniejszego sformułowania, np. „debuff nałożony przez Arrow Trickster”, jeśli ma chodzić o dowolny status AT, albo „twój debuff”, jeśli planowane jest ponowne rozróżnienie właściciela. Wykonać test co-op / dwóch postaci AT.

---

## 6. Pominięte wcześniej kwestie techniczne

Poniższe punkty nie muszą oznaczać błędów w działaniu. Są to obszary, które wymagają poprawy, potwierdzenia lub porządnego testu.

### 6.1. Model balansu nie odpowiada wersji v5

To najważniejszy brak, jaki znalazłem przy ponownym sprawdzeniu repozytorium.

`tools/balance_model.py` nadal zawiera założenia starszego projektu:

- Echo jako umiejętność;
- Rozszczepiony od poziomu 5;
- stare statusy Spowolnienia i Odsłonięcia;
- starszy model rang Rozdania i Salwy;
- wcześniejsze założenia dotyczące liczby akcji i kosztów;
- poprzednią logikę DoT-ów oraz Detonatora;
- Salwę opisaną niezgodnie z aktualnym modelem 2–3 strzał.

`docs/BALANS_v4.md` jest raportem dla poprzedniego zestawu reguł. Jego wyniki – np. procenty klasy względem topowych buildów albo ocena użyteczności Detonatora – **nie są miarodajne dla v5**.

Nowa Salwa ma losowe 2–3 strzały i osobne próby DoT dla każdej strzały. Nowy Kubek przechowuje poziomy I–V i czas statusu. Detonator zamienia pozostałe tiki na natychmiastowe obrażenia. Model v4 nie odtwarza tych interakcji. To tak, jakby oceniać nowy silnik na podstawie benchmarku starej wersji.

**Działanie:** przygotować `balance_model_v5.py` albo gruntownie przebudować istniejący model. Dopiero potem publikować twardy werdykt DPS.

### 6.2. Nieaktualna dokumentacja i komentarze źródłowe

W repozytorium są rozbieżności względem wersji v5:

| Plik | Problem | Zalecenie |
|---|---|---|
| `docs/STAN_PROJEKTU.md` | Nadal opisuje stan z 2 grudnia, progresję v4, starszy build, Echo i poprzednie testy. | Zastąpić aktualnym stanem v5 lub przenieść do archiwum. |
| `docs/AUDYT_DO_ZROBIENIA.md` | Lista audytowa opisuje starą progresję i stare umiejętności; część testów nie odpowiada wersji po 4 grudnia. | Oznaczyć jako historyczny audyt v4 i stworzyć checklistę v5. |
| `docs/projekt_progresji.md` | Nagłówek nadal mówi, że aktualna jest wersja 4, choć na końcu jest sekcja v5 oznaczona jako aktualna. | Poprawić nagłówek i spis treści. |
| `docs/PRZEBUDOWA_BEZ_RANG.md` | Zadanie 1 w pierwotnym opisie mówi o Rozszczepionym na poziomie 5, a późniejszy dodatek przenosi go na poziom 4. | Zwinąć wyjątek do jednej, aktualnej specyfikacji. |
| `tools/at_registry.json` | Opis rejestru w `_opis` odwołuje się do progresji v4 / 2 grudnia. | Uaktualnić metadane do v5. |
| `BootstrapServer.lua` | Komentarz nagłówkowy nadal opisuje progresję v4. | Zaktualizować komentarz. |
| `tools/stats_src/Spell_Projectile.txt` | Komentarz przy Rozszczepionym mówi o poziomie 5, choć obecnie jest na 4. | Poprawić komentarz. |
| `tools/stats_src/Spell_Zone.txt` | Komentarz opisuje efekt rangi II Przebicia, który został usunięty. | Zaktualizować komentarz i potwierdzić, że nie ma osieroconych opisów. |
| `docs/ANIMACJE_PROPOZYCJE.md` | Nadal opisuje stare warianty Rozdania i Salwy, w tym usunięte statusy. | Dopasować listę animacji i efektów do czterech wariantów Rozdania i trzech wariantów Salwy. |

Rozbieżności w komentarzach nie zawsze wpływają na grę, ale utrudniają kolejne sesje pracy i zwiększają ryzyko, że następna zmiana zostanie wykonana według nieaktualnego opisu.

### 6.3. Testy i narzędzia deweloperskie są ładowane razem z klasą

`BootstrapServer.lua` ładuje kolejno mechaniki, a następnie również TestRunner, wszystkie zestawy testów, Live/Combo, CombatLog, Watch, Diag, Spawn, Probe i Bridge.

To może być świadome rozwiązanie na etapie budowy moda. W wersji publikacyjnej trzeba jednak ocenić, czy cały zestaw narzędzi diagnostycznych powinien pozostać ładowany:

- zwiększa liczbę aktywnych listenerów i kodu inicjalizacyjnego;
- wystawia komendy testowe i diagnostyczne w wydaniu dla gracza;
- utrudnia rozdzielenie zachowania produkcyjnego od zachowania testowego;
- zwiększa ryzyko, że mechanika testowa lub most plikowy wejdzie w konflikt z normalną rozgrywką.

**Rekomendacja:** wprowadzić jawny przełącznik `DEV_BUILD` albo osobny bootstrap produkcyjny. W wydaniu zostawić tylko niezbędne moduły klasy. Przed usuwaniem testów trzeba jednak upewnić się, że nie są wykorzystywane przez wymagane mechaniki.

### 6.4. Zależności i wersje gry

`meta.lsx` wymienia zależności `GustavDev` i `GustavX`. W dokumentacji animacji wskazano, że część proponowanych zasobów jest z GustavX, czyli pochodzi z zawartości patcha 8. Klasa wymaga również Script Extendera (w `BuildInfo.lua` zapisano wymaganą wersję 33).

Poziomy 13–20 wymagają UnlockLevelCurve. ULC nie został zapisany jako twarda zależność modułu w `meta.lsx`.

**Rekomendacja:** instrukcja instalacji powinna jasno wymieniać wersję BG3, BG3SE, ULC i wymagane zależności. Po zmianie animacji sprawdzać, czy użyte zasoby są dostępne w wymaganej wersji gry.

### 6.5. Multiclass i interakcje z innymi modami

W progresji istnieją dwa węzły dodające umiejętność Rozdania, w tym ścieżka związana z multiclass. To dobry sygnał, ale nie jest wystarczającym testem zgodności.

Należy zweryfikować:

- dodanie klasy jako drugiej klasy i zdobywanie poziomów w różnej kolejności;
- respec postaci z klasą AT i bez niej;
- poprawne usuwanie starej rangi Mistrzostwa i dodawanie nowej po awansie;
- save zrobiony przed aktualizacją moda;
- współistnienie z modami zmieniającymi akcje, zasoby, tymczasowe HP, krytyki, reakcje i limity poziomów.

Szczególnie ważny jest save migration. Statusy oraz odblokowane spelle mogą przetrwać zmianę wersji moda. Sam `at_sync` powinien być traktowany jako diagnostyka, nie automatyczny dowód, że każdy stary zapis jest bezpieczny.

### 6.6. Zdarzenia Lua i kolejność ich wykonania

Wiele mechanik zależy od zdarzeń BG3/Osiris: `StatusApplied`, `StatusRemoved`, `CastedSpell`, `UsingSpell`, `TurnStarted`, `TurnEnded`, `KilledBy` i `OnPreDamage`.

Repozytorium zawiera świadome zabezpieczenia przed opóźnieniami i kolejnością zdarzeń, np.:

- pamięć `pending` Kubka;
- opóźnione strzały Salwy co 600 ms;
- zapasowe wykonanie ciosu Detonatora po braku znacznika;
- bufor czasowy przy zwrocie Tricks za zabójstwo;
- ponawianie Kurtyny, gdy zdarzenie wejścia do walki wystąpi za wcześnie;
- pamięć stanu tury i rundy dla Tempa, Showmana i Publiczności.

To rozsądne techniki, ale również sygnał, że integracja z silnikiem jest wrażliwa na timing. Testy funkcji czystych nie sprawdzą, czy gra wywołuje zdarzenia w każdej sytuacji w oczekiwanej kolejności.

**Rekomendacja:** wszystkie mechaniki oparte o opóźnienia i zdarzenia testować po wczytaniu save'a, po zmianie poziomu, po dołączeniu do już trwającej walki, po śmierci celu i przy kilku postaciach w walce.

### 6.7. Rozszczepiony: znany artefakt wizualny

W dokumentacji testów zapisano przypadek, w którym po pudle kolejny pocisk Rozszczepionego jest jeszcze widoczny, mimo że Lua blokuje kolejne obrażenia i dalszy efekt. To znany problem warstwy pocisków/łańcucha, a nie potwierdzone dodatkowe obrażenia.

Można go zaakceptować jako ograniczenie silnika, ale warto oznaczyć w dokumentacji i upewnić się, że gracz nie interpretuje wizualnego pocisku jako rzeczywistego trafienia.

### 6.8. Ikony i animacje

`docs/ANIMACJE_PROPOZYCJE.md` samo określa się jako propozycję, jeszcze bez kodu. Wciąż istnieje ryzyko powtarzania animacji między Rozdaniem, Rozszczepionym i zwykłym atakiem oraz między Szybką ręką, Ukłonem i Wielkim finałem.

To nie jest priorytet balansu, ale wpływa na czytelność klasy. Animacja powinna komunikować, czy gracz używa zwykłego strzału, rozszczepienia, detonacji czy finału. W przeciwnym razie nawet dobra mechanika będzie wyglądać jak kilka kopii tego samego ataku.

---

## 7. Weryfikacja: co jest potwierdzone, a czego jeszcze nie wiemy

| Element | Stan | Komentarz |
|---|---|---|
| Przebudowa bez rang, zadania 1–4 | Zapisana jako wykonana | Końcowe wpisy `decyzje_i_zmiany.md` potwierdzają wykonanie wszystkich czterech zadań. |
| `check_mod.py` | PASS | Wynik zapisany w dzienniku zmian po przebudowie. |
| Testy statyczne offline | PASS, 0 FAIL | Ostatni zapis zadania 4 podaje 1279 PASS / 0 FAIL. |
| Testy state offline | 1145 PASS / 1 znany FAIL | Jedyny znany FAIL: `ST.DUMMY.SPAWN`, manekin wymaga środowiska gry. |
| Symulacje `sim_klasa_v1*` | 0 FAIL po aktualizacji | Dziennik wskazuje, że symulacje zostały dopasowane do nowych zasad. |
| Build `.pak` dla końcowego v5 | Niepotwierdzony | W drzewie repo nie znalazłem artefaktu `.pak`; sam `BuildInfo.lua` z datą kompilacji nie dowodzi, że finalny pak został zbudowany i zainstalowany. |
| Pełny test v5 w działającym BG3 | Niepotwierdzony | Nie znalazłem raportu z testu gry obejmującego wszystkie zmiany po 4 grudnia. |
| Rzeczywista moc Salwy na grupie | Do sprawdzenia | Potrzebne walki z kilkoma celami, nie tylko manekiny ustawione pod jedną próbę. |
| Timing Kubka i aktualizacja czasu statusu | Do sprawdzenia | Szczególnie kolejne strzały Salwy, Bis, awans poziomu DoT i save/load. |
| Interakcje Tarczy z innym temp HP | Do sprawdzenia | Silnik przechowuje jedną wspólną pulę tymczasowego HP. |
| Strażnik i koszt reakcji | Do sprawdzenia | Dane nie wskazują jawnego kosztu ReactionActionPoint; trzeba potwierdzić zachowanie UI i silnika. |
| Wybory A/B po aktualizacji v5 | Do sprawdzenia | Wymaga weryfikacji panelu awansu i wyborów przy poziomach 3, 9 i 13. |
| Animacje i efekty | W większości propozycje | Dokument animacji nie potwierdza jeszcze wdrożenia nowych animacji. |

**Ważne:** `ST.DUMMY.SPAWN` jest znanym ograniczeniem testowego środowiska offline. Nie traktuję go jako błędu klasy. Z drugiej strony brak tego błędu nie oznacza, że rzeczywisty spawn manekinów, przerwania lub animacje działają w grze.

---

## 8. Priorytety przed wydaniem

### P0 – niezbędne przed uznaniem balansu i działania za potwierdzone

1. **Zbudować finalny pak v5** z aktualnych źródeł, uruchomić `check_mod.py`, testy static/state i obie symulacje. Zachować logi i artefakt `.pak` wraz z datą oraz numerem wersji.
2. **Przetestować aktualny pak w BG3**, a nie tylko starszy build z 2 grudnia. Minimalny zestaw: poziomy 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 14 i 20.
3. **Napisać nowy model balansu v5.** Nie wykorzystywać procentów z `BALANS_v4.md` jako bieżących wyników.
4. **Sprawdzić Salwę i Kubek w grupie celów.** Minimum 3–5 wrogów, dwa i trzy pociski, powtarzane DoT-y tej samej rodziny, różne rodziny, Bis, odporności, śmierć celu.
5. **Sprawdzić Tarcza/Kurtyna i Strażnik.** Tymczasowe HP z innych źródeł, limit, koniec walki, reakcje, kolejność przechwyceń i zachowanie po wczytaniu save'a.

### P1 – przed publikacją

1. Zaktualizować dokumentację do v5: `STAN_PROJEKTU`, `AUDYT_DO_ZROBIENIA`, `projekt_progresji`, rejestr i komentarze statystyk.
2. Dodać checklistę aktualizacji save'a i test multiclass/respec.
3. Zdecydować o trybie produkcyjnym: oddzielić lub wyłączyć test runner, bridge, spawn i pozostałe narzędzia deweloperskie w release, o ile nie są potrzebne graczowi.
4. Doprecyzować teksty „mój debuff” oraz opis warunku Detonatora.
5. Przetestować wybory A/B w panelu awansu, w tym poziom 13 z UnlockLevelCurve.
6. Sprawdzić wszystkie komunikaty i tooltipy po usunięciu rang oraz starych wariantów statusów.

### P2 – jakość i dopracowanie

1. Wdrożyć odrębne animacje dla najbardziej powtarzalnych umiejętności.
2. Ujednolicić ikony wariantów Salwy i odświeżyć ikonę Mistrzostwa I, jeśli obecna jest tymczasowa.
3. Dodać do repo finalny raport balansu v5 i changelog wydania.
4. Zrobić test kilku postaci AT w jednej drużynie / kooperacji, aby sprawdzić interpretację statusów AT.

---

## 9. Proponowany plan testów w BG3

### Test A – podstawowe mechaniki i zasób

- Postać poziom 1: pula Tricks, krótki odpoczynek, zwykły atak, zwrot raz na rundę, Rozdanie i Moc.
- Rozdanie: sprawdzić 2k20 z ułatwieniem i próg 7; wykonać trafienie na czysty cel i na cel z wcześniejszym debuffem.
- Tarcza: wydać 1, 2 i kilka Tricks z różnymi kosztami; sprawdzić dodane temp HP, limit i wpływ na pulę z innego źródła.
- Po walce: potwierdzić usunięcie tylko HP przypisanego do Tarczy.

### Test B – Salwa i Kubek

- Ustawić 1, 3 i 5 manekinów w strefie 3 m.
- Wymusić plan 2 strzał i 3 strzał; potwierdzić obrażenia każdej strzały.
- Sprawdzić osobny rzut k20 od 10 dla każdej strzały.
- Wymusić kilka sukcesów na tę samą rodzinę DoT oraz na dwie różne rodziny.
- Powtórzyć z Bis.
- Sprawdzić awans z poziomu I na II, zachowanie 2 tur po awansie, maksymalny poziom V i maksymalny czas 4 tur.
- Powtórzyć z przeciwnikiem odpornym lub niewrażliwym na dany typ obrażeń/statusu.
- Uśmiercić cel w środku sekwencji Salwy i potwierdzić, że dalsze pociski nie generują obrażeń ani błędnych statusów.

### Test C – akcje i sekwencje

- Włączyć Szybkie sztuczki i wykonać kolejne skille: sprawdzić dopłaty 1 / 2 / 4 / 8.
- Powtórzyć w cieniu.
- Wykonać Ukłon bez Szybkich sztuczek i z nimi: potwierdzić, że zeruje koszt bazowy, ale dopłata Quick zostaje płatna.
- Sprawdzić, czy Ukłon nie obniża kosztu Detonatora.
- Wykonać 2., 3. i 4. Mignięcie w jednej turze; sprawdzić koszt 2 Tricks, 1 w cieniu, brak akcji dodatkowej i reset w nowej turze.
- Sprawdzić Drabinkę przez krytyk, zabójstwo oraz czwarty skill Showmana, osobno i łącznie.
- Sprawdzić Wielki finał: trzy pierwsze darmowe dopłaty, potem 1 / 4 / 8.

### Test D – burst, kontrola i defensywa

- Gwóźdź programu na rangach I, II i III: obrażenia, kara ataku na I, usuwanie poprzedniej rangi, koszt ruchu i efekt `AT_AIMED_SLOWED`.
- Rozszczepiony: 1–5 celów, dopłaty, transfer DoT, pudło na pierwszym i kolejnych celach, cel poza zasięgiem, teren z różnicą wysokości.
- Przebicie: trafienie i pudło, linia kilku przeciwników, obrażenia i statusy.
- Detonator: gotowość dopiero po 3 różnych DoT-ach, liczba grup obrażeń 2k10, tiki, Moc, czyszczenie, zabójstwo i zwrot 3 Tricks.
- Strażnik: oba przechwycenia, koszt 2 potem 4, brak trzeciego, próba po wykorzystaniu reakcji, atak z odległości i z niewidzialności.
- Znikający łucznik: koszt reakcji i 1 Trick, teleport 3 m, niewidzialność, ponowna próba w tej samej walce.

### Test E – progresja, save i zgodność

- Awans przez 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 17, 18 i 20.
- Sprawdzić, że Mistrzostwo II usuwa I, a III usuwa II, a umiejętności zostają na pasku.
- Sprawdzić odblokowania obu list wyborów na poziomach 3 i 9 oraz ostatniego wyboru B na poziomie 13.
- Wczytać save z postacią AT, wykonać respec, dołączyć do istniejącej walki, przejść między lokacjami i zakończyć walkę.
- Powtórzyć z drugą postacią AT w drużynie.

---

## 10. Co koryguję względem mojej wcześniejszej analizy

Ponowne sprawdzenie aktualnego repozytorium wymusiło kilka korekt:

1. **Odskok na poziomie 1 jest decyzją projektową, a nie przypadkowym wpisem.** Nadal odstaje od standardowego BG3/D&D, ale nie należy opisywać go jako niezamierzonego błędu.
2. **Przebudowa bez rang jest już wykonana w kodzie według dziennika zmian.** Wcześniejsza odpowiedź sugerowała, że przebudowa jest dopiero w toku. To nieaktualne.
3. **Wcześniejszy szacunek maksymalnego Detonatora około 235 obrażeń należy zastąpić ostrożniejszym wyliczeniem dla aktualnych założeń.** Przy trzech DoT-ach V na cztery tury, dwóch dodatkowych grupach debuffów i Mocy v5 wychodzi około 212,5 średnich obrażeń teoretycznego pułapu. Nadal jest to scenariusz skrajny, a nie normalny wynik.
4. **Wcześniejsze porównania procentowe do topowych buildów pochodziły z modelu v4.** Nie można ich przenosić na v5, zwłaszcza po zmianie Salwy i Kubka.
5. **Propozycja trwałych ścieżek specjalizacji A/B to rekomendacja projektowa, nie opis aktualnego działania.** Obecna progresja odblokowuje graczowi kolejne opcje z tych samych list, zamiast trwale zamykać pozostałe archetypy.
6. **Nie ma podstaw, by nazwać klasę ogólnie OP albo ogólnie słabą.** Widać wysokie sufity obrażeń i defensywy, ale o wyniku decydują ekonomia Tricks, liczba celów, czas przygotowania DoT-ów i długość walki.

---

## 11. Końcowa rekomendacja

Nie dodawałbym obecnie kolejnych mechanik. Klasa ma już wystarczająco dużo systemów współpracujących ze sobą. Największą wartością będzie teraz doprowadzenie do spójności trzech rzeczy:

1. **kod i dane v5** – jedna aktualna wersja źródeł, rejestru i progresji;
2. **model balansu v5** – symulujący prawdziwą Salwę, Kubek, DoT-y, Detonator i ekonomię akcji;
3. **test w BG3** – potwierdzający zachowanie statusów, kosztów, reakcji, tymczasowego HP i progresji.

Kierunek klasy jest dobry: przygotowanie celu, budowanie sekwencji, zarządzanie trikami i efektowny finał. Główne ryzyko to kumulowanie zbyt wielu korzyści w tych samych zdarzeniach: wydany Trick może jednocześnie przyspieszać atak i budować Tarczę, DoT może zadawać obrażenia w czasie i zasilać Detonator, a trafienia i zabójstwa mogą uruchamiać zwroty zasobu lub akcji.

**Najpierw pomiary i test runtime, później nerfy.** Bez tego łatwo osłabić element, który tylko wygląda groźnie, i zostawić nietknięty prawdziwy problem wynikający z interakcji kilku mechanik.

---

## 12. Źródła i pliki referencyjne

### Repozytorium projektu

- [Repozytorium classoutside](https://github.com/PiotrKarys/classoutside)
- `decyzje_i_zmiany.md` – dziennik decyzji, w tym przebudowa bez rang 2026-12-04.
- `docs/PRZEBUDOWA_BEZ_RANG.md` – specyfikacja i raport z czterech zadań przebudowy.
- `docs/projekt_progresji.md` – wersje progresji, z v5 na końcu dokumentu.
- `tools/at_registry.json` – rejestr spelli, pasywek, kosztów i zależności.
- `tools/stats_src/` – źródłowe dane statystyk.
- `Mods/.../ScriptExtender/Lua/Mechanics/` – implementacje mechanik.
- `Mods/.../ScriptExtender/Lua/BootstrapServer.lua` – kolejność ładowania mechanik i testów.
- `tools/balance_model.py` oraz `docs/BALANS_v4.md` – starszy model i raport balansu, niezgodne z pełną mechaniką v5.
- `docs/STAN_PROJEKTU.md` i `docs/AUDYT_DO_ZROBIENIA.md` – starsze dokumenty wymagające aktualizacji.
- `docs/ANIMACJE_PROPOZYCJE.md` – plan animacji i efektów, jeszcze nie potwierdza ich wdrożenia.

### Źródła porównawcze BG3 / D&D

- [BG3 Wiki – Rogue](https://bg3.wiki/wiki/Rogue)
- [BG3 Wiki – Extra Attack](https://bg3.wiki/wiki/Extra_Attack)
- [BG3 Wiki – Fighter](https://bg3.wiki/wiki/Fighter)
- [D&D Beyond – Player's Handbook 2024, Character Classes](https://www.dndbeyond.com/sources/dnd/br-2024/character-classes)
- [Larian – Community Update 20: limit poziomu w BG3](https://baldursgate3.game/news/community-update-20-a-dragonborn-a-half-orc-a-monk-walk-into-a-tavern_76)

---

**Koniec raportu.**
