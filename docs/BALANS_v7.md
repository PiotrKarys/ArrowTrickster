# Balans v7: obrazenia Arrow Trickster liczone na prawdziwym kodzie moda

Wygenerowano: 2026-12-11, czas obliczen 262 s, polecenie: `python -P tools/balance_v7.py --md --n 100 --k 3 --restarts 2 --nval 60 --seed 1`.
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
| 3 | 14.5 | 16.4 | Tempo+Bis | 145% | 145% | 116% | 83% | 130% | 135% |
| 4 | 19.6 | 31.5 | Tempo+Bis | 91% | 109% | 99% | 70% | 68% | 153% |
| 5 | 44.2 | 54.1 | Tempo+Bis | 115% | 143% | 126% | 81% | 92% | 140% |
| 6 | 45.4 | 54.8 | Tempo+Bis | 118% | 141% | 114% | 73% | 94% | 144% |
| 7 | 52.5 | 60.5 | Tempo+Bis | 137% | 163% | 132% | 84% | 109% | 148% |
| 8 | 59.4 | 67.5 | Tempo+Bis | 114% | 153% | 133% | 84% | 106% | 158% |
| 9 | 79.0 | 109.1 | T+R+Bis | 141% | 180% | 156% | 99% | 133% | 180% |
| 10 | 87.0 | 100.5 | T+R+Bis | 137% | 168% | 170% | 108% | 146% | 199% |
| 11 | 90.3 | 105.9 | T+R+Bis | 143% | 174% | 130% | 80% | 142% | 126% |
| 12 | 107.0 | 112.2 | T+R+Bis | 159% | 178% | 147% | 90% | 159% | 145% |
| 13 | 115.1 | 148.7 | T+R+Bis | 171% | 182% | 148% | 91% | 171% | 142% |
| 14 | 116.0 | 149.7 | T+R+Bis | 154% | 168% | 149% | 92% | 172% | 143% |
| 15 | 116.8 | 150.6 | T+R+Bis | 155% | 170% | 150% | 92% | 173% | 134% |
| 16 | 132.7 | 154.3 | T+R+Bis | 176% | 193% | 171% | 105% | 197% | 152% |
| 17 | 137.5 | 161.2 | T+R+Bis | 182% | 191% | 143% | 93% | 193% | 147% |
| 18 | 138.3 | 162.2 | T+R+Bis | 183% | 192% | 144% | 93% | 194% | 147% |
| 19 | 139.1 | 163.2 | T+R+Bis | 143% | 146% | 145% | 94% | 195% | 139% |
| 20 | 138.0 | 164.1 | T+R+Bis | 141% | 144% | 113% | 72% | 193% | 138% |

### Wariant: 3 cele (skupione, bez zabojstw)

