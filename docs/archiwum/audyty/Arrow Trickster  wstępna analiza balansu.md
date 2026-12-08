# Arrow Trickster: wstępna analiza balansu (stan repo: commit 083a25f, 2026-12-04)

Podstawa: README/CLAUDE.md, koncept v6, progresja v6, BALANS_v4, BAZY_PORÓWNAWCZE, AUDYT_2026-12-04, PLAN_PO_AUDYCIE, TEST_2026-12-03_UWAGI, WYDANIE_v2.0, decyzje_i_zmiany.md oraz staty w tools/stats_src. Kodu Lua nie czytałem linijka po linijce. Liczby z modelu to szacunki autora (±10–15%, 4 tury, 1 cel), moja symulacja kubka DoT poniżej jest uproszczona.

## 1. Najważniejsze: model balansu jest starszy niż klasa

BALANS_v4 (03.12) liczy klasę sprzed decyzji z 04.12: bez rang, kubek DoT-ów, DoT-y I–V, przebudowana Salwa (2–3 strzały z rzutami), Przebicie z rzutem k20, Rozszczepiony na 4, Mistrzostwo I–III. W `tools/balance_model.py` tik DoT-a to stała `DOT_DIE = 2.5`, czyli poziom I. Plan po audycie ma wprost "wszystko poza balansem", a szkic wydania v2.0 jest już gotowy. Czyli klasa idzie do publikacji z balansem policzonym dla poprzedniej wersji.

Co to zmienia, bo kubek jest tym, czego model nie widzi. Szybka symulacja jednej rodziny DoT na jednym celu (rzut Rozdania 91%, tik = poziom × 2,5, +1 tura na sukces, przy 4 turach poziom +1 i 2 tury, Bis = +2):

| Rzutów rodziny na rundę | Rundy walki | Suma obrażeń z tików bez Bis | Z Bis |
|---|---|---|---|
| 1 | 4 / 8 | 9 / 18 | 14 / 42 |
| 2 | 4 / 8 | 14 / 43 | 32 / 81 |
| 3 | 4 / 8 | 24 / 72 | 43 / 93 |

W krótkiej walce z jednym celem DoT faktycznie jest "dodatkiem". Ale rośnie nieliniowo z długością walki, liczbą rzutów (Szybkie sztuczki) i liczbą celów (Salwa i Seria nakładają kubek na wielu wrogów naraz). Do tego Bis podwaja przyrost, a Detonator czyta pozostałe tiki według poziomu. W audycie jest to opisane jako B7: Salwa + Bis daje 3 strzały w jedną rodzinę, czyli DoT I do III w jednym rzucie. Wniosek: dla walk z bossami i grup model może znacząco zaniżać siłę klasy, a dla krótkich walk jednego celu jest zaniżony niewiele. Przed wydaniem trzeba go przeliczyć z kubkiem, 3 celami i walką 6–8 rund.

## 2. Co kuleje

