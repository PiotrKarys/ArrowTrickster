# Projekt progresji 1–20 (nowa klasa, 2026-12-01, BEZ KODU) — aktualna: **wersja 4** (sekcja na końcu); wersje 1–3 to historia

Do decyzji autora (D6 z `docs/plan_od_zera.md`: mniej wpisów na poziom, featy 4/8/12/16, bez dodatkowego). Punkt wyjścia: panel BV2 build 12 (`docs/TEST_BV2_AWANS.md`, tabela „Poziomy”) po decyzjach R13 (Rozpęd usunięty, feat na 16) i R15 (Strażnik mroku jedna ranga).

## Zasady
1. **Wpis** = pozycja w panelu awansu (pasywka, ramka „Akcje”, feat). Liczby (Moc z LevelMapy) wpisów nie dają; pula trików daje wpis „Większa pula trików”.
2. Rytm jak w vanilli: nowe zdolności na 1, 2, 3, 5, 7, 9, 10; poziomy „liczbowe” (ranga, pula, feat) między nimi. Maks. 3 wpisy na poziom, na poziomie z featem maks. 2 poza featem.
3. **Scalenie** łączy dwie mechaniki w jeden wpis bez zmiany działania (opis jednej pasywki). **Przesunięcie** zmienia poziom i krzywą (model do przeliczenia). **Cięcie** usuwa mechanikę.
4. Dwa skille na jednym poziomie = jedna ramka „Akcje” (wzorzec `AT_Unlock_L2/L4` z build 12).

## Tabela: BV2 (dziś) i propozycja A
Pogrubione = zmiana względem BV2. Liczba w nawiasie = wpisy w panelu.

| Poz. | BV2 (build 12 + R13, R15) | Propozycja A |
|---|---|---|
| 1 | Triki, Trik z ataku, Rozdzierająca strzała, Atut sztukmistrza, Odskok (5) | **Triki (z Trikiem z ataku w opisie)**, Rozdzierająca strzała, **Atut sztukmistrza (z Asem w rękawie)**, Odskok (4) — albo 3, jeśli Odskok wraca na 7 |
| 2 | Tarcza ze sztuczek, Akcje: Salwa + Krok w mroku (2) | bez zmian (2) |
| 3 | Showman, Tempo I (2) | bez zmian (2) |
| 4 | feat, As w rękawie, Szybkie sztuczki, Akcje: Echo + Szybka ręka (3 + feat) | feat, Szybkie sztuczki, Akcje: Echo + Szybka ręka (**2** + feat) |
| 5 | Wymierzony strzał, Rozszczepiony strzał (2 ramki, R7), Drabinka, pula (4) | **Akcje: Wymierzony + Rozszczepiony (1 ramka)**, Drabinka, pula (3) |
| 6 | Mistrzostwo trików II (1) | bez zmian (1) |
| 7 | Cienisty łucznik, Strażnik mroku (2) | Cienisty łucznik + **Strażnik mroku albo Odskok** (pytanie 1–2) |
| 8 | feat, Przebijający strzał (1 + feat) | bez zmian |
| 9 | Znikający łucznik, Strzał teleportujący, pula (3) | bez zmian (3) |
| 10 | Tempo II, Detonator (2) | Detonator + Tempo II **albo bez Tempa II** (pytanie 4) |
| 11 | Mistrzostwo trików III (1) | bez zmian (1) |
| 12 | feat, Baśniowa łowczyni (1 + feat) | bez zmian |
| 13 | — (Strażnik II usunięty, R15) | **Strażnik mroku** (jeśli z 7) albo pusty |
| 14 | Przepływ (1) | Przepływ **albo pusty** (pytanie 4) |
| 15 | Długi pokaz (1) | bez zmian |
| 16 | feat | bez zmian |
| 17 | Ostatni trik, pula (2) | bez zmian |
| 18 | Wielki pokaz (1) | bez zmian |
| 19 | — | — |
| 20 | Wielki finał (1) | bez zmian |
| **1–12 razem** | **29** | **24–25** |

