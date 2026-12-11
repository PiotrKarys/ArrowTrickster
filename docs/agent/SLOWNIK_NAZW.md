# Słownik nazw: kod ↔ gra PL ↔ gra EN ↔ nazwy z dokumentów

W projekcie ta sama zdolność ma do czterech nazw: identyfikator w kodzie (`AT_…`), nazwę w polskiej lokalizacji gry, nazwę angielską i nazwę roboczą z dokumentów oraz komentarzy (często starszą). **Przy rozmowie z autorem i w tekstach dla gracza używaj nazw z kolumny „Gra PL”.** Nazwy robocze z dokumentów nadal występują w README, koncepcie, komentarzach Lua i w nazwach plików.

Stan: 2026-12-11, dane z `tools/at_registry.json`, `tools/stats_src/*.txt` (`DisplayName`) i `Mods/…/Localization/{English,Polish}/*.xml`. Gdy zmieni się loca, odśwież tabelę skryptem na końcu.

## Aktywne zdolności (spelle)

| Kod (`AT_…`) | Poz. | Gra PL | Gra EN | Nazwy robocze w dokumentach / Lua |
|---|---:|---|---|---|
| `AT_Lacerating` (+ warianty `_Bleed/_Poison/_Burn/_Bane`) | 1 | Rozdanie | Dealer's Choice | Lacerating, Rozrywający strzał |
| `AT_Volley` (+ `_BloodMist/_Rot/_Embers`) | 2 | Deszcz sztuczek | Trick Volley | Salwa, Volley (`Mechanics/Volley.lua`) |
| `AT_UmbralStep` | 2 | Mignięcie | Flicker | Krok w mroku, UmbralStep |
| `AT_TakeABow` | 3 (przez Bis) | Ukłon | Take a Bow | Bow (`Mechanics/Bow.lua`) |
| `AT_Split` (+ `_Hop`, `_Hop3..5`) | 4 | Seria | Splitting Shot | Rozszczepiony strzał, Splitting (`Mechanics/Splitting.lua`) |
| `AT_Aimed`, `_II`, `_III` | 5/7/11 | Gwóźdź programu | Showstopper | Wymierzony strzał, Aimed |
| `AT_Sleight`, `_II`, `_III` | 5/7/11 | Przetasowanie | Shuffle | Szybka ręka, Sleight of Hand |
| `AT_Piercing_I` | 8 | Przebicie | Piercing Shot | Przebijający strzał, Piercing |
| `AT_Detonator` / `AT_Detonator_Strike` | 10 | Prestiż / Cios Prestiżu | The Prestige / Prestige Strike | **Detonator** (`Mechanics/Detonator.lua`, `at_deto`) |
| `AT_Sentinel_Shot` | 10 | Odwrócenie uwagi: strzał | Misdirection: Intercept | Strażnik mroku, Sentinel |
| `AT_Vanish_Step` | 14 | Wyparowanie | Vanishing Act | Znikający łucznik, Vanish |
| `AT_GrandFinale` | 20 | Wielki finał | Grand Finale | GrandFinale |

## Przerwania

| Kod | Poz. | Gra PL | Gra EN | Robocze |
|---|---:|---|---|---|
| `AT_Interrupt_Sentinel` | 10 | Odwrócenie uwagi | Misdirection | Strażnik mroku (przechwycenie) |
| `AT_Interrupt_Vanish` | 14 | Wyparowanie | Vanishing Act | Znikający łucznik (reakcja) |

## Pasywki i wybory

