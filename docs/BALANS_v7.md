# Balans v7: obrazenia Arrow Trickster liczone na prawdziwym kodzie moda

Wygenerowano: 2026-12-10, czas obliczen 233 s, polecenie: `python -P tools/balance_v7.py --md --n 100 --k 3 --restarts 2 --nval 60 --seed 1`.
Raport jest generowany (nie edytowac recznie). Liczby: **wylacznie z `tools/balans.json`** (przez `Core/Registry.lua`, `R.balance`) i z danych statow (`Public/.../Stats/Generated`); zalozenia walki z `docs/BAZY_PORÓWNAWCZE.md`.

> **Uwaga (zaleznosc z `docs/PLAN_USPRAWNIEN_OFFLINE.md`, U3):** obrazenia broni i ciosu Prestizu nie sa jeszcze potwierdzone w grze (`docs/STAN_PROJEKTU.md`, 'Do zrobienia' pkt 1). Model liczy kod i dane poprawnie, ale nie wiadomo, czy gra robi to samo; wartosci bezwzgledne przed potwierdzeniem traktowac jako gorna granice.

## Jak liczy model
- **Kod:** to samo Lua co w grze, uruchamiane przez atrape BG3SE (`tools/offline/prelude.lua`) z silnikiem scenariuszy `tools/offline/scen.lua`; model `tools/offline/balans_v7.lua` tylko wykonuje tury. Koszty, Szybkie sztuczki, Rytm, Tempo, drabinka, Prestiz, Wielki final, Ostatni trik, Uklon, Moc, zwrot Asa, rzuty k20 debuffow i kubek, strzaly Deszczu, obrazenia skokow Serii i przeniesienie debuffu, losowy debuff Przebicia liczy **mod** (rzuty przez `Ext.Math.Random` ze stalym ziarnem).
- **Zastepuje silnik gry** (w grze robi to silnik, nie mod): rzut ataku k20 vs KP (premia: Zr + bieglosc + zaklecie broni + premie z `Boosts` statusow i pasywek, np. Pokaz, Mistrzostwo I), przewaga (Ostatni trik, znacznik Asa), krytyk (kosci x2, prog 19 z Bajeczna lowczynia), rzut obronny Przebicia (DC 8 + bieglosc + Cha z `balans.json`), kolejne cele Serii (tylko gdy stac na prog doplat z `SPLIT_HOP_COSTS`), tiki DoT (`TickFunctors`) i uplyw statusow, zdejmowanie nizszego poziomu rodziny przez wyzszy.
- **Statystyki** (jak `docs/BAZY_PORÓWNAWCZE.md`): KP celu 13/14/15/16 dla poz. 1-4/5-8/9-11/12+; zaklecie broni +0/+1/+2/+3 (poz. 1/5/9/12) w ataku i obrazeniach; bieglosc 2 + (poz.-1)/4; Zr 3/4/5 (poz. 1/4/8), Cha 3/4/5 (poz. 1/12/16); bron: krotki luk k6, sztylet k4 (Prestiz); pula Trikow z progresji + progi sumy modyfikatorow Zr+Cha (`TRICKS_POOL_THRESHOLD_*`). Krytyk 5% (19-20 od poz. 12). Bez Haste, przedmiotow i terenu.
- **Walka:** 4 rundy, wrog przezywa (bez zabojstw: Publicznosc, zwrot Prestizu za zabojstwo i drabinka za zabojstwo = 0), pelna pula na starcie. Obrazenia DoT z tikow po turze AT liczone, lacznie z tikiem po 4. turze (jak dawny model v6); bazy vanilli liczone tylko z wlasnych tur.
- **Kolumny:** 'AT sr. z 4 tur' = srednia obrazen na ture z 4 rund (z tikami DoT po kazdej turze); 'AT 1. tura' = 1. runda; % = AT sr. / srednia z 4 tur bazy (nie 1. tura). Wybor poziomow = najlepsza kombinacja (A: Tempo / Rytm na poz. 3 i 9; B: Kurtyna / Publicznosc / Dlugi pokaz na poz. 3, 9, 13; wszystkie kombinacje w tabeli nizej).
- **Warianty:** 1 cel; 3 cele (skupione: pojedyncze skille w cel 1; Deszcz trafia wszystkie 3, Przebicie 2 cele, Seria skacze po kolejnych celach); boss: KP +3 i rzut obronny +3 (bazy: KP +3, Nightbringer z Polnocnymi lowami).
- **Zalozenie spoza danych:** modyfikator rzutu obronnego Sily celu (Przebicie) 2/3/4/5 na poz. 1-8/9-12/13-16/17-20 (zalozenie z dawnego modelu v6; w bossie +3).
- **Polityka gracza (deterministyczna, stale ziarna):** wiazka po 4 rundach z odtwarzaniem prefiksu walki od zera (atrapa nie kopiuje stanu). Szablon tury = uporzadkowana lista skilli (symbole nizej); pierwszy skill idzie na akcje, kolejne jako Szybkie sztuczki (doplaty z kodu), niedostepny (za malo Trikow, raz na ture/walke, brak akcji) jest pomijany jak w grze; wariant Rozdania i Deszczu wybiera regula (pierwsza brakujaca rodzina DoT, potem najkrotszy debuff; Deszcz: para pokrywajaca najwiecej brakujacych rodzin). Szablony szuka wspinaczka (wstaw/usun/zamien/przestaw symbol) oceniana srednia z K ziaren tej samej walki (wspolne ziarna dla kandydatow); wiazka B=2 trzyma po jednym planie dla dwoch wycen pozostalych Trikow (lambda 0 i lambda = obrazenia na wydany Trick najlepszego szablonu 1. rundy); ocena stanu po rundzie r<4 = obrazenia dotad + przyszle tiki DoT z danych + lambda x pula; runda 4 liczy tylko obrazenia. Niezalezne przeszukania (`--restarts`) wybieraja plan po walidacji na osobnych ziarnach; liczby w tabelach to **osobna ocena koncowa** planu na nowych ziarnach (bez obciazenia wyborem).
- **Uproszczenia:** wybor 'B' to tylko Uklon (Dlugi pokaz); Kurtyna i Publicznosc nie zmieniaja obrazen bez zabojstw. Zguba (Bane) i obrazenia debuffow wroga na AT pominiete; Zguba nie jest nakladana przez regule Rozdania (Przebicie losuje wsrod 4 rodzin). 3 cele: pojedyncze skille zawsze w cel 1 (polityka nie rozprasza ognia). Szum: srednia z 100 walk na plan; plany z roznych ziaren przeszukania roznia sie o kilka procent (wartosci +-5%).