## Uwagi do wariantów
- **Szybka ręka zostaje na 4.** Sprawdzone modelem (`tools/balance_model.py`, BV2): przesunięcie na 6 obniża poz. 4 z 29,0 do 25,2 i poz. 5 z 39,1 do 33,0 (poz. 5 już dziś najsłabszy, ok. 80% topki). Dlatego A nie rusza Szybkiej ręki.
- **As w rękawie w Atucie sztukmistrza:** obie pasywki działają „na cel z Twoim debuffem”; Ace wchodzi z 4 na 1 (drobny wzrost na 1–3: zwrot 1 Tricka po pudle i trafieniu).
- **Strażnik mroku na 13:** obrona sojuszników bez wpływu na model (1 cel); wypełnia pusty poz. 13; na 7–12 klasa nie ma ochrony sojuszników.
- **Odskok na 7** (jak Evasion łotra w vanilli, Shared `Progressions.lsx`): cofa decyzję BV2 (Evasion na 1 ↔ Sentinel na 7); obrona 1–6 tylko z Tarczy.
- **Tempo II i Przepływ:** Przepływ (14) daje +3/+2, czyli tyle samo co Tempo I. Tempo II (10) obniża do +2/+1 i daje +3 m ruchu (R17). Cięcie obu = Tempo I (+3/+2) od 3 do 20 (skutek w modelu: niżej, w decyzjach).

Po wyborze: przeliczenie krzywej modelem (nowe opcje dla przesunięć), potem tabela trafia do `docs/plan_od_zera.md` (P1–P5) i do rejestru v2.

## Decyzje autora (2026-12-01)
- **Scalenia (wszystkie 3):** Trik z ataku w opisie zasobu Triki; As w rękawie wbudowany w Atut sztukmistrza (Ace od poz. 1); Wymierzony + Rozszczepiony strzał w jednej ramce „Akcje” na 5 (R7).
- **Odskok zostaje na 1.** **Strażnik mroku zostaje na 7** (jedna ranga, R15).
- **Tempo II i Przepływ usunięte:** Tempo (+3 przy 0 Tricków, +2 przy 1+; 1. tura walki +1) od 3 do 20, bez rang. Znika +3 m ruchu (R17 zamknięte). Model (`balance_model.py --bv2`, `tempo_add` na 10–13; od 14 model już liczył +3/+2): 10: 57,0 → 58,7; 11: 67,7 → 71,5; 12: 73,4 → 77,4; 13: 75,8 → 79,1 (ok. 93–105% najlepszej topki bez Haste). **Uwaga do wcześniejszej notatki:** „115–132%” pochodziło z modelu sprzed zmian Detonatora (runda 1) i jest nieaktualne; korekta nie jest potrzebna.

### Progresja przyjęta (wersja 1)
| Poz. | Wpisy w panelu | Liczba |
|---|---|---|
| 1 | Triki (pula 2, zasada „zwykły atak +1 Trick”), Rozdzierająca strzała, Atut sztukmistrza (Moc + As w rękawie), Odskok | 4 |
| 2 | Tarcza ze sztuczek, Akcje: Salwa + Krok w mroku, średni pancerz | 2 |
| 3 | Showman, Tempo | 2 |
| 4 | feat, Szybkie sztuczki, Akcje: Strzała echa + Szybka ręka | 2 + feat |
| 5 | Akcje: Wymierzony + Rozszczepiony strzał, Drabinka zwrotów, Większa pula trików; Moc 2k4 | 3 |
| 6 | Mistrzostwo trików II | 1 |
| 7 | Cienisty łucznik, Strażnik mroku | 2 |
| 8 | feat, Przebijający strzał | 1 + feat |
| 9 | Znikający łucznik, Strzał teleportujący, Większa pula trików; Moc 3k4 | 3 |
| 10 | Detonator | 1 |
| 11 | Mistrzostwo trików III | 1 |
| 12 | feat, Baśniowa łowczyni | 1 + feat |
| 13 | — | 0 |
| 14 | — | 0 |
| 15 | Długi pokaz | 1 |
| 16 | feat | feat |
| 17 | Ostatni trik, Większa pula trików | 2 |
| 18 | Wielki pokaz | 1 |
| 19 | — | 0 |
| 20 | Wielki finał | 1 |

