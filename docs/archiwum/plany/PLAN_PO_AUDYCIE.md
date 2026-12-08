# Plan po audycie 2026-12-04 (wszystko poza balansem)

Stan wyjściowy: audyt zamknięty i zacommitowany (`21a9fe8`, drzewo czyste). Balans świadomie odłożony.
Zasada: jeden obszar naraz; po obszarze z kodem `gen_registry --check` 0 różnic, `check_mod` PASS, offline `static` i `state` 0 FAIL, krótki raport. Bez buildu, mostu i commita bez zgody autora.

## Kolejność (rekomendacja, do potwierdzenia)
2 Synergie → 4 AI → 1 Czytelność → 5 AutoEquip (po teście autora) → 3 Środowisko → 6 Odczucie → 7 MCM → 8 Wydanie → 9 Card Trickster.
Powód: 2 i 4 to raporty bez zmian mechaniki (szybkie, dają wiedzę do 1); 5 czeka na log z gry; 6–9 to oprawa i wydanie.

---

## 1. Czytelność dla gracza
**Stan 2026-12-04: zrobione** (`decyzje_i_zmiany.md`, „obszar 1”; test: checklista sekcja F).
**Stan:** Moc ma już `DescriptionParams` (`Passive.txt:57`, `LevelMapValue(AT_Moc)`). Na stałe w tekście: kości DoT-ów w kubku (1k4…5k4 na stopień, ok. 20 miejsc w `polish.xml`), kości Wymierzonego (2k8/3k8/4k8), Salwa (1k4, krytyk 2k4), dopłaty Szybkich sztuczek 1/2/4/8, Finał 1/4/8, progi k20.
Napisy nad głową dziś: rzut triku „Trik nieudany (1)” / „Trik udany (15)” (`AT_DROLL_*`), Salwa „Trafienie” / „Pudło” / „Trafienie krytyczne” (`AT_VOLLEY_TXT_*`), Moc bez napisu (tylko dziennik: „Atut”, `DisableOverhead`).
**Co zrobić:** liczby, które gra umie policzyć (kości obrażeń, `LevelMapValue`, `Distance`), przez `DescriptionParams`; liczby z Lua (dopłaty, progi) zostają tekstem, ale z jednego miejsca (tabela w opisie). Jeden format napisów.
**Sprawdzić:** czy `DescriptionParams` z `DealDamage(LevelMapValue(...))` w statusie DoT pokazuje kość dla bieżącego stopnia (wzorzec vanilla do znalezienia).
**Ryzyko:** opis z parametrem wyświetla się tylko w tooltipie (nie w panelu awansu); zły indeks `[1]` = pusty tekst.

## 2. Synergie z vanillą (raport, plik:linia)
**Stan 2026-12-04: raport gotowy (tabela niżej), bez zmian w kodzie** — Salwa zostaje (decyzja autora), Strzelec wyborowy +10 do balansu; punkty do gry w checkliście F.
Skille AT rzucają `Attack(AttackType.RangedWeaponAttack)` (dziedziczą po `Projectile_MainHandAttack` / `Target_Volley`). Warunki vanilli `IsWeaponAttack()` / `IsRangedWeaponAttack()` patrzą tylko na `HitDescription.AttackType` (`Shared/.../CommonConditions.khn:211-217`, `:233-237`), nie na flagę spella. Więc:
| Źródło | Plik:linia | Skille AT |
|---|---|---|
| Styl walki Łucznictwo +2 do trafienia | Shared `Passive.txt:820-826` `RollBonus(RangedWeaponAttack,2)` | dostają (poza 2. i 3. strzałą Salwy: rzut w Lua) |
| Strzelec wyborowy −5/+10 | Shared `Passive.txt:2391` `RollBonus(RangedWeaponAttack,-5)`, `CharacterWeaponDamage(10)` | −5 tak; +10 **VERIFY** (`CharacterWeaponDamage` przy `DealDamage` stałej kości, nie broni). Jeśli działa: Wymierzony +10 na strzał = przepał (balans) |
| Strzelec wyborowy, niski teren | Shared `Passive.txt:2399` | tak |
| Rękawice łucznictwa | GustavDev `Passive.txt:3183-3188` `IF(IsRangedWeaponAttack()):CharacterWeaponDamage(2)` | jak +10 wyżej (VERIFY) |
| Łuk z Siłą do obrażeń (typ Titanstring) | GustavDev `Passive.txt:3485-3490` `IF(IsRangedWeaponAttack()):DamageBonus(max(1,StrengthModifier))` | tak (`DamageBonus` działa na każde obrażenia trafienia) |
| Efekty broni (np. +1k4 ognia łuku, Kula Ciemności) | `ExecuteWeaponFunctors(MainHand)` w każdym skillu poza Przebiciem | tak; Salwa tylko 1. strzała (decyzja autora) |
| Mikstura wielkiego łucznika | GustavDev `Passive.txt:2639` | tak |
| Magiczne strzały (Strzała ognia itd.) | osobne spelle przedmiotów | nie dotyczą skilli (zwykła akcja gry) |
| Premia magiczna łuku +1/+2/+3 do trafienia | silnik (broń) | skille tak; **2. i 3. strzała Salwy nie** (Lua liczy tylko Zr + biegłość, `Volley.lua:102-108`) |
| Showman (Cha do ataku) | AT | **2. i 3. strzała Salwy nie** (to samo) |