1. **Pułapka wyboru A, Rytm (Showman) na poz. 3–8.** Własny model autora: 48–62% topki, wobec 65–91% dla Tempa. Poz. 3–8 to w BG3 w praktyce cały Akt 1 i początek Aktu 2, czyli pierwsze wrażenie z klasy. Rytm wymaga co najmniej 2 różnych zdolności w turze, a pula to 2–4 Tricki i Szybkie sztuczki dopiero od 4. Decyzja A15 "zostaje świadomie słabszy" jest rozsądna dla pojedynczego gracza, ale wybór nazwany "Styl występu" nie powinien mieć opcji, która przez 6 poziomów jest bez sensu. Model sam wskazuje rozwiązanie: dochód na turę, nie pula (+2 na początku tury: 87–89% na 6–8; +1 na turę i pula +2: 67–84%).
2. **Wymierzony strzał (Gwóźdź programu) robi całą turę.** 57–73% średniej tury topki w jednym skillu od poz. 5 do 16, i skaluje się lepiej niż reszta (1k8 + poziom + 2×Zr + 2k8/3k8/4k8, raz na turę, 2 Tricki). Pozostałe skille to 15–30% tury. Filar klasy to "spam różnych skilli", a optymalna gra to Aimed + wypełniacz. To kłóci się z Rytmem (powtórzenie resetuje Show), więc Rytm i Aimed nie lubią się nawzajem.
3. **Kształt krzywej mocy.** Tempo: 65–71% na poz. 2–5, potem 82/78/91, skok do 107% na 9, 94–98% na 12–16, 90% na 17–19, 102% na 20. Poz. 6 i 15 i 19 są puste, poz. 3 i 9 przeładowane (3: Mistrz ceremonii + dwa wybory; 9: pula + dwie drugie opcje). Najprostsza korekta: drugą opcję wyboru A przenieść z 9 na 6 (puste, w dolinie) albo na 7. Wygładza szczyt 9 i podnosi 6–8 bez nowych liczb.
4. **Wybory A i B nie są wyborami.** A: obie opcje masz do poz. 9. B: wszystkie trzy do poz. 13 (i tylko z UnlockLevelCurve). Wybór decyduje tylko o kolejności, więc nie ma różnorodności buildów, a bez UnlockLevelCurve gracz kończy na 12 z dwiema z trzech opcji B. Dla balansu to ułatwienie, dla tożsamości klasy strata. Do rozważenia: albo prawdziwy wybór (jedna opcja na stałe), albo uczciwe nazwanie tego "kolejnością odblokowań".
5. **Wybór B jest nierówny.** Model: Kurtyna i Publiczność ≈ 0 na 1 celu, Ukłon + Bis daje +0–12% (Tempo) i +9–31% (Rytm 3–8). Bis jest też jedynym, który przyspiesza kubek, więc wygrywa dodatkowo z powodu pkt 1.
6. **Detonator jest albo nieużywany, albo ogromny.** Wymaga Krwawienia, Trucizny i Podpalenia naraz, a Rozdanie ma 4 warianty (jeden efekt na rzut). W modelu 0 użyć na 10–19. Z kubkiem i Bis potencjalnie 55 + tiki (2k10 × 3 + pozostałe tiki według poziomu) w 0 akcji i 3 Trickach, plus zwrot 3 Tricków za zabójstwo. Zachowanie obu skrajności jest do sprawdzenia w grze, nie w modelu.
7. **Strażnik mroku (Odwrócenie uwagi) kłóci się z resztą.** Zdejmuje z atakującego wszystkie twoje debuffy (potwierdzone jako celowe), czyli niszczy pracę pod Detonator, kosztuje 2 i 4 Tricki i ma 2 użycia w walce. Najmniej spójna zdolność klasy. Dodatkowo opis Tempa w loca (EN `h61f2891d`) nadal mówi, że przechwycenie Strażnika kasuje zwrot Tempa, a Lua (`Sentinel.lua:2`, decyzja z 03.12) już tego nie robi: tooltip kłamie, do poprawy przed wydaniem.
8. **Poz. 17–19 i 2–3.** Poz. 17–19 (90–91%), bo topka skacze (wojownik, Gloom), a Rozdanie ma wtedy 17–21% tury. Poz. 2–3 (71%, 68%) to rozbieg, który model uznał za akceptowalny.

## 3. Co może być za dużo (kandydaci do cięcia lub scalenia)

Autor sam pisał, że skilli jest "za dużo jak na DnD" (usunął już Strzał teleportujący). Aktualnie: Rozdanie (4 warianty), Salwa (3 warianty), Mignięcie, Seria, Gwóźdź programu, Przetasowanie, Przebicie, Prestiż (Detonator), Odwrócenie uwagi, Ukłon, Wyparowanie, Wielki finał.

- **Przebicie vs Salwa vs Seria:** trzy skille na wielu celów (obszar 3 m, linia 20 m, łańcuch do 5). Przebicie ma jako jedyne powalenie, ale na 1 cel to 24–30% tury. Kandydat do scalenia (np. Seria z powaleniem na trafionych albo Przebicie zamiast Serii).
- **Przetasowanie (Szybka ręka):** zwrot Tricków raz na walkę za akcję dodatkową; dubluje rolę Tempa, Drabinki i Asa w rękawie. Warto zostawić tylko jako nośnik Mistrzostwa, jeśli Tempo/Rytm dostają dochód na turę.
- **Zwroty zasobu:** Tempo, zwykły atak (+1), As w rękawie, Drabinka (akcja, akcja dodatkowa, Trick), Przetasowanie, Publiczność, Detonator (+3 za zabójstwo), Ostatni trik, Wielki finał. Dziewięć źródeł zasobu w klasie, której filarem jest ekonomia. Trudno przewidzieć ich sumę, a zwroty akcji z Drabinki są najsilniejszą walutą w BG3.
- **Znikający łucznik, Strażnik, Kurtyna, Mistrz ceremonii:** cztery osobne mechaniki obrony na klasie z lekkim pancerzem, k8 kości życia i Odskokiem. Warto zdecydować, czy obrona to Tarcza z Tricków (jedna mechanika), a reszta jest do usunięcia.