1–12: 23 wpisy (BV2: 29). Puste: 13, 14, 19. Do przeliczenia przy P1: As w rękawie od poz. 1 (model liczy Ace od 4).

## Wersja 2 (decyzje autora 2026-12-01, wieczór; bez przeliczania modelem — polecenie autora)
- **Szkielet klasy na łowcy** (tag klasy łowcy; tożsamość łowcy w dialogach dozwolona). Klasa budowana od początku.
- **Tarcza ze sztuczek: poz. 3** (z 2). **Drabinka zwrotów: poz. 8** (z 5). **Strażnik mroku: poz. 10** (z 7). **Znikający łucznik: poz. 14** (z 9).
- **Wybór na 3: Tempo albo Długi pokaz; na 11 dostajesz drugą opcję** (wzorzec: łowca wybiera z tej samej listy `SelectPassives` na kolejnych poziomach, gra nie pokazuje już wybranych; `UD/Shared/Public/SharedDev/Progressions/Progressions.lsx:1861, 1871, 1904, 1942`).
- **Kierunek (autor):** więcej wyborów „1 z 2–3” zamiast prowadzenia za rękę — miejsca do ustalenia.
- Otwarte: Strzała echa (usunąć?), Strzał teleportujący (za mocny), miejsca kolejnych wyborów.

| Poz. | Wpisy w panelu (v2) |
|---|---|
| 1 | Triki (z Trikiem z ataku), Rozdzierająca strzała, Atut sztukmistrza (z Asem w rękawie), Odskok |
| 2 | Akcje: Salwa + Krok w mroku |
| 3 | Showman, Tarcza ze sztuczek, **wybór: Tempo / Długi pokaz** |
| 4 | feat, Szybkie sztuczki, Akcje: Strzała echa (otwarte) + Szybka ręka |
| 5 | Akcje: Wymierzony + Rozszczepiony strzał, Większa pula trików |
| 6 | Mistrzostwo trików II |
| 7 | Cienisty łucznik |
| 8 | feat, Przebijający strzał, Drabinka zwrotów |
| 9 | Strzał teleportujący (otwarte), Większa pula trików |
| 10 | Detonator, Strażnik mroku |
| 11 | Mistrzostwo trików III, **druga opcja z poz. 3** |
| 12 | feat, Baśniowa łowczyni |
| 13 | — |
| 14 | Znikający łucznik |
| 15 | — |
| 16 | feat |
| 17 | Ostatni trik, Większa pula trików |
| 18 | Wielki pokaz |
| 19 | — |
| 20 | Wielki finał |

## Wersja 3 (decyzje autora 2026-12-01, późny wieczór)
- **Korekta: szkielet na ŁOTRZE, nie na łowcy** (autor pomylił klasy): tag klasy łotra `f8a0608b-666c-4be6-a49c-03b369c10bd2` (Shared `ClassDescriptions.lsx:475`), tożsamość łotra w dialogach. Ekwipunek bez zmian (D4: długi łuk + sztylet, zestaw jak `EQP_CC_Ranger`).
- **Strzała echa usunięta** z klasy (R8 nieaktualne). Poz. 4: Akcje = sama Szybka ręka; Mistrzostwo II/III bez Echa.
- **Salwa: 3 m na wszystkich rangach** (bez 6 m na III).
- **Detonator (R12): warunek dostępności trudniejszy** — decyzja jest, liczba/rodzaj debuffów do doprecyzowania.
- **Pomysły (warianty w czacie, bez decyzji):** Strzał teleportujący jako skill heal/damage/utility od poz. 1 zamiast Echa; drobny heal z możliwością wskrzeszenia (wzorce vanilli: `IF(IsDowned()):RegainHitPoints(1)` w `Target_Help`, Shared `Spell_Target.txt:2205`; `Resurrect(100,10)` Gustav `Spell_Teleportation.txt:5`); kara za dobre wyposażenie (wraca; 2026-12-01 runda 4 było „bez kary”); druga opcja wyboru na 3 obok Tempa / Długiego pokazu (może być skill).