## Wyniki: srednia obrazen na ture z 4 rund (AT) i procent bazy (srednia z 4 tur, `tools/vanilla_top_model.py`)

### Wariant: 1 cel

| Poz | AT sr. z 4 tur | AT 1. tura | Wybor poziomow | % Throwzerker | % Gloom | % Wojownik | % Woj+Haste | % Mnich | % Nightbringer |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 6.3 | 5.8 | - | 111% | 93% | 81% | 49% | 86% | 136% |
| 2 | 7.2 | 8.9 | - | 127% | 92% | 80% | 51% | 65% | 155% |
| 3 | 14.4 | 16.4 | Tempo+Bis | 144% | 144% | 115% | 82% | 129% | 134% |
| 4 | 19.6 | 31.5 | Tempo+Bis | 91% | 109% | 99% | 70% | 68% | 153% |
| 5 | 43.4 | 54.1 | Tempo+Bis | 113% | 141% | 123% | 79% | 90% | 137% |
| 6 | 45.0 | 54.8 | Tempo+Bis | 117% | 140% | 113% | 72% | 93% | 142% |
| 7 | 51.8 | 60.5 | Tempo+Bis | 135% | 161% | 130% | 83% | 107% | 146% |
| 8 | 59.7 | 67.5 | Tempo+Bis | 114% | 154% | 134% | 85% | 107% | 159% |
| 9 | 78.3 | 108.7 | T+R+Bis | 140% | 178% | 155% | 98% | 131% | 179% |
| 10 | 85.2 | 100.5 | T+R+Bis | 134% | 164% | 166% | 106% | 143% | 194% |
| 11 | 88.6 | 105.9 | T+R+Bis | 140% | 171% | 128% | 78% | 139% | 123% |
| 12 | 108.3 | 139.3 | T+R+Bis | 161% | 181% | 149% | 92% | 161% | 146% |
| 13 | 110.9 | 147.0 | T+R+Bis | 165% | 175% | 143% | 88% | 165% | 137% |
| 14 | 111.7 | 147.9 | T+R+Bis | 148% | 162% | 144% | 88% | 166% | 138% |
| 15 | 113.9 | 148.9 | T+R+Bis | 151% | 165% | 146% | 90% | 169% | 131% |
| 16 | 124.7 | 152.5 | T+R+Bis | 165% | 181% | 160% | 98% | 185% | 143% |
| 17 | 129.2 | 127.6 | T+R+Bis | 171% | 179% | 135% | 87% | 181% | 138% |
| 18 | 130.1 | 128.6 | T+R+Bis | 172% | 181% | 136% | 88% | 182% | 139% |
| 19 | 131.0 | 129.5 | T+R+Bis | 134% | 137% | 137% | 88% | 184% | 131% |
| 20 | 132.0 | 130.5 | T+R+Bis | 135% | 138% | 108% | 69% | 185% | 132% |

