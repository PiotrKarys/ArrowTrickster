# Animacje i efekty z vanilli: propozycje do akceptacji (2026-12-03)

**Stan 2026-12-04: autor wybrał wszystkie A; wdrożone** (poza efektem na wariant Salwy). Szczegóły: `decyzje_i_zmiany.md`, „obszar 6”.

Na razie bez kodu. Autor wybiera dla każdego skilla: **A**, **B** albo **zostaw**.
Dziś każdy skill ma animację 1:1 ze starej klasy, więc kilka wygląda tak samo (Lacerating = Rozszczepiony = zwykły strzał, Szybka ręka = Ukłon = Wielki finał = Zryw).

Przenosimy pola `SpellAnimation`, `PrepareEffect`, `CastEffect`, `Trajectories` (wygląd strzały w locie), a przy strefach też `HitEffect`. Mechaniki, kosztu ani opisu to nie zmienia.
Źródło: `UnpackedData` (Shared / Gustav / **GustavX** = zawartość patcha 8, m.in. Łucznik Arkaniczny wojownika: osobna animacja `96760664` i własny efekt każdej strzały).

| Skill | Teraz (wzorzec) | **A (polecam)** | B |
|---|---|---|---|
| **Lacerating** (rana, 6 wariantów) | Przebijający strzał BM (`Projectile_PiercingShot`), te same efekty dla wszystkich wariantów | **Inny efekt na wariant, ta sama animacja łuku:** Krwawienie → `Projectile_HamstringShot`; Trucizna → `Projectile_ArcaneShot_GraspingArrow` (zielone ciernie, w D&D zadaje obrażenia od trucizny); Podpalenie → `Projectile_ArrowOfFire` (strzała ognia); Klątwa → `Projectile_ArcaneShot_EnfeeblingArrow` (osłabienie, nekrotyczna); Spowolnienie → `Projectile_EnsnaringStrike` (pnącza); Odsłonięcie → `Projectile_ArcaneShot_SeekingArrow` (strzała namierzająca) | Wszystkie warianty na animacji Łucznika Arkanicznego (`Projectile_ArcaneShot_*`, 6 strzał po kolei) |
| **Salwa** (Krwawa mgła, Zgnilizna, Zgubny żar) | `Target_Volley` | **zostaw** (to jest vanilla Salwa) + inny `TargetEffect` dla wariantu: Zgnilizna = efekt trującej chmury, Zgubny żar = ogień (do dobrania po akceptacji kierunku) | `Projectile_HailOfThorns` (Grad cierni) jako animacja strzału |
| **Krok w mroku** | Mglisty krok (`dd86aa43`) + efekt Shadow Walk | **`Target_ShadowStep`** (Krok cienia mnicha: wejście w cień i wyjście z cienia) | zostaw |
| **Szybka ręka** (zwrot trików) | Zryw (`Shout_ActionSurge`) | **`Shout_SongOfRest`** (gest barda, motyw występu) | `Shout_Bladesong` (GustavX, efektowny gest bronią) |
| **Ukłon** | Zryw | **`Target_Countercharm`** (poza występu barda; ta sama animacja co Ukrycie, więc do obejrzenia) | zostaw |
| **Wymierzony** | Atak z zaskoczenia (`a0be34b6`, mocne naciągnięcie) | **zostaw** (pasuje do celowania) | `Projectile_ArcaneShot_SeekingArrow` (jeśli Odsłonięcie jej nie dostanie) |
| **Rozszczepiony** (łańcuch) | jak Lacerating | **`Projectile_ArcaneShot_BurstingArrow`** (strzała rozrywająca się) | `Projectile_LightningArrow` (wizualnie łańcuch, ale sugeruje błyskawicę) |
| **Przebijający** (linia) | animacja `3ff87abf` + efekt moda | **`Zone_ArcaneShot_PiercingArrow`** (vanilla Przebijająca strzała Łucznika Arkanicznego, też strefa w linii, z `HitEffect`) | zostaw |
| **Detonator** (teleport + cios) | Mglisty krok + Shadow Walk | **`Target_ShadowStrike_Instant`** (uderzenie z cienia) dla `AT_Detonator_Strike`, skok bez zmian | zostaw |
| **Zniknięcie** (`AT_Vanish_Step`) | Mglisty krok | **`Shout_HideInPlainSight`** (Ukrycie na widoku) | `Shout_Hide` |
| **Wielki finał** | Zryw | **`Shout_Bladesong`** (GustavX) | `Target_BardicInspiration` (animacja barda) |
| **Strzał wartownika** (reakcja) | efekty Ominous Bite (GustavX), dziwnie pasują do strzału | **`Projectile_DreadAmbusher`** (strzał Mrocznego łowcy: efekty rzucania i strzały) | zostaw |

## Ryzyka
- **GustavX = patch 8.** Gra autora go ma (dane w UnpackedData). Bez patcha 8 animacje się nie zagrają (bez crasha).
- **Animacja typu Target na spellu Shout** (Kontrurok, Pieśń barda) zwykle działa, ale do sprawdzenia w grze. Wynik: albo dobra poza, albo poza w miejscu.
- Każdy wybór sprawdzam przed kodem w pliku i linii vanilli (checklista pkt 6). Po zmianie: `check_mod` (pola *Effect: istniejące UUID), build, obejrzenie w grze.