**Dziury:** rzut Lua Salwy pomija każdą premię do trafienia (magia łuku, Łucznictwo, Showman, Błogosławieństwo; też kary: −5 Strzelca). **Przepały (do balansu):** Strzelec wyborowy +10 na każdy skill, jeśli `CharacterWeaponDamage` działa.
**Sprawdzić w grze:** `CharacterWeaponDamage` na skillu (Strzelec włączony, Rozdzierająca: dziennik walki), łuk +1 na 2. strzale Salwy (log `volley#2`).
**Ryzyko:** odczyt premii z silnika w Lua nie ma pewnego API (VERIFY); lista znanych źródeł = ręczna lista do utrzymania.

## 3. Środowisko
**Stan 2026-12-04: przegląd zrobiony, bez zmian w kodzie** — wiersz multiclass progresji kompletny (pula, `AddSpells`, biegłości łuków/kusz i lekkiego pancerza, 1 umiejętność, pasywki poz. 1), cache „czy AT” czyszczony przy awansie/respecu/kreatorze, wczytanie w walce obsłużone (TurnCounter, C5, Power `FRESH`, Strażnik). Scenariusze: checklista sekcja F. Dwóch AT i multiplayer poza zakresem (decyzja autora).
**Stan kodu:** `U.IsArrowTrickster` z cache czyszczonym przy awansie, respecu i kreatorze (`TurnCounter.lua:648-651`); ModVars per postać (klucze z UUID); most i testy tylko host; `U.PartyMembers` z `DB_Players`.
**Do sprawdzenia:** (a) multiclass: `LevelMapValue(AT_SkillBonus/AT_Moc)` liczy poziom postaci czy klasy (**VERIFY**: AT 1 + Wojownik 11 może mieć premię jak AT 12); pula Tricków z progresji AT (poziom klasy). (b) dwóch AT w drużynie: Detonator liczy DoT-y „od dowolnej postaci AT” (zamierzone), Moc/As per strzelec. (c) multiplayer: Lua tylko serwer; napisy statusami (widać u klienta). (d) respec: QuickTricks, Showman, Shield, AutoEquip reagują. (e) wczytanie w walce: C5 i Power `FRESH` już są. (f) tryb Honor: mody z BG3SE (zależne od wersji gry, sprawdzić).
**Wynik:** scenariusze do `docs/CHECKLISTA_TESTU_GRA.md` (sekcja F) + ewentualne poprawki.

## 4. Towarzysz pod AI
**Stan 2026-12-04: pominięte (decyzja autora).** Notatka: dane mają już `AIFlags` na 4 Shoutach (`Spell_Shout.txt:13`, `:61`, `:86`, `:112`; wzorce vanilla `GrantsResources;UseAsSupportingActionOnly` Shared `Spell_Shout.txt:5`, `CanNotUse`); reszta skilli bez flag (AI liczy je z obrażeń i kosztu). Archetypy AI vanilli: Gustav `Public/Gustav/AI/Archetypes/`.
Postać AT pod AI to: wróg/sojusznik zauroczony, mody typu „AI Allies”, NPC z klasą AT (brak). AI gry nie wie o zwrotach z Lua, widzi tylko koszt `AT_Tricks` i obrażenia z danych.
**Do zrobienia:** przegląd flag AI w danych (wynik subagenta niżej), sprawdzenie, czy AI nie utyka (kontenery, Detonator bez celu, przełącznik Strażnika, Mignięcie za 2 triki).
**Ryzyko:** bez testu w grze z AI tylko ocena z danych.

