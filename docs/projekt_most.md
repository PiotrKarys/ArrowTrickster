# Build 0: most plikowy agent ↔ gra (projekt zaakceptowany przez autora 2026-11-29, zbudowany)

**Przepływ:** agent zapisuje `AT_Cmd.json` (`{id, cmd, args}`, zapis atomowy: plik tymczasowy + `os.replace`) → mod (most włączony) co 1 s czyta plik → nowe `id` z białej listy = wykonanie raz → `AT_CmdResult.json` (`id, cmd, args, status ok|blad|odrzucona, t_start, t_end, wyjscie` = linie `[AT]` z czasu komendy, `pliki` = logi, które ta komenda pisze). Folder: `Script Extender\` (ten sam co `AT_TestReport.json`).

**Mod (Lua):**
- `Mechanics/Bridge.lua` (`-- OWNS: Bridge`): biała lista, sprawdzanie `id`, wykonanie, wynik. Zero `load`/`loadstring`/`dofile`, a komendy tylko z tabeli.
- `Core/Events.lua`: rejestr komend (`Events.Command` zapamiętuje funkcję, most woła ją bez konsoli) i `Events.Every(ms, fn)` (cykliczny timer: łańcuch `Ext.Timer.WaitFor`, jak [M] `Tests/Watch.lua:80`). Timer działa tylko przy włączonym moście.
- `Core/Log.lua`: `Log.Mark()` / `Log.Since(mark)` (wycinek bufora linii jako wyjście komendy).
- **Włączanie:** tylko ręcznie `!at_bridge on|off|status` w konsoli. Stan w ModVars `AT_State` (`AT_Bridge_on`). Domyślnie wyłączony, a inny save = wyłączony.
- **Bramka:** po `LevelGameplayStarted` i gdy `U.Host()` zwraca postać.
- **Powtórki:** wykonane `id` w `AT_CmdDone.json` (plik, nie save, bo starszy save nie zna nowszych `id`; ostatnie **500** `id`, reszta przycinana, decyzja autora) + ostatnie `id` w ModVars. To samo `id` = `odrzucona`.
- **Biała lista** (komendy, które dziś istnieją): `at_test`, `at_sync` (bez `apply`), `at_tempo`, `at_split`, `at_shield`, `at_droll`, `at_watch`, `at_bridge status`; potem `at_turn`, `at_quick`, `at_show`, `at_ladder` (pakiet 1). **`at_pdmg` i `at_probe` już nie istnieją** (usunięte w buildzie porządkowym 28.11). `at_spawn` i `at_spawn clear` dopuszczone (decyzja autora 2026-11-29). **Warunek:** `at_spawn` bez `clear` (i `at_test` z manekinami: bez argumentów, `state`, `live`, `combo`, `all`) agent wysyła tylko wtedy, gdy autor w czacie napisze, że stoi w bezpiecznym miejscu na save'ie testowym; `tools/bridge.py` wymaga wtedy `--safe`.
- **Komendy z timerem** (`at_test`, `at_shield probe`): wynik po oknie czasu (domyślnie 3 s, `at_test` do 300 s albo do zapisu raportu), a w nim `pliki` do przeczytania.
- **Puls:** `AT_BridgeAlive.json` co 5 s (licznik, czas), gdy most jest włączony.

**Agent:** `tools/bridge.py send <cmd> [args] [--timeout s]` (drukuje wynik albo „brak odpowiedzi”), `status` (świeżość pulsu + `at_bridge status`).

**Kontrole:** `check_mod`: biała lista w `Bridge.lua` = funkcje z rejestru `Events.Command`, brak `load(`, `loadstring`, `dofile`, `Ext.Utils.Include`, brak `apply` przy `at_sync`. Testy `static` i `state` w `Tests/Cases/Bridge.lua` (czyste funkcje: parsowanie, biała lista, powtórka `id`).

**Koszt:** 4 pliki Lua zmienione lub nowe (`Bridge.lua`, `Events.lua`, `Log.lua`, `BootstrapServer.lua`) + `Tests/Cases/Bridge.lua` + `tools/bridge.py` + `check_mod.py` + dokumentacja. Jeden build, ok. 400 wierszy.
**Zysk:** testy `static`/`state`/diagnostyka bez przepisywania komend przez autora; pętla „build → test → poprawka” bez czekania.

**Ryzyka (VERIFY):**
1. `Ext.IO.LoadFile` co sekundę na pliku zmienianym z zewnątrz: odczyt w trakcie gry działa ([M] `Shield.lua:431–436` po `LevelGameplayStarted`, 28.11), ale **nie wiem**, czy SE nie trzyma zawartości w pamięci podręcznej.
2. Cykliczny timer przy ekranie ładowania i w menu: łańcuch się zerwie, a `LevelGameplayStarted` go wznawia.
3. Wyjście komend asynchronicznych jest niepełne w oknie 3 s; pełne wyniki są w plikach z listy `pliki`.
4. Zapis wyniku przez mod w chwili odczytu przez agenta: `bridge.py` ponawia przy błędnym JSON.

**Zapas, gdy odczyt w trakcie gry nie działa:** autor wpisuje komendy ręcznie (jak dziś), a wyniki i tak lądują w plikach, które czytam sam. Druga opcja: `!at_bridge run` (jedno ręczne wpisanie) wykonuje całą kolejkę z pliku. Zostaje wtedy tylko odczyt na żądanie, co działa jak w próbie Tarczy.