### Wariant: 3 cele (skupione, bez zabojstw)

| Poz | AT sr. z 4 tur | AT 1. tura | Wybor poziomow | % Throwzerker | % Gloom | % Wojownik | % Woj+Haste | % Mnich | % Nightbringer |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 6.3 | 5.8 | - | 111% | 93% | 81% | 49% | 86% | 136% |
| 2 | 17.7 | 27.5 | - | 310% | 225% | 194% | 125% | 159% | 379% |
| 3 | 38.0 | 34.8 | Tempo+Bis | 381% | 382% | 305% | 217% | 343% | 354% |
| 4 | 48.5 | 41.8 | Tempo+Bis | 225% | 269% | 246% | 172% | 169% | 379% |
| 5 | 76.3 | 79.2 | Tempo+Bis | 199% | 248% | 217% | 139% | 158% | 242% |
| 6 | 76.9 | 79.9 | Tempo+Bis | 200% | 239% | 193% | 123% | 159% | 244% |
| 7 | 84.1 | 85.0 | Tempo+Bis | 219% | 261% | 212% | 135% | 174% | 237% |
| 8 | 94.7 | 125.5 | Tempo+Bis | 181% | 244% | 212% | 135% | 170% | 251% |
| 9 | 120.8 | 154.6 | T+R+Bis | 216% | 275% | 239% | 152% | 203% | 276% |
| 10 | 126.9 | 157.1 | T+R+Bis | 200% | 245% | 248% | 158% | 213% | 290% |
| 11 | 133.1 | 164.9 | T+R+Bis | 210% | 257% | 192% | 118% | 209% | 186% |
| 12 | 170.3 | 195.8 | T+R+Bis | 253% | 284% | 234% | 144% | 253% | 230% |
| 13 | 172.8 | 220.7 | T+R+Bis | 256% | 273% | 222% | 136% | 256% | 213% |
| 14 | 173.6 | 221.7 | T+R+Bis | 230% | 252% | 223% | 137% | 258% | 214% |
| 15 | 174.4 | 222.6 | T+R+Bis | 231% | 253% | 224% | 138% | 259% | 200% |
| 16 | 198.9 | 248.1 | T+R+Bis | 264% | 289% | 256% | 157% | 295% | 228% |
| 17 | 207.8 | 263.0 | T+R+Bis | 275% | 288% | 217% | 140% | 291% | 221% |
| 18 | 208.4 | 263.9 | T+R+Bis | 276% | 289% | 217% | 141% | 292% | 222% |
| 19 | 209.0 | 264.9 | T+R+Bis | 214% | 219% | 218% | 141% | 293% | 209% |
| 20 | 209.6 | 265.9 | T+R+Bis | 215% | 219% | 172% | 109% | 294% | 210% |

### Wariant: boss (KP +3, rzut obronny +3)