| Poz | AT sr. z 4 tur | AT 1. tura | Wybor poziomow | % Throwzerker | % Gloom | % Wojownik | % Woj+Haste | % Mnich | % Nightbringer |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 6.3 | 5.8 | - | 111% | 93% | 81% | 49% | 86% | 136% |
| 2 | 17.7 | 27.5 | - | 310% | 225% | 194% | 125% | 159% | 379% |
| 3 | 38.0 | 34.8 | Tempo+Bis | 381% | 382% | 305% | 217% | 343% | 354% |
| 4 | 48.5 | 41.8 | Tempo+Bis | 225% | 269% | 246% | 172% | 169% | 379% |
| 5 | 78.2 | 80.2 | Tempo+Bis | 204% | 254% | 223% | 143% | 162% | 248% |
| 6 | 80.4 | 78.7 | Tempo+Bis | 209% | 250% | 202% | 129% | 167% | 255% |
| 7 | 86.3 | 86.1 | Tempo+Bis | 225% | 268% | 217% | 138% | 179% | 243% |
| 8 | 99.1 | 128.6 | Tempo+Bis | 189% | 255% | 222% | 141% | 178% | 263% |
| 9 | 123.6 | 155.4 | T+R+Bis | 221% | 282% | 245% | 155% | 207% | 282% |
| 10 | 129.1 | 160.0 | T+R+Bis | 204% | 249% | 252% | 161% | 217% | 295% |
| 11 | 130.4 | 165.1 | T+R+Bis | 206% | 252% | 188% | 115% | 205% | 182% |
| 12 | 175.1 | 181.4 | T+R+Bis | 260% | 292% | 241% | 148% | 260% | 237% |
| 13 | 180.6 | 206.1 | T+R+Bis | 268% | 285% | 232% | 143% | 268% | 223% |
| 14 | 181.0 | 207.1 | T+R+Bis | 240% | 263% | 233% | 143% | 269% | 224% |
| 15 | 181.5 | 208.0 | T+R+Bis | 241% | 263% | 233% | 143% | 269% | 208% |
| 16 | 203.6 | 252.8 | T+R+Bis | 270% | 296% | 262% | 161% | 302% | 234% |
| 17 | 214.2 | 264.8 | T+R+Bis | 284% | 297% | 223% | 145% | 300% | 228% |
| 18 | 214.8 | 265.8 | T+R+Bis | 285% | 298% | 224% | 145% | 301% | 229% |
| 19 | 215.4 | 266.8 | T+R+Bis | 221% | 225% | 224% | 145% | 302% | 215% |
| 20 | 219.4 | 264.5 | T+R+Bis | 225% | 230% | 180% | 115% | 307% | 219% |

### Wariant: boss (KP +3, rzut obronny +3)

