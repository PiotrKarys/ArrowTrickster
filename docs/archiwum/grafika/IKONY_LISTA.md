# Lista ikon Arrow Trickster (stan: build z 2026-11-30)

Źródło: `tools/at_registry.json` + `Stats/Generated/Data/*.txt`. Aktualne ikony skilli to placeholdery (nie mają alpha, za dużo detali). Docelowo: styl jak najbliżej vanilli (proste, czytelne w małym rozmiarze, przezroczyste tło).

## Specyfikacja
- Plik: `art/icons/<MapKey>.png`, kwadrat, min. 1024 px, **z kanałem alpha** (przezroczyste tło).
- Nazwa = MapKey z tabel poniżej (`AT_Icon_<Nazwa>`), wpis `data "Icon" "<MapKey>"` w stacie robi implementacja (osobny krok).
- Rangi II/III, warianty i statusy-lustra dziedziczą ikonę przez `using`: robimy jedną ikonę na pomysł.
- Ikony statusów i pasywek są małe: jeden prosty symbol, bez drobnych detali.

## Prompt bazowy (wklejaj przed motywem)
```
Game icon for a fantasy RPG ability, in the style of Baldur's Gate 3 spell icons:
single bold central symbol, simple readable silhouette, painterly but clean shapes,
limited palette with one accent color, soft rim light, NO text, NO border, NO frame,
transparent background (alpha), centered, square 1024x1024, readable at 64x64.
Theme: archer / trickster / stage-performer. Motif:
```

## Gotowe (nie ruszać na razie)
Lacerating, Lacerating_Bleed/Poison/Burn/Bane/Slow/Expose, Moc, Tempo, Tricks (zasób).
Uwaga: wg autora są tymczasowe (bez alpha, za szczegółowe), do przerobienia w późniejszym etapie.

## A. Skille z paska (15)

| Status | MapKey | Co | Motyw do promptu | Dziedziczą / reużywają |
|---|---|---|---|---|
| ☐ | `AT_Icon_Volley` | Volley (kontener) | fan of several arrows launched at once | II/III, `Volley_I` |
| ☐ | `AT_Icon_Volley_BloodMist` | Volley: Mgła krwi | arrow volley with a red mist cloud | II/III |
| ☐ | `AT_Icon_Volley_Rot` | Volley: Zgnilizna | arrow volley with green rotting spores | II/III |
| ☐ | `AT_Icon_Volley_EmbersBane` | Volley III: Żar | arrow volley with glowing embers and a dark curse mark | (dziś pożycza Lacerating_Burn) |
| ☐ | `AT_Icon_Sleight` | Szybka ręka | hand flicking a card or coin, motion blur | II/III, `Sleight_I`, status `SLEIGHT_CHEER` |
| ☐ | `AT_Icon_Echo` | Echo | arrow with a fading ghost copy trailing behind | II/III, `Echo_I`, `Echo_Return` I–III, `Echo_Burst`, status `ECHO_MARK` |
| ☐ | `AT_Icon_Aimed` | Aimed | arrow nocked, crosshair ring around a target | II/III, `Aimed_I`, statusy `AIMED_ROOTED/SLOWED` |
| ☐ | `AT_Icon_Split` | Splitting Shot | one arrow splitting into several that ricochet | `Split_I`, status `SPLIT_DMG` |
| ☐ | `AT_Icon_UmbralStep` | Umbral Step | footprint dissolving into shadow smoke | II/III, `UmbralStep_I`, status `STEP_USED_*` |
| ☐ | `AT_Icon_Teleporting` | Teleporting | arrow leaving a portal ring, short blink trail | |
| ☐ | `AT_Icon_Piercing` | Piercing | long arrow pinning a figure to the ground | II/III, `PiercingRank_II`, status `PIERCE_PINNED` |
| ☐ | `AT_Icon_Detonator` | Detonator | arrow with a glowing bomb tip, spark fuse | `Detonator_Strike`, `DetonatorRank_II/III`, statusy `DETONABLE`, `DETO_DMG_*` |
| ☐ | `AT_Icon_Sentinel` | Strażnik | watchful eye over a drawn bow, reaction stance | `Sentinel_Shot`, `Interrupt_Sentinel`, `Sentinel_I`, `SentinelRank_II/III`, statusy `SENTINEL_STANCE/NEXT_*` |
| ☐ | `AT_Icon_Vanish` | Znikający łucznik | archer silhouette fading to transparent | `Vanish_Step`, `Interrupt_Vanish`, `VanishingArcher`, status `AT_VANISHED` |
| ☐ | `AT_Icon_GrandFinale` | Wielki finał (poz. 20) | burst of fireworks around a bow, curtain call | status `GRAND_FINALE` |

