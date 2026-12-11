# Most plikowy agent ↔ gra (zbudowany 2026-11-29; stan 2026-12-10)

**Przepływ:** agent zapisuje `AT_Cmd.json` (`{id, cmd, args}`, zapis atomowy) → mod (most włączony) co 1 s czyta plik → nowe `id` z białej listy = wykonanie raz → `AT_CmdResult.json` (`id, cmd, args, status ok|blad|odrzucona, t_start, t_end, wyjscie` = linie `[AT]` z czasu komendy, `pliki` = logi tej komendy). Folder: `%LocalAppData%\Larian Studios\Baldur's Gate 3\Script Extender\` (też `AT_ScriptLog.txt`, `AT_TestReport.json`). Puls: `AT_BridgeAlive.json` co 5 s.

**Mod (Lua, `Mods/ArrowTrickster_d0f0c3a9-94e1-4132-acf9-7211431ea896/ScriptExtender/Lua/`):**
- `Mechanics/Bridge.lua` (`-- OWNS: Bridge`): biała lista, sprawdzanie `id`, wykonanie, wynik; zero `load`/`loadstring`/`dofile`. Komenda musi pasować do `^at_[%w_]+$`, ≤ 8 argumentów po ≤ 64 znaki, i być zarejestrowana przez `Events.Command`.
- `Core/Events.lua`: rejestr komend i `Events.Every(ms, fn)` (timer tylko przy włączonym moście). `Core/Log.lua`: `Log.Mark()`/`Log.Since(mark)`.
- **Włączanie:** tylko ręcznie `!at_bridge on|off|status` w konsoli; stan `AT_Bridge_on` w `AT_State`, domyślnie wyłączony, inny save = wyłączony. Bramka: po `LevelGameplayStarted` i gdy `U.Host()` zwraca postać.
- **Powtórki:** wykonane `id` w `AT_CmdDone.json` (ostatnie 500) + ostatnie `id` w ModVars; to samo `id` = `odrzucona`.

**Biała lista (`Mechanics/Bridge.lua:37-73`, 33 komendy):** `at_test`, `at_spawn`, `at_force` (`miss on|off|once|status`, `oa`: manekin ruchem poza zasięg, `--safe`), `at_probe`, `at_bridge` (tylko `status`), `at_sync` (bez `apply`), `at_turn`, `at_quick`, `at_show`, `at_ladder`, `at_tempo`, `at_droll`, `at_volley`, `at_moc`, `at_ace`, `at_split`, `at_piercing`, `at_shield`, `at_step`, `at_bow`, `at_audience`, `at_sentinel`, `at_vanish`, `at_deto`, `at_longshow`, `at_lasttrick`, `at_finale`, `at_shadow`, `at_clog`, `at_res`, `at_snap`, `at_diag`, `at_watch`. `at_probe` = `give|remove|status` spelli `AT_Probe_*` (`Tests/Probe.lua`).

**Komendy z timerem:** `at_test` (mod czeka do 300 s albo do zapisu raportu, `Mechanics/Bridge.lua:39`; `tools/bridge.py` domyślnie 330 s, `tools/bridge.py:26`), `at_spawn`, `at_shield probe`; wynik po oknie czasu, pełne dane w plikach z listy `pliki`.

**Agent (`tools/bridge.py`):** `send <cmd> [arg...] [--timeout S] [--safe] [--json]`, `status` (świeżość pulsu + `at_bridge status`). Odmowa lokalna: `at_sync apply`, `at_bridge` inne niż `status`; **`--safe` wymagane** dla `at_spawn` bez `clear`, `at_force oa` oraz `at_test` bez tieru lub z `state`/`live`/`combo`/`all` — wysyłać tylko po potwierdzeniu autora w czacie, że stoi bezpiecznie na save'ie testowym. Przez most nigdy: `at_bridge on/off`, dowolny kod Lua.

**Kontrole:** `tools/check_mod.py` — biała lista = komendy z `Events.Command`, brak `load(`/`loadstring`/`dofile`/`Ext.Utils.Include`, brak `apply` przy `at_sync`. Testy `static`/`state` w `Tests/Cases/Bridge.lua`.

**Ryzyka (VERIFY):** cache `Ext.IO.LoadFile` przy pliku zmienianym z zewnątrz; zerwanie timera na ekranie ładowania (wznawia `LevelGameplayStarted`); niepełne wyjście komend asynchronicznych w oknie 3 s; odczyt w trakcie zapisu (`bridge.py` ponawia przy błędnym JSON). Zapas: autor wpisuje komendy ręcznie, wyniki i tak trafiają do plików.