| Poz | AT sr. z 4 tur | AT 1. tura | Wybor poziomow | % Throwzerker | % Gloom | % Wojownik | % Woj+Haste | % Mnich | % Nightbringer |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 5.3 | 4.5 | - | 119% | 99% | 83% | 51% | 92% | 145% |
| 2 | 5.6 | 6.4 | - | 127% | 88% | 76% | 49% | 65% | 154% |
| 3 | 11.5 | 12.7 | Tempo+Bis | 149% | 143% | 114% | 81% | 134% | 124% |
| 4 | 15.9 | 24.2 | Tempo+Bis | 88% | 125% | 114% | 80% | 66% | 140% |
| 5 | 37.0 | 44.5 | Tempo+Bis | 114% | 164% | 144% | 92% | 91% | 130% |
| 6 | 37.5 | 45.1 | Tempo+Bis | 116% | 159% | 125% | 80% | 92% | 131% |
| 7 | 41.1 | 50.6 | Tempo+Bis | 127% | 175% | 137% | 88% | 101% | 128% |
| 8 | 47.8 | 72.1 | Tempo+Bis | 108% | 161% | 139% | 88% | 90% | 138% |
| 9 | 70.0 | 95.4 | T+R+Bis | 140% | 203% | 176% | 112% | 118% | 171% |
| 10 | 66.9 | 80.8 | T+R+Bis | 118% | 163% | 166% | 106% | 112% | 82% |
| 11 | 73.1 | 85.7 | T+R+Bis | 129% | 178% | 134% | 82% | 115% | 54% |
| 12 | 94.9 | 118.7 | T+R+Bis | 157% | 195% | 166% | 102% | 141% | 69% |
| 13 | 100.9 | 126.5 | T+R+Bis | 158% | 192% | 162% | 99% | 150% | 66% |
| 14 | 101.9 | 127.4 | T+R+Bis | 135% | 175% | 163% | 100% | 151% | 66% |
| 15 | 102.8 | 128.4 | T+R+Bis | 136% | 176% | 165% | 101% | 152% | 62% |
| 16 | 110.7 | 131.0 | T+R+Bis | 147% | 190% | 177% | 109% | 164% | 67% |
| 17 | 120.9 | 138.1 | T+R+Bis | 160% | 195% | 155% | 100% | 169% | 67% |
| 18 | 121.8 | 139.1 | T+R+Bis | 162% | 196% | 156% | 101% | 171% | 67% |
| 19 | 122.8 | 140.0 | T+R+Bis | 126% | 149% | 157% | 102% | 172% | 64% |
| 20 | 125.9 | 156.2 | T+R+Bis | 129% | 153% | 127% | 81% | 176% | 65% |

## Najlepsze plany (symbole tury: L Rozdanie, V Deszcz, S Seria, A Gwozdz, P Przebicie, D Prestiz, W zwykly atak, Z Pokaz sztuczek, B Uklon, F Wielki final; kolejnosc = kolejnosc uzycia, rundy 1/2/3/4)