| Kod | Poz. | Gra PL | Gra EN | Robocze |
|---|---:|---|---|---|
| `AT_WeaponTrick` | 1 | Trik z ataku | Weapon Trick | zwykły atak +1 Trick (`Tempo.lua`) |
| `AT_TricksPool` | 1 | Pula trików | Trick Pool | premia (Zr+Cha)/4 |
| `AT_TricksShortRest` | 1 | Oddech | Catch Your Breath | krótki odpoczynek 50% |
| `AT_TrickSpent_Track` | 1 | Licznik wydanych trików | Trick Spent Tracker | ukryty hak |
| `AT_Moc` | 1 | **Atut** | Trump Card | **Moc**, Atut sztukmistrza (`Power.lua`) |
| `AT_Ace`, `AT_Ace_Miss` | 1 | As w rękawie | Ace | Ace |
| `AT_Evasion` | 1 | Odskok | Evasion | — |
| `AT_ShieldOfTricks` | 3 | **Mistrz ceremonii** | Master of Ceremonies | **Tarcza ze sztuczek**, Shield (`Shield.lua`) |
| `AT_Tempo` | 3/9 (wybór A) | Tempo | Tempo | — |
| `AT_Showman` | 3/9 (wybór A) | **Rytm** | Rhythm | **Showman**, Show |
| `AT_Curtain` | 3/9/13 (wybór B) | Podniesienie kurtyny | Curtain Call | Kurtyna |
| `AT_Audience` | 3/9/13 (wybór B) | Oklaski | Applause | **Publiczność**, Audience |
| `AT_LongShow` | 3/9/13 (wybór B) | Bis | Encore | **Długi pokaz**, LongShow |
| `AT_QuickTricks` | 4 | Szybkie sztuczki | Quick Tricks | QuickTricks |
| `AT_Split_Track` | 4 | Seria | Splitting Shot | ukryty hak Serii |
| `AT_Mastery_I/II/III` | 5/7/11 | Mistrzostwo trików I/II/III | Trick Mastery I/II/III | rangi (jedyne w klasie) |
| `AT_ShadowArcher` | 7 | **Zgaszone światło** | Lights Out | **Cienisty łucznik** |
| `AT_Ladder`, `AT_Ladder_Track` | 8 | Owacja na stojąco | Standing Ovation | **drabinka** (`Ladder.lua`) |
| `AT_Sentinel` | 10 | Odwrócenie uwagi | Misdirection | **Strażnik mroku** |
| `AT_FabledHuntress` | 12 | Sokole oko | Hawkeye | Fabled Huntress |
| `AT_VanishingArcher` | 14 | Wyparowanie | Vanishing Act | **Znikający łucznik** |
| `AT_LastTrick` | 17 | **Podwinięte rękawy** | Nothing Up My Sleeve | **Ostatni trik** |
| `AT_GrandShow` | 18 | Wielki pokaz | Grand Show | — |

Wybory w panelu awansu (`at_registry.json` → `wybory`): **A** `AT_PerformanceStyle` = Tempo / Rytm (poz. 3 i 9); **B** `AT_StageAct` = Podniesienie kurtyny / Oklaski / Bis (poz. 3, 9, 13).

## Inne skróty z dokumentów
- **Triki / Tricks / `AT_Tricks`** — zasób klasy (UUID w `uuid_registry.md`). Nigdy goła nazwa `Tricks` w danych (FAIL `check_mod` 6b).
- **„Mój debuff”** — dowolny status `AT_` z rodzin Krwawienie/Zatrucie/Rozżarzenie/Zguba na celu, bez sprawdzania źródła; liczony wyłącznie w Lua (D8).
- **Kubek** — mechanika narastania czasu i stopnia debuffu przy kolejnych nałożeniach.
- **Rzut triku** — k20 na nałożenie efektu (Rozdanie 2×k20 od 7; reszta k20 od 10).
- **Show / ciąg / Rytm** — licznik różnych zdolności w turze (`TurnCounter.lua`).
- **D1…D10, A10, O64, P1…P11, B1…B6, C1…C3, Z1, V1…V6, W1…W2, U20** — identyfikatory decyzji, audytów i uwag z testów; szukaj ich w `decyzje_i_zmiany.md`, potem w `docs/archiwum/decyzje_i_zmiany_pelny_do_2026-12-06.md`.
- **Stara klasa / BV2 / `ArrowTrickster_old` / tag `bv2-final`** — poprzednia wersja (z rangami); tylko źródło wzorców.
- **DA, MW, NB, BM** — mody referencyjne: Death Archer, Mind Weaver, Nightbringer, Blood Mage (`BG3Reference\`).

## Odświeżenie tabeli
```bash
python3 - <<'EOF'
import json,re,glob
d=json.load(open('tools/at_registry.json'))
def loca(lang):
    t=open(glob.glob(f'Mods/*/Localization/{lang}/{lang.lower()}.xml')[0],encoding='utf-8').read()
    return dict(re.findall(r'contentuid="([^"]+)"[^>]*>([^<]*)<',t))
pl,en=loca('Polish'),loca('English')
dn,using,cur={}, {}, None
for f in glob.glob('tools/stats_src/*.txt'):
    for line in open(f,encoding='utf-8'):
        m=re.match(r'new entry "([^"]+)"',line)
        if m: cur=m.group(1)
        m=re.match(r'using "([^"]+)"',line)
        if m and cur: using[cur]=m.group(1)
        m=re.match(r'data "DisplayName" "([^";]+)',line)
        if m and cur: dn[cur]=m.group(1)
def h(n):
    while n and n not in dn: n=using.get(n)
    return dn.get(n)
for sec in ['spells','interrupts','passives']:
    for e in d[sec]:
        print(sec, e['name'], e.get('poziom'), pl.get(h(e['name'])), en.get(h(e['name'])), sep=' | ')
EOF
```