| Poz | AT sr. z 4 tur | AT 1. tura | Wybor poziomow | % Throwzerker | % Gloom | % Wojownik | % Woj+Haste | % Mnich | % Nightbringer |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 5.3 | 4.5 | - | 119% | 99% | 83% | 51% | 92% | 145% |
| 2 | 5.6 | 6.4 | - | 127% | 88% | 76% | 49% | 65% | 154% |
| 3 | 11.6 | 12.7 | Tempo+Bis | 149% | 144% | 115% | 82% | 134% | 124% |
| 4 | 15.9 | 24.2 | Tempo+Bis | 88% | 125% | 114% | 80% | 66% | 141% |
| 5 | 37.5 | 44.5 | Tempo+Bis | 116% | 166% | 146% | 94% | 92% | 132% |
| 6 | 38.0 | 45.1 | Tempo+Bis | 117% | 161% | 127% | 81% | 93% | 133% |
| 7 | 41.7 | 50.6 | Tempo+Bis | 129% | 177% | 139% | 89% | 102% | 130% |
| 8 | 56.7 | 71.0 | Tempo+Bis | 128% | 191% | 164% | 104% | 107% | 164% |
| 9 | 70.0 | 96.0 | T+R+Bis | 140% | 203% | 176% | 112% | 117% | 171% |
| 10 | 72.1 | 98.3 | T+R+Bis | 127% | 175% | 179% | 114% | 121% | 88% |
| 11 | 75.8 | 103.3 | T+R+Bis | 134% | 184% | 139% | 85% | 119% | 56% |
| 12 | 96.8 | 120.6 | T+R+Bis | 160% | 199% | 169% | 104% | 144% | 70% |
| 13 | 103.9 | 128.3 | T+R+Bis | 163% | 197% | 167% | 102% | 154% | 68% |
| 14 | 104.8 | 129.2 | T+R+Bis | 139% | 180% | 168% | 103% | 156% | 68% |
| 15 | 105.8 | 130.2 | T+R+Bis | 140% | 181% | 169% | 104% | 157% | 64% |
| 16 | 115.5 | 132.8 | T+R+Bis | 153% | 198% | 185% | 114% | 171% | 70% |
| 17 | 120.3 | 112.4 | T+R+Bis | 160% | 194% | 154% | 100% | 169% | 66% |
| 18 | 119.4 | 140.7 | T+R+Bis | 158% | 193% | 153% | 99% | 167% | 66% |
| 19 | 120.3 | 141.7 | T+R+Bis | 123% | 146% | 154% | 100% | 169% | 62% |
| 20 | 126.3 | 140.3 | T+R+Bis | 129% | 154% | 127% | 81% | 177% | 65% |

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
| 4 | boss | Tempo+Bis | 24 / 13 / 13 / 14 | `WBVSL/BVSL/BSL/BSL` |
| 5 | 1 | Tempo+Bis | 54 / 36 / 35 / 51 | `BZVLSA/BZLSA/BLZA/BLZAV` |
| 5 | 3 | Tempo+Bis | 80 / 81 / 74 / 78 | `BZVAS/BZAVS/BZLVS/WBZAVS` |
| 5 | boss | Tempo+Bis | 44 / 32 / 37 / 37 | `BZVLSA/BZLSA/VBZLAS/WBZLAS` |
| 6 | 1 | Tempo+Bis | 55 / 37 / 44 / 46 | `BZVLSA/BZLSA/VBZLAS/BZLAS` |
| 6 | 3 | Tempo+Bis | 79 / 79 / 81 / 83 | `BZVSA/BZVAL/BZAVL/WBZVAL` |
| 6 | boss | Tempo+Bis | 45 / 32 / 37 / 37 | `BZVLSA/BZLSA/VBZLAS/WBZLAS` |
| 7 | 1 | Tempo+Bis | 60 / 45 / 43 / 62 | `BZVLSA/BZLA/BLZA/BLZAV` |
| 7 | 3 | Tempo+Bis | 86 / 89 / 85 / 85 | `BZVAS/BZAVS/BZAVS/WBZVAS` |
| 7 | boss | Tempo+Bis | 51 / 34 / 40 / 42 | `BZVLSA/BZLSA/VBZLAS/WBZLAS` |
| 8 | 1 | Tempo+Bis | 68 / 50 / 47 / 73 | `BZVLSA/BZLA/BLAZ/PBLAZS` |
| 8 | 3 | Tempo+Bis | 129 / 104 / 80 / 84 | `BZVASP/WBZVASP/WBZVALP/BZVALP` |
| 8 | boss | Tempo+Bis | 71 / 54 / 46 / 55 | `BZVSLAP/BZLAP/BZALVP/BZALPS` |
| 9 | 1 | T+R+Bis | 109 / 80 / 71 / 56 | `BZVLSAP/BZLSAP/WBZLAP/BZLAP` |
| 9 | 3 | T+R+Bis | 155 / 106 / 113 / 120 | `BZVSPA/BZSVPLA/BZVPA/BZVPA` |
| 9 | boss | T+R+Bis | 96 / 61 / 64 / 59 | `BZVLSAP/BZVLAP/BZAVLP/WBZALP` |
| 10 | 1 | T+R+Bis | 101 / 95 / 61 / 92 | `BZLVSAD/BZLVDA/BZLVDAS/BZLDAS` |
| 10 | 3 | T+R+Bis | 160 / 100 / 116 / 141 | `BZVSPDA/BZSVPDA/BZVPDA/BZVLDSA` |
| 10 | boss | T+R+Bis | 98 / 66 / 57 / 67 | `BZLVSAPD/BZSLAPD/BZALPD/BZVLAPD` |
| 11 | 1 | T+R+Bis | 106 / 97 / 62 / 96 | `BZLVSAD/BZLVDA/BZLVDAS/BZLDAS` |
| 11 | 3 | T+R+Bis | 165 / 100 / 116 / 140 | `BZVSPDA/BZSVPDA/BZVPDA/BZVDAP` |
| 11 | boss | T+R+Bis | 103 / 69 / 61 / 70 | `BZLVSAPD/BZSLAPD/BZALPD/BZVLAPD` |
| 12 | 1 | T+R+Bis | 112 / 86 / 111 / 118 | `BZLVSAD/BZLAD/BLVZAD/WBLVZAD` |
| 12 | 3 | T+R+Bis | 181 / 166 / 149 / 204 | `BZLVAPD/BZVPD/BZPVD/BZPVADL` |
| 12 | boss | T+R+Bis | 121 / 99 / 87 / 80 | `BZLVSAPD/BZLSAPD/BZLSAPD/BZLAPD` |
| 13 | 1 | T+R+Bis | 149 / 113 / 96 / 102 | `BZLVSAPD/BZLSAPD/BZVLAPD/BZLAPDS` |
| 13 | 3 | T+R+Bis | 206 / 202 / 141 / 173 | `BZVSPAL/BZVPDAL/BZVSDAL/BZVDAL` |
| 13 | boss | T+R+Bis | 128 / 106 / 94 / 88 | `BZLVSAPD/BZSLAPD/BZSLAVD/BZSALVD` |
| 14 | 1 | T+R+Bis | 150 / 114 / 97 / 103 | `BZLVSAPD/BZLSAPD/BZVLAPD/BZLAPDS` |
| 14 | 3 | T+R+Bis | 207 / 202 / 141 / 174 | `BZVSPAL/BZVPDAL/BZVSDAL/BZVDAL` |
| 14 | boss | T+R+Bis | 129 / 107 / 95 / 89 | `BZLVSAPD/BZSLAPD/BZSLAVD/BZSALVD` |
| 15 | 1 | T+R+Bis | 151 / 115 / 97 / 104 | `BZLVSAPD/BZLSAPD/BZVLAPD/BZLAPDS` |
| 15 | 3 | T+R+Bis | 208 / 203 / 141 / 174 | `BZVSPAL/BZVPDAL/BZVSDAL/BZVDAL` |
| 15 | boss | T+R+Bis | 130 / 108 / 96 / 90 | `BZLVSAPD/BZSLAPD/BZSLAVD/BZSALVD` |
| 16 | 1 | T+R+Bis | 154 / 157 / 104 / 115 | `BZLVSAPD/BZLVADP/BZAVDP/BZLVDAP` |
| 16 | 3 | T+R+Bis | 253 / 193 / 178 / 191 | `BZLVSAPD/BZVAPD/BZVALDP/BZVADSP` |
| 16 | boss | T+R+Bis | 133 / 128 / 105 / 97 | `BZLVSAPD/BZVLAPD/BZVALPD/SZVALPD` |
| 17 | 1 | T+R+Bis | 161 / 162 / 121 / 105 | `BZLVSAPD/BZLVADP/BZLVDAP/BZVDAP` |
| 17 | 3 | T+R+Bis | 265 / 200 / 195 / 197 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 17 | boss | T+R+Bis | 112 / 87 / 123 / 159 | `BZLVSAD/BZLAD/VBLZAD/VPSLZAD` |
| 18 | 1 | T+R+Bis | 162 / 163 / 109 / 119 | `BZLVSAPD/BZLVADP/BZAVDP/BZLVDAP` |
| 18 | 3 | T+R+Bis | 266 / 200 / 195 / 198 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 18 | boss | T+R+Bis | 141 / 133 / 105 / 100 | `BZLVSAPD/BZVLAPD/BZVSAPD/BZVAPDL` |
| 19 | 1 | T+R+Bis | 163 / 164 / 110 / 119 | `BZLVSAPD/BZLVADP/BZAVDP/BZLVDAP` |
| 19 | 3 | T+R+Bis | 267 / 201 / 196 / 198 | `BZLVSAPD/BZVAPD/BZVPDA/BZPVDA` |
| 19 | boss | T+R+Bis | 142 / 134 / 106 / 100 | `BZLVSAPD/BZVLAPD/BZVSAPD/BZVAPDL` |
| 20 | 1 | T+R+Bis | 164 / 165 / 111 / 112 | `BZLVSAPD/BZLVADP/BZAVDP/LBAZVDP` |
| 20 | 3 | T+R+Bis | 265 / 220 / 183 / 211 | `FBZLVSAPD/FZVSAPD/FZVLAD/FZVADL` |
| 20 | boss | T+R+Bis | 140 / 143 / 110 / 112 | `FBZLVSAPD/FBZLVAPD/FBZLAPD/VBZLAPD` |