| Poz | Wariant | Wybor | Obr. na tury 1 / 2 / 3 / 4 | Plan |
|---|---|---|---|---|
| 1 | 1 | - | 6 / 6 / 7 / 7 | `L/L/L/L` |
| 1 | 3 | - | 6 / 6 / 7 / 7 | `L/L/L/L` |
| 1 | boss | - | 4 / 5 / 6 / 6 | `L/L/L/L` |
| 2 | 1 | - | 9 / 10 / 5 / 4 | `V/V/WV/WV` |
| 2 | 3 | - | 28 / 33 / 6 / 4 | `V/V/WV/WV` |
| 2 | boss | - | 6 / 8 / 5 / 3 | `V/V/WV/WV` |
| 3 | 1 | Tempo+Bis | 16 / 15 / 13 / 13 | `BLV/BV/BV/BV` |
| 3 | 3 | Tempo+Bis | 35 / 40 / 37 / 40 | `BLV/BV/BV/BV` |
| 3 | boss | Tempo+Bis | 13 / 12 / 10 / 11 | `BLV/BV/BV/BV` |
| 4 | 1 | Tempo+Bis | 31 / 16 / 14 / 17 | `WBVLS/BVLS/BVLS/BVLS` |
| 4 | 3 | Tempo+Bis | 42 / 46 / 44 / 62 | `BLV/V/V/LVS` |
| 4 | boss | Tempo+Bis | 24 / 13 / 12 / 14 | `WBVSL/BVSL/BSL/BSL` |
| 5 | 1 | Tempo+Bis | 54 / 36 / 34 / 50 | `BZVLSA/BZLSA/BLZA/BLZAV` |
| 5 | 3 | Tempo+Bis | 79 / 77 / 72 / 77 | `BZVAS/BZAVS/BZLVS/WBZAVS` |
| 5 | boss | Tempo+Bis | 44 / 32 / 36 / 36 | `BZVLSA/BZLSA/VBZLAS/WBZLAS` |
| 6 | 1 | Tempo+Bis | 55 / 36 / 43 / 46 | `BZVLSA/BZLSA/VBZLAS/BZLAS` |
| 6 | 3 | Tempo+Bis | 80 / 78 / 72 / 78 | `BZVAS/BZAVS/BZLVS/WBZAVS` |
| 6 | boss | Tempo+Bis | 45 / 32 / 36 / 37 | `BZVLSA/BZLSA/VBZLAS/WBZLAS` |
| 7 | 1 | Tempo+Bis | 60 / 45 / 42 / 60 | `BZVLSA/BZLA/BLZA/BLZAV` |
| 7 | 3 | Tempo+Bis | 85 / 85 / 82 / 85 | `BZVAS/BZAVS/BZAVS/WBZVAS` |
| 7 | boss | Tempo+Bis | 51 / 34 / 39 / 41 | `BZVLSA/BZLSA/VBZLAS/WBZLAS` |
| 8 | 1 | Tempo+Bis | 68 / 50 / 46 / 76 | `BZVLSA/BZLA/BLZA/VBLZAS` |
| 8 | 3 | Tempo+Bis | 126 / 66 / 86 / 101 | `BZVSAP/LBZSVAP/LBZVSAP/WBZVAP` |
| 8 | boss | Tempo+Bis | 72 / 39 / 42 / 38 | `BZVLSAP/WBZVLAP/WBLZAP/WBLZASP` |
| 9 | 1 | T+R+Bis | 109 / 79 / 70 / 55 | `BZVLSAP/BZLSAP/WBZLAP/BZLAP` |
| 9 | 3 | T+R+Bis | 155 / 99 / 104 / 125 | `BZVSAP/BZSVLAP/BZLVAP/BZVAP` |
| 9 | boss | T+R+Bis | 95 / 61 / 61 / 63 | `BZVLSAP/BZLVAP/BZALVP/SBZLAVP` |
| 10 | 1 | T+R+Bis | 101 / 92 / 66 / 82 | `BZLVSAD/BZLVDA/BZLVDAS/BZLADS` |
| 10 | 3 | T+R+Bis | 157 / 96 / 122 / 132 | `BZVSAPD/BZSVPD/BZVDP/BZVDAP` |
| 10 | boss | T+R+Bis | 81 / 64 / 71 / 51 | `BZLVSAD/BZLSVAD/BZLSAD/BZALD` |
| 11 | 1 | T+R+Bis | 106 / 94 / 67 / 87 | `BZLVSAD/BZLVDA/BZLVDAS/BZLADS` |
| 11 | 3 | T+R+Bis | 165 / 136 / 98 / 133 | `BZVLAPD/BZVAD/WBZVD/WBZVDAL` |
| 11 | boss | T+R+Bis | 86 / 79 / 59 / 69 | `BZLVSAD/BZLPAD/BZLAPD/BZLVAPD` |
| 12 | 1 | T+R+Bis | 139 / 105 / 97 / 92 | `BZLVSAPD/BZVLAPD/BZLSAPD/BZLSAPD` |
| 12 | 3 | T+R+Bis | 196 / 188 / 144 / 153 | `BZVSAPL/BZVDAPL/BZVPDL/BZVAPDL` |
| 12 | boss | T+R+Bis | 119 / 100 / 80 / 81 | `BZLVSAPD/BZSLAPD/BZLSAPD/BZLAPSD` |
| 13 | 1 | T+R+Bis | 147 / 111 / 90 / 95 | `BZLVSAPD/BZLSAPD/BZVLAPD/BZLSAPD` |
| 13 | 3 | T+R+Bis | 221 / 167 / 153 / 151 | `BZLVSAPD/BZLVAPD/BZVADP/BZVLADS` |
| 13 | boss | T+R+Bis | 126 / 104 / 90 / 84 | `BZLVSAPD/BZSLAPD/BZLSAPD/BZLAPSD` |
| 14 | 1 | T+R+Bis | 148 / 112 / 90 / 96 | `BZLVSAPD/BZLSAPD/BZVLAPD/BZLSAPD` |
| 14 | 3 | T+R+Bis | 222 / 167 / 154 / 152 | `BZLVSAPD/BZLVAPD/BZVADP/BZVLADS` |
| 14 | boss | T+R+Bis | 127 / 104 / 91 / 85 | `BZLVSAPD/BZSLAPD/BZLSAPD/BZLAPSD` |
| 15 | 1 | T+R+Bis | 149 / 113 / 96 / 98 | `BZLVSAPD/BZLSAPD/BZLSAPD/BZVLAPD` |
| 15 | 3 | T+R+Bis | 223 / 168 / 155 / 152 | `BZLVSAPD/BZLVAPD/BZVADP/BZVLADS` |
| 15 | boss | T+R+Bis | 128 / 105 / 92 / 86 | `BZLVSAPD/BZSLAPD/BZLSAPD/BZLAPSD` |
| 16 | 1 | T+R+Bis | 152 / 126 / 104 / 116 | `BZLVSAPD/BZLVSAPD/BZLAPD/WBZLAVD` |
| 16 | 3 | T+R+Bis | 248 / 189 / 170 / 188 | `BZLVSAPD/BZVAPD/BZVALDP/BZVADSP` |
| 16 | boss | T+R+Bis | 131 / 120 / 101 / 90 | `BZLVSAPD/BZLAVPD/SZLAVPD/ZLAPD` |
| 17 | 1 | T+R+Bis | 128 / 105 / 134 / 150 | `BZLVSAD/BZLAD/VBLZAD/VBLZADP` |
| 17 | 3 | T+R+Bis | 263 / 196 / 189 / 182 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 17 | boss | T+R+Bis | 138 / 128 / 109 / 108 | `BZLVSAPD/BZVLAPD/BZVLAPD/BZVADP` |
| 18 | 1 | T+R+Bis | 129 / 106 / 135 / 151 | `BZLVSAD/BZLAD/VBLZAD/VBLZADP` |
| 18 | 3 | T+R+Bis | 264 / 197 / 190 / 183 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 18 | boss | T+R+Bis | 139 / 129 / 110 / 109 | `BZLVSAPD/BZVLAPD/BZVLAPD/BZVADP` |
| 19 | 1 | T+R+Bis | 130 / 107 / 136 / 152 | `BZLVSAD/BZLAD/VBLZAD/VBLZADP` |
| 19 | 3 | T+R+Bis | 265 / 198 / 190 / 183 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 19 | boss | T+R+Bis | 140 / 130 / 111 / 110 | `BZLVSAPD/BZVLAPD/BZVLAPD/BZVADP` |
| 20 | 1 | T+R+Bis | 130 / 108 / 137 / 153 | `BZLVSAD/BZLAD/VBLZAD/VBLZADP` |
| 20 | 3 | T+R+Bis | 266 / 199 / 190 / 183 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 20 | boss | T+R+Bis | 156 / 133 / 106 / 109 | `FBZLVSAPD/FBZLVSAPD/FBZLVAPD/FBZLVAPD` |