### Decyzje autora do wersji 3 (po wariantach)
- **Tempo stałe na poz. 3** (nie jest opcją wyboru: główne źródło Tricków klasy).
- **Wybór na 3: Długi pokaz / Publiczność / Kurtyna; na 11 jedna z dwóch pozostałych** (wzorzec `SelectPassives` z jednej listy, jak łowca). Publiczność: zabójstwo wroga z Twoim debuffem +1 Trick, raz na turę. Kurtyna: na początku każdej walki tymczasowe HP z Tarczy jak za 2 wydane Tricki, limit Tarczy 4× poziom (zamiast 3×).
- **Strzał teleportujący (wariant A), poz. 1, zamiast Echa:** akcja + 1 Trick, raz na walkę, cel w zasięgu broni (do potwierdzenia przy P1: 18 m), przeniesienie maks. 6 m. Sojusznik: bez rzutu, leczenie 1k4 + mod Cha, **powalonego podnosi** (wzorzec Pomoc: `IF(IsDowned()):RegainHitPoints(1)`, Shared `Spell_Target.txt:2205`). Wróg: rzut obronny na Cha (ST 8 + biegłość + Cha), obrażenia 1k4, przy porażce przeniesiony. Jako 1. skill w turze: wróg rzuca z utrudnieniem. Rola: układanie wrogów w linię pod Przebijający strzał. Osobnego skilla leczenia nie ma.
- **Detonator:** wymaga na celu **3 różnych Twoich DoT-ów zadających obrażenia** (dziś są dokładnie 3: Krwawienie, Trucizna, Płonięcie); **zabójstwo Detonatorem zwraca 3 Tricki** (koszt).
- **Kara za sprzęt → stałe kości skilli:** skille liczą własną kość (+ mod Zr) zamiast kości łuku (`MainRangedWeapon`); lepszy łuk podnosi trafienie i zwykły atak, nie skalę skilli. Wartość kości do ustalenia przy P1. VERIFY: efekty „przy trafieniu” z łuku dalej działają na skille z rzutem na trafienie.

### Progresja przyjęta (wersja 3)
| Poz. | Wpisy w panelu |
|---|---|
| 1 | Triki (z Trikiem z ataku), Akcje: Rozdzierająca strzała + Strzał teleportujący, Atut sztukmistrza (z Asem w rękawie), Odskok |
| 2 | Akcje: Salwa (3 m) + Krok w mroku |
| 3 | Showman, Tempo, Tarcza ze sztuczek, **wybór: Długi pokaz / Publiczność / Kurtyna** |
| 4 | feat, Szybkie sztuczki, Szybka ręka |
| 5 | Akcje: Wymierzony + Rozszczepiony strzał, Większa pula trików |
| 6 | Mistrzostwo trików II |
| 7 | Cienisty łucznik |
| 8 | feat, Przebijający strzał, Drabinka zwrotów |
| 9 | Większa pula trików |
| 10 | Detonator, Strażnik mroku |
| 11 | Mistrzostwo trików III, **drugi wybór z listy poz. 3** |
| 12 | feat, Baśniowa łowczyni |
| 13 | — |
| 14 | Znikający łucznik |
| 15 | — |
| 16 | feat |
| 17 | Ostatni trik, Większa pula trików |
| 18 | Wielki pokaz |
| 19 | — |
| 20 | Wielki finał |