## Wszystkie wybory poziomow (srednia z 4 tur)

| Poz | Wariant | Kombinacje |
|---|---|---|
| 3 | 1 | Rytm 7.2, Rytm+Bis 11.9, Tempo 10.3, Tempo+Bis 14.5 |
| 3 | 3 | Rytm 17.7, Rytm+Bis 25.5, Tempo 31.1, Tempo+Bis 38.0 |
| 3 | boss | Rytm 5.6, Rytm+Bis 9.6, Tempo 8.1, Tempo+Bis 11.6 |
| 4 | 1 | Rytm 12.5, Rytm+Bis 17.9, Tempo 13.9, Tempo+Bis 19.6 |
| 4 | 3 | Rytm 23.1, Rytm+Bis 32.2, Tempo 31.9, Tempo+Bis 48.5 |
| 4 | boss | Rytm 10.4, Rytm+Bis 13.6, Tempo 12.6, Tempo+Bis 15.9 |
| 5 | 1 | Rytm 32.2, Rytm+Bis 35.4, Tempo 35.2, Tempo+Bis 44.2 |
| 5 | 3 | Rytm 56.7, Rytm+Bis 68.7, Tempo 64.2, Tempo+Bis 78.2 |
| 5 | boss | Rytm 25.1, Rytm+Bis 31.8, Tempo 29.5, Tempo+Bis 37.5 |
| 6 | 1 | Rytm 32.7, Rytm+Bis 35.7, Tempo 34.7, Tempo+Bis 45.4 |
| 6 | 3 | Rytm 56.8, Rytm+Bis 69.0, Tempo 64.6, Tempo+Bis 80.4 |
| 6 | boss | Rytm 26.5, Rytm+Bis 32.5, Tempo 30.2, Tempo+Bis 38.0 |
| 7 | 1 | Rytm 38.7, Rytm+Bis 41.2, Tempo 43.7, Tempo+Bis 52.5 |
| 7 | 3 | Rytm 56.4, Rytm+Bis 71.4, Tempo 67.9, Tempo+Bis 86.3 |
| 7 | boss | Rytm 31.0, Rytm+Bis 38.4, Tempo 37.7, Tempo+Bis 41.7 |
| 8 | 1 | Rytm 48.7, Rytm+Bis 52.6, Tempo 51.6, Tempo+Bis 59.4 |
| 8 | 3 | Rytm 78.0, Rytm+Bis 95.8, Tempo 89.9, Tempo+Bis 99.1 |
| 8 | boss | Rytm 38.8, Rytm+Bis 45.9, Tempo 44.4, Tempo+Bis 56.7 |