## Wszystkie wybory poziomow (srednia z 4 tur)

| Poz | Wariant | Kombinacje |
|---|---|---|
| 3 | 1 | Rytm 7.2, Rytm+Bis 12.0, Tempo 10.3, Tempo+Bis 14.4 |
| 3 | 3 | Rytm 17.7, Rytm+Bis 25.5, Tempo 31.1, Tempo+Bis 38.0 |
| 3 | boss | Rytm 5.6, Rytm+Bis 9.6, Tempo 8.1, Tempo+Bis 11.5 |
| 4 | 1 | Rytm 12.5, Rytm+Bis 17.9, Tempo 13.9, Tempo+Bis 19.6 |
| 4 | 3 | Rytm 23.1, Rytm+Bis 32.2, Tempo 31.9, Tempo+Bis 48.5 |
| 4 | boss | Rytm 10.4, Rytm+Bis 13.5, Tempo 12.6, Tempo+Bis 15.9 |
| 5 | 1 | Rytm 31.6, Rytm+Bis 35.3, Tempo 35.2, Tempo+Bis 43.4 |
| 5 | 3 | Rytm 56.7, Rytm+Bis 68.0, Tempo 64.2, Tempo+Bis 76.3 |
| 5 | boss | Rytm 22.5, Rytm+Bis 30.5, Tempo 28.7, Tempo+Bis 37.0 |
| 6 | 1 | Rytm 32.3, Rytm+Bis 35.5, Tempo 35.7, Tempo+Bis 45.0 |
| 6 | 3 | Rytm 56.8, Rytm+Bis 68.3, Tempo 64.6, Tempo+Bis 76.9 |
| 6 | boss | Rytm 23.0, Rytm+Bis 31.2, Tempo 29.5, Tempo+Bis 37.5 |
| 7 | 1 | Rytm 38.8, Rytm+Bis 40.4, Tempo 40.1, Tempo+Bis 51.8 |
| 7 | 3 | Rytm 56.1, Rytm+Bis 73.1, Tempo 67.9, Tempo+Bis 84.1 |
| 7 | boss | Rytm 29.0, Rytm+Bis 36.9, Tempo 34.5, Tempo+Bis 41.1 |
| 8 | 1 | Rytm 44.5, Rytm+Bis 52.2, Tempo 53.8, Tempo+Bis 59.7 |
| 8 | 3 | Rytm 74.9, Rytm+Bis 90.8, Tempo 86.7, Tempo+Bis 94.7 |
| 8 | boss | Rytm 37.8, Rytm+Bis 43.6, Tempo 40.9, Tempo+Bis 47.8 |
| 9 | 1 | T+R 58.9, T+R+Bis 78.3 |
| 9 | 3 | T+R 105.5, T+R+Bis 120.8 |
| 9 | boss | T+R 54.7, T+R+Bis 70.0 |
| 10 | 1 | T+R 67.3, T+R+Bis 85.2 |
| 10 | 3 | T+R 109.8, T+R+Bis 126.9 |
| 10 | boss | T+R 55.9, T+R+Bis 66.9 |
| 11 | 1 | T+R 72.5, T+R+Bis 88.6 |
| 11 | 3 | T+R 112.4, T+R+Bis 133.1 |
| 11 | boss | T+R 58.2, T+R+Bis 73.1 |
| 12 | 1 | T+R 97.6, T+R+Bis 108.3 |
| 12 | 3 | T+R 143.8, T+R+Bis 170.3 |
| 12 | boss | T+R 85.6, T+R+Bis 94.9 |