## 5. Start postaci / AutoEquip
**Stan 2026-12-04: zrobione — AutoEquip usunięty** (decyzja autora; `decyzje_i_zmiany.md`, „obszar 5”).
**Stan:** `QoL_AutoEquip.lua` próbuje po `CharacterCreationFinished` (+1,5 s) i `RespecCompleted`. Szablon `c5403c1d…` = `WPN_Shortbow` (Shared `Weapon.txt:424`), zgodny. `Equipment.txt` jak vanilla łotr/łowca (`initialweaponset "Ranged"`, Shared `Equipment.txt:242`, `:271`) + łuk ×2 (pierwsza grupa przepada). Ostatni log (2026-12-04 00:27, sprzed A5): tylko respec Lae'zel, brak linii z kreatora.
**Hipoteza:** w nowej grze `CharacterCreationFinished` przychodzi, zanim Lua nasłuchuje (albo zanim ekwipunek istnieje), więc nic się nie dzieje. Log A5 rozstrzygnie: brak linii `AutoEquip: koniec kreatora` = zdarzenie nie dotarło.
**Poprawka (wariant do decyzji):** zapas przy pierwszym `LevelGameplayStarted`: postać AT bez broni dystansowej i bez znacznika ModVars „start zrobiony” → załóż łuk, ustaw znacznik (żeby nie zakładać łuku graczowi, który go zdjął).
**Sprawdzić:** `Osi.Equip` arność (VERIFY), log `Equip nieudane`.

## 6. Odczucie gry
**Stan 2026-12-04: zrobione** (12 skilli wg A; Salwa bez efektu na wariant — do obejrzenia w grze; `decyzje_i_zmiany.md`, „obszar 6”).
Wg `docs/ANIMACJE_PROPOZYCJE.md` (A/B/zostaw na skill). 3–4 najczęstsze: Rozdzierająca (6 wariantów), Salwa, Krok w mroku, Szybka ręka. Dźwięk: Detonator (cios) i Wielki finał przez efekt vanilli z dźwiękiem (`CastEffect`/`HitEffect`), bez własnych plików audio.
**Ryzyko:** GustavX = patch 8; animacja Target na Shout do obejrzenia; każde UUID efektu sprawdzone plikiem i linią.

## 7. Ustawienia dla gracza (MCM)
**Stan 2026-12-04: nie teraz (decyzja autora).**
Opcjonalne. MCM (Mod Configuration Menu) = nowa zależność. Kandydaci: AutoEquip wł./wył., napisy nad głową wł./wył., diagnostyka. Bez MCM: wszystko jak dziś (stałe).

## 8. Wydanie
**Stan 2026-12-04: szkic gotowy** — `docs/WYDANIE_v2.0.md`, `meta.lsx` 2.0.0.0; build `-Release v2.0` i publikacja po teście w grze (autor).
`docs/WYDANIE_v1.0.md` jest nieaktualny (rangi, Mistrzostwo II, Salwa 1k6). Do zrobienia: opis EN/PL na Nexusa wg obecnej klasy, changelog od v1.0, wymagania (BG3SE, UnlockLevelCurve dla 13–20), zrzuty (robi autor), czysty `build.ps1 -Release`.

## 9. Card Trickster
**Stan 2026-12-04: po wydaniu (decyzja autora)** — Faza A w osobnej sesji, potrzebny plik spec v1.0.
Osobny dodatek, osobne repo, spec v1.0 z 2026-12-03 (plik od autora, **nie ma go w repo** — potrzebny). Start od Fazy A (audyt wykonalności, raport, bez kodu).

---