## 4. Czego brakuje

- **Wczesne poziomy (1–3):** zwykły atak daje +1 Trick, więc przy puli 2–3 gracz co drugą turę atakuje zwykłym strzałem. Rozdanie za 1 Trick to ok. 8 obrażeń vs zwykły atak ok. 5 (65% vs 107%). Pierwszy kontakt z klasą to głównie zwykłe ataki.
- **Kontrola poza Przebiciem:** brak spowolnienia i odsłonięcia (usunięte 04.12, słusznie, ale nic tego nie zastąpiło), jedyny CC to powalenie z Przebicia. Zguba (−k4/−k6 do ataku i rzutów obronnych) to główny debuff użyteczny.
- **Poz. 13–20:** poz. 13, 15, 19 nic nie dają, poz. 16 to tylko feat, a poz. 13–20 w ogóle wymagają UnlockLevelCurve, więc większość graczy ich nie zobaczy. Ukończona klasa kończy się dla większości na 12 (Sokole oko).
- **Multiclass:** wzory używają `Level` (poziom postaci) i premii z `AT_SkillBonus`/`AT_Moc` (VERIFY: poziom postaci czy klasy). Dip AT 5 daje Gwóźdź programu z "+poziom" oraz Tempo na dowolnej klasie strzeleckiej. Deklaracja "multiclass obsługiwany" w opisie wydania wymaga testu balansu, nie tylko technicznego.

## 5. Co zmienić od razu (przed wydaniem)

1. Przeliczyć model z kubkiem DoT, Bis, Salwą 2–3 strzały, Detonatorem według poziomów, 3 celami i walką 6–8 rund. Bez tego nie wiadomo, czy wydajesz klasę za słabą, czy za mocną.
2. Sprawdzić w grze jedną rzecz, która może zepsuć całość: Strzelec wyborowy (+10 do obrażeń przy −5 do trafienia) na skillach ze stałą kością (`DealDamage(1d8+...)`). Jeśli `CharacterWeaponDamage(10)` działa, każda trafiona Rozdzierająca to +10 za 1 Trick, a Gwóźdź programu staje się przepałem. W repo jest to oznaczone VERIFY od 04.12 (obszar 2 planu po audycie).
3. Naprawić Rytm 3–8: dochód na turę zamiast dostawiania puli (model: +2 na początku tury lub +1 i pula +2).
4. Rozważyć przeniesienie drugiej opcji A z 9 na 6 lub 7.
5. Test kubka w grze (C2 z audytu): czy ponowne nałożenie statusu bez `StackType` dodaje turę, czy resetuje czas. Cała mechanika kubka stoi na tym założeniu, bez potwierdzenia.
6. Test Detonatora pod kubek i Bis (jaki jest realny sufit, bo model tego nie wie).

## 6. Co może być problemem po wydaniu

- Rozbieżność między opisem a rzeczywistością: wybory opisane jako "wybierz jedną", a w praktyce zdobywasz wszystkie.
- Szum techniczny: kontenery (U5, klik pamięta wariant), Seria po pudle leci wizualnie dalej (U13), napisy nad celem (VERIFY), animacje z GustavX (patch 8).
- AI i towarzysze: AI nie widzi zwrotów Tricków (to jest w znanych ograniczeniach).
- Wymagania: BG3SE v33+, Patch 8, UnlockLevelCurve dla 13–20 — mniejsza grupa odbiorców niż sugeruje opis klasy 1–20.

## 7. Co zostawić, bo działa

Model liczy się spójnie: nic nie przekracza 130% (maks. 110%), średnia 9–20 to ok. 98% topki bez Haste. Struktura Tricków (pula 2/4/6/8 + (Zr+Cha)/4, Tempo, Szybkie sztuczki 1/2/4/8, Wielki finał 0/0/0/1/4/8) jest przemyślana i ma testy. Dokumentacja decyzji i testy (static 1282/0, state 1187/0 offline) są ponadprzeciętne dla moda.

## Pytania do autora

Patrz wiadomość w czacie.