Uwagi: poz. 3 ma 4 wpisy (najcięższy); poz. 9 tylko pula. Otwarte do P1: kość skilli, zasięg celowania Strzału teleportującego, rangi Strzału teleportującego (w Mistrzostwie II/III czy bez).

## Wersja 4 (decyzje autora 2026-12-02) — AKTUALNA
- **Strzał teleportujący: poz. 3** (poz. 1 za szybko), **zasięg celowania 9 m**, przeniesienie maks. 6 m, **bez rang**; reszta jak wariant A (v3).
- **Dwa wybory naraz na 3** (wzorzec łowcy: `SelectPassives` Ulubiony wróg + Naturalny badacz w jednym wierszu, Shared `Progressions.lsx:761`; powtórka z tej samej listy na kolejnych poziomach, SharedDev `Progressions.lsx:1861/1871/1904/1942`):
  - **Wybór A: Tempo albo Showman**; druga opcja na 9. Ewentualny brak Tricków (gracz z Showmanem bez Tempa na 3–8) rozwiązujemy po przeliczeniu modelem, np. większą pulą na wczesnych poziomach (autor).
  - **Wybór B: Kurtyna / Publiczność (Oklaski) / Bis**: na 3 jedna z 3, na 9 jedna z 2 pozostałych, **na 13 (tylko z UnlockLevelCurve) okno z ostatnią opcją** (autor 2026-12-03: Ukłon połączony z Długim pokazem w pasywkę Bis, na 13 wariant (a) jako okno z jedną opcją; wcześniej 4 opcje i jedna niewybrana). Ukłon: akcja bonusowa, raz na walkę, następny skill w tej turze bez kosztu Tricków (współdzieli akcję bonusową z Szybką ręką i Krokiem w mroku).
- **Stała kość skilli:** 1k8 + mod Zr + premia z mapy poziomów `AT_SkillBonus` +1 / +2 / +3 od poz. 5 / 9 / 12 (odpowiednik zaklęcia łuku z modelu, balans bez zmian). Salwa i Przebijający strzał 1k6, Rozszczepiony 1k8 − 2, Wymierzony 1k8 + poziom + 2× Zr + kości celowania. Lepszy łuk daje trafienie i zwykły atak.

### Progresja przyjęta (wersja 4)
| Poz. | Wpisy w panelu |
|---|---|
| 1 | Triki (z Trikiem z ataku), Rozdzierająca strzała, Atut sztukmistrza (z Asem w rękawie), Odskok |
| 2 | Akcje: Salwa (3 m) + Krok w mroku |
| 3 | Tarcza ze sztuczek, **wybór A (Tempo / Showman)**, **wybór B (Kurtyna / Oklaski / Bis = Długi pokaz + akcja Ukłon)** (Strzał teleportujący usunięty 2026-12-03) |
| 4 | feat, Szybkie sztuczki, Szybka ręka |
| 5 | Akcje: Wymierzony + Rozszczepiony strzał, Większa pula trików |
| 6 | Mistrzostwo trików II |
| 7 | Cienisty łucznik |
| 8 | feat, Przebijający strzał, Drabinka zwrotów |
| 9 | Większa pula trików, **druga opcja A**, **druga opcja B** |
| 10 | Detonator, Strażnik mroku |
| 11 | Mistrzostwo trików III |
| 12 | feat, Baśniowa łowczyni |
| 13 | **trzecia (ostatnia) opcja B**, okno z jedną pozycją (UnlockLevelCurve) |
| 14 | Znikający łucznik |
| 15 | — |
| 16 | feat |
| 17 | Ostatni trik, Większa pula trików |
| 18 | Wielki pokaz |
| 19 | — |
| 20 | Wielki finał |