## B. Pasywki bez skilla (17)

| Status | MapKey | Co | Motyw do promptu | Dziedziczą / reużywają |
|---|---|---|---|---|
| ☐ | `AT_Icon_ShieldOfTricks` | Tarcza sztuczek | translucent shield made of floating playing cards | statusy `SHIELD_MARK`, `SHIELD_TEMPHP` |
| ☐ | `AT_Icon_QuickTricks` | Szybkie sztuczki | lightning bolt through a card or hourglass | statusy `QUICK_USED`, `QUICK_COST_0/1/2/4/8` |
| ☐ | `AT_Icon_Momentum` | Rozpęd (poz. 16) | arrow with speed lines, rising momentum | |
| ☐ | `AT_Icon_LastTrick` | Ostatni trik (poz. 17) | single last card glowing on the table | status `LAST_TRICK` |
| ☐ | `AT_Icon_Showman` | Showman | theatre mask or top hat with a spotlight | statusy `SHOW_1–4`, `SHOW_FINALE`, `SHOW_ALLY` |
| ☐ | `AT_Icon_GrandShow` | Wielki pokaz (poz. 18) | grand stage curtain with a spotlight cone | |
| ☐ | `AT_Icon_Ace` | Ace | ace of spades card pierced by an arrow | status `ACE_MARK` |
| ☐ | `AT_Icon_Ladder` | Drabinka | ascending staircase of arrows or cards | statusy `LADDER_ACTION/BONUS/TRICK` |
| ☐ | `AT_Icon_Flow` | Przepływ (poz. 14) | flowing ribbon looping around an arrow | (dziś pożycza `AT_Icon_Tempo`) |
| ☐ | `AT_Icon_LongShow` | Długi pokaz (poz. 15) | hourglass with a stage spotlight | |
| ☐ | `AT_Icon_ShadowArcher` | Łucznik cienia | hooded archer eye glowing in darkness | status `IN_SHADOW` |
| ☐ | `AT_Icon_Evasion` | Unik | figure sidestepping with a motion arc | |
| ☐ | `AT_Icon_FabledHuntress` | Legendarna łowczyni | bow with a crown or a star, critical mark | |
| ☐ | `AT_Icon_ExtraAction` | Dodatkowa akcja (poz. 10) | glowing plus sign with a circular arrow | `ExtraAction_20` |
| ☐ | `AT_Icon_Ranks_II` | Ranga II skilli | roman numeral II ornament, bronze | |
| ☐ | `AT_Icon_Ranks_III` | Ranga III skilli | roman numeral III ornament, silver | |
| ☐ | `AT_Icon_TricksShortRest` | Odnowa Tricków (krótki odpoczynek) | campfire with a card fan | |

Razem: 32 nowe ikony (+10 gotowych do przerobienia później).

## Opcjonalne i do sprawdzenia
- **Osobne zamiast dziedziczenia (opcjonalnie):** `Echo_Return` / `Echo_Burst`, status `SENTINEL_SPENT`.
- **`AT_TricksPool`:** pasywka ma nazwę, ale brak ikony w statach. Do sprawdzenia, czy jest widoczna; jeśli tak, dochodzi 33. ikona.
- **Klasa:** `ClassDescriptions.lsx` nie ma ikony klasy. Jeśli chcemy ikonę na ekranie tworzenia postaci, to osobny zestaw wymiarów.
- **Debug:** `AT_Debug_*` na `Action_Dash`, do usunięcia przed wydaniem, bez ikon.
- **Bez ikon:** ukryte statusy techniczne (`DROLL`, `DREQ`, `SPLIT_EV`, `QUICK_SHADOW`, `TEMPO_ATTACKED` itd.) i pasywki `*_Track`.

## Do gamedevu
Jedna ikona na pomysł (reużycie przez `using`) to data-driven: zmiana jednego PNG aktualizuje skill, jego rangi, pasywkę i status. Po wygenerowaniu: wpisy `data "Icon"` w statach zmienia implementacja (Sonnet), potem `check_mod` + `build.ps1`.