## Roznice wzgledem dawnego modelu v6 (usuniety 2026-12-10)
Dawny `tools/balance_v6.py` (osobny model w Pythonie) dawal na poz. 5 i 9 wyraznie mniej (porownanie z przebiegu 2026-12-10, w historii Git). Glowne przyczyny:
- **Pula Trikow:** v6 liczyl 2/4/6/8 + (Zr+Cha)/4, czyli 5 na poz. 5 i 8 na poz. 9; kod (`TRICKS_PER_LEVEL` + progi `TRICKS_POOL_THRESHOLD_*`) daje 7 i 11. Ok. +3...+7 obrazen na ture z Szybkimi sztuczkami.
- **Zaklecie broni w obrazeniach:** w kodzie `MainRangedWeapon` = kosc luku + Zr + zaklecie (+1/+2/+3 na poz. 5/9/12); v6 dodawal zaklecie tylko do trafienia. Ok. +1,5...+5 obrazen na ture.
- **Salwa i wzory obrazen:** `DMG_VOLLEY_FIRST` = obrazenia broni na 1. strzale w kazdy cel (v6: 1k4); `DMG_AIMED_*`, `DMG_SPLIT*`, `DMG_PIERCING` i Prestiz v6 liczyl starszymi wzorami. W 3 celach najwieksza czesc roznicy.
- **Polityka:** v6 zachlanny, v7 przeszukuje plany 4 rund. Nierozstrzygniete: Rytm bez Tempa na poz. 5 (+23% po wyrownaniu puli i zaklecia).