Skutki do sprawdzenia modelem w P1: gracz z Showmanem bez Tempa (3–8): pula/ekonomia; gracz z Tempem bez Showmana na 8: Drabinka bez źródła „4. skill w Show”. Wielki pokaz (18) i Wielki finał wymagają Showmana — od 9 każdy go ma.

Ryzyka v2 (bez liczb): (1) wybór Długiego pokazu na 3 = brak Tempa na 3–10, czyli brak głównego źródła Tricków na start tury (floor klasy); (2) drabinka dopiero na 8 i Echo/Szybka ręka jako jedyne zwroty na 4–7 — poz. 5–7 słabsze niż w BV2; (3) Show 4 (aura, źródło drabinki) wymaga 4 różnych skilli w turze — każde usunięcie skilla (Echo) to utrudnia.

### Doprecyzowania wersji 4 po audycie v1.0 (decyzje autora 2026-12-02)
Tabela wersji 4 bez zmian; poniżej liczby i zakresy przyjęte przy audycie (szczegóły: `docs/AUDYT_DO_ZROBIENIA.md` pkt 2, `decyzje_i_zmiany.md`). Starsze tabele (wersja 1–3) to historia: średni pancerz na poz. 2 z wersji 1 nie obowiązuje.
- **Pancerz (A10):** tylko lekki, jak łotr — bez średniego pancerza na żadnym poziomie.
- **Wielki finał (A2):** od aktywacji dopłaty Szybkich sztuczek 0, 0, 0, potem 1, 4, 8 (dalej 8).
- **Ukłon (A4 + po modelu balansu):** następny skill bez kosztu w Trikach, poza Detonatorem (zawsze 3); przy włączonych Szybkich sztuczkach dopłata jest płatna (skill kosztuje samą dopłatę, bez akcji).
- **Salwa (A6):** 1k6 + premia z poziomu, bez Zręczności; Przebijający 1k6 + Zr + premia; pozostałe kości bez zmian.
- **Zatwierdzone jak wdrożone:** Strażnik mroku 2 przechwycenia (2, potem 4 Tricki, kasuje Tempo), Kurtyna (Tarcza jak za 2 Tricki, limit 4 × poziom), Publiczność raz na rundę, Strzał teleportujący (1k4 wrogowi zawsze), As w chwili trafienia, drabinka „4. skill” bez Showmana, Detonator (3 DoT-y od dowolnej postaci AT).
- **Model (A15, `docs/BALANS_v1.0.md`):** Showman na 3–8 zostaje świadomie słabszy, poz. 5 bez zmian.

## Wersja 5 (decyzje autora 2026-12-04): bez rang
Zastępuje wersję 4 tam, gdzie się różnią. Szczegóły: `docs/PRZEBUDOWA_BEZ_RANG.md`, `decyzje_i_zmiany.md` (wpisy 2026-12-04).
- Skille przez `AddSpells` (akcje przy awansie, bez pasywek): Rozdanie (1), Deszcz sztuczek + Mignięcie (2), **Rozszczepiony (4)**, Przebicie (8), Detonator (10), Wielki finał (20).
- **Mistrzostwo trików I / II / III (5 / 7 / 11):** widoczna pasywka, daje Gwóźdź programu i Przetasowanie (jedyne skille z rangami) i podnosi ich rangę. Przetasowanie z 4 na 5. Poz. 6 bez rang.
- Bez rang: Rozdanie (4 warianty: Krwawienie, Trucizna, Podpalenie, Zguba), Salwa (3 pary DoT-ów, 2–3 strzały po 1k4, k20 od 10 na DoT, pełny Atut), Mignięcie (kolejne użycia w turze za 2 triki), Przebicie.
- Debuffy: kubek tur (+1 na nałożenie, Bis +2; przy 4 poziom w górę i 2 tury), DoT-y I–V (1k4…5k4), Zguba I–II. Spowolnienie i Odsłonięcie usunięte. „Mój debuff” = dowolny status `AT_` na celu.