## Pytania do autora (warianty, rekomendacja ★)
Odpowiedzi: sekcja niżej.
1. **Kolejność obszarów:** ★ 2, 4, 1, 5, 3, 6, 7, 8, 9 / inna.
2. **Salwa, rzut Lua 2. i 3. strzały (dziura z obszaru 2):** zostaw (tylko Zr + biegłość) / ★ dodaj znane źródła (magia łuku, Łucznictwo, Showman, Strzelec −5) / ★★ wszystko jak silnik (jeśli API pozwoli, VERIFY).
3. **Strzelec wyborowy +10 na skillach (jeśli działa):** ★ zostaw do balansu (tylko zapisać) / zablokować na skillach AT.
4. **AI:** ★ minimum (AI nie utyka i nie marnuje trików: flagi w danych) / pełne strojenie / pominąć.
5. **Tooltipy:** ★ liczby z gry przez `DescriptionParams`, liczby z Lua tekstem / wszystko tekstem jak dziś.
6. **Format napisów nad głową:** ★ krótko „Trik 15 ✓” / „Trik 7 ✗”, Salwa „Trafienie” bez zmian / „Rozdzierająca: 15 (udany)” z nazwą skilla / zostaw.
7. **Moc nad głową:** ★ bez napisu (dziennik „Atut”) / napis „Atut” nad celem.
8. **AutoEquip, zapas przy wczytaniu gry:** ★ tak, raz na postać (znacznik) / tylko kreator i respec jak dziś.
9. **Środowisko, zakres:** multiclass / dwóch AT / multiplayer / Honor (wielokrotny wybór).
10. **Multiclass, premia skilli (`LevelMapValue`):** jeśli liczy poziom postaci: ★ zostaw (jak wiele klas vanilli) / przeliczać od poziomu AT.
11. **Animacje:** ★ wszystkie warianty A z `ANIMACJE_PROPOZYCJE.md` / tylko 4 najczęstsze / wybiorę per skill.
12. **Dźwięk Detonatora i Finału:** ★ efekt vanilli z dźwiękiem / bez dźwięku.
13. **MCM:** ★ nie teraz / tak (AutoEquip, napisy, diagnostyka).
14. **Wydanie, numer i języki:** ★ v1.1, opis EN + PL / v2.0.
15. **Card Trickster:** ★ Faza A po wydaniu (potrzebny plik spec) / Faza A teraz / później.

## Odpowiedzi autora (2026-12-04)
| # | Decyzja |
|---|---|
| 1 | **Najpierw gracz:** 1 Czytelność → 6 Odczucie → 2 Synergie → 4 AI → 5 AutoEquip → 3 Środowisko → 7 MCM → 8 Wydanie → 9 Card |
| 2 | Salwa, rzut Lua 2. i 3. strzały: **zostaw** (Zr + biegłość) |
| 3 | Strzelec wyborowy +10: **zapisać, decyzja w balansie** (sprawdzić w grze) |
| 4 | AI: **pominąć** (obszar 4 = tylko notatka w raporcie) |
| 5 | Tooltipy: **liczby z gry** (`DescriptionParams`), liczby z Lua tekstem w jednym miejscu |
| 6 | Napisy nad głową: **z nazwą efektu, bez liczby** — sukces: nazwa efektu (para Salwy: obie nazwy), porażka: „Odparte”; liczba k20 nie na napisie |
| 7 | Moc: **bez napisu** |
| 8 | AutoEquip: **usunąć** (gracz zakłada łuk sam) |
| 9 | Środowisko: **multiclass** oraz **respec / wczytanie / Honor** (bez dwóch AT i multiplayera) |
| 10 | Multiclass, `LevelMapValue`: **zostaw poziom postaci** |
| 11 | Animacje: **wszystkie warianty A** z `ANIMACJE_PROPOZYCJE.md` |
| 12 | Dźwięk Detonatora i Finału: **efekt vanilli z dźwiękiem** |
| 13 | MCM: **nie teraz** |
| 14 | Wydanie: **v2.0, opis EN + PL** |
| 15 | Card Trickster: **Faza A po wydaniu** (plik spec od autora) |

Skutki: obszar 4 i 7 bez kodu (notatka). Obszar 5 = usunięcie `QoL_AutoEquip.lua` (+ `OWNS_DATA`, testy, stała `TEMPLATES`), `initialweaponset "Ranged"` i łuk w ekwipunku zostają. Obszar 9 poza tą sesją.