## Roznice wzgledem dawnego modelu v6 (usuniety 2026-12-10)
Dawny `tools/balance_v6.py` (osobny model w Pythonie) dawal na poz. 5 i 9 wyraznie mniej (porownanie z przebiegu 2026-12-10, w historii Git). Glowne przyczyny:
- **Pula Trikow:** v6 liczyl 2/4/6/8 + (Zr+Cha)/4, czyli 5 na poz. 5 i 8 na poz. 9; kod (`TRICKS_PER_LEVEL` + progi `TRICKS_POOL_THRESHOLD_*`) daje 7 i 11. Ok. +3...+7 obrazen na ture z Szybkimi sztuczkami.
- **Zaklecie broni w obrazeniach:** w kodzie `MainRangedWeapon` = kosc luku + Zr + zaklecie (+1/+2/+3 na poz. 5/9/12); v6 dodawal zaklecie tylko do trafienia. Ok. +1,5...+5 obrazen na ture.
- **Salwa i wzory obrazen:** `DMG_VOLLEY_FIRST` = obrazenia broni na 1. strzale w kazdy cel (v6: 1k4); `DMG_AIMED_*`, `DMG_SPLIT*`, `DMG_PIERCING` i Prestiz v6 liczyl starszymi wzorami. W 3 celach najwieksza czesc roznicy.
- **Polityka:** v6 zachlanny, v7 przeszukuje plany 4 rund. Nierozstrzygniete: Rytm bez Tempa na poz. 5 (+23% po wyrownaniu puli i zaklecia).