| Poz. | Wpisy w panelu (zmiany względem v4) |
|---|---|
| 4 | feat, Szybkie sztuczki, Akcje: Rozszczepiony |
| 5 | Mistrzostwo trików I (Akcje: Gwóźdź programu + Przetasowanie), Większa pula trików |
| 6 | — |
| 7 | Mistrzostwo trików II, Cienisty łucznik |
| 8 | feat, Akcje: Przebicie, Drabinka zwrotów |
| 11 | Mistrzostwo trików III |

## Wersja 6 (decyzje autora 2026-12-04, po audycie kodu) — AKTUALNA
Zastępuje wersję 5 tam, gdzie się różnią. Układ skilli bez zmian; doprecyzowanie puli i obrażeń z 2026-12-06 opisano niżej. Szczegóły audytu: `docs/AUDYT_2026-12-04.md`, `decyzje_i_zmiany.md`.

**Rzut triku (zasada ogólna):** tylko Rozdanie rzuca 2×k20 od 7 (z ułatwieniem). Każdy efekt dodatkowy (strzała Deszczu sztuczek, debuff Przebicia, przeniesienie na odbicie Serii) rzuca k20 od 10 bez ułatwienia (55%).

**Zmiany zasad:**
- **Przebicie (B2):** losowy debuff po oblanym rzucie na Siłę wchodzi przy k20 od 10 (wcześniej bez rzutu). Przewrócenie zawsze. Przewrócenie z tego samego strzału nie daje mu Atutu (C1).
- **Deszcz sztuczek (B3):** 2. i 3. strzała mają własny rzut na trafienie (k20 + Zręczność + biegłość przeciw KP celu, bez magii łuku). 20 = trafienie krytyczne (2k4), 1 = pudło. Pudło: bez obrażeń i bez rzutu triku. Efekty broni tylko na 1. strzale. Śmierć celu kończy jego serię (inne cele w obszarze dostają swoje strzały).
- **Seria / Rozszczepiony (B6):** odbicie przenosi debuff z 1. celu tylko przy k20 od 10 (wcześniej 2×k20 od 7).
- **Detonator + Bis (B1):** Bis **nie** dokłada tiku przy detonacji (wycofane ustalenie z wersji 5). Bis działa tylko przez kubek (+2 tury zamiast +1), co i tak podnosi tiki Detonatora (kości = poziom × tury).
- **Publiczność (C3):** zabójstwo ciosem Detonatora też się liczy: +3 triki (Detonator) i +1 trik (Publiczność, raz na rundę).
- **Znikający łucznik (A3):** w ukryciu i niewidzialności celowo nie pyta o przerwanie.

**Potwierdzone bez zmian (celowe, nie błąd):**
- Strażnik mroku: przechwycenie zdejmuje z atakującego **wszystkie** twoje debuffy, mimo konfliktu z Detonatorem (koszt przechwycenia). „Mój debuff” bez sprawdzania źródła, jak w całej klasie (B5).
- Ukłon nie obniża dopłaty kolejnych Mignięć (B4).
- **Pula Tricków (decyzja autora 2026-12-06):** przyrost `TRICKS_PER_LEVEL` na poziomach 1, 4, 8, 12 i 16 (plus premia `AT_TricksPool`); wartość `3` jest w `tools/balans.json`. Multiclass na poziomie 1 dostaje tę samą wartość.
- **Obrażenia broni (decyzja autora 2026-12-06):** Rozdanie, Gwóźdź programu, pierwszy cel Serii, Przebicie i pierwszy strzał Deszczu sztuczek korzystają z obrażeń i typu obrażeń broni. Gwóźdź programu nie dodaje Zręczności drugi raz. Statusowe strzały 2/3 Salwy i skoki Serii zachowują stałe kości; ich działanie w grze wymaga sprawdzenia.
