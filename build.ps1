# Pakuje Arrow Trickster do .pak i kopiuje do folderu Mods gry.
# Uzycie: powershell -File build.ps1 [-NoInstall] [-Release v1.0]
#   -Release <etykieta>: dodatkowo kopia paka w release\ArrowTrickster_<etykieta>.pak (wydanie; *.pak poza gitem)
param([switch]$NoInstall, [string]$Release = '')
$ErrorActionPreference = 'Stop'
$root   = $PSScriptRoot
$divine = 'C:\Users\piotr\Documents\BG3Mods\BG3Tools\LSLib\Tools\Divine.exe'
$gameMods = "$env:LOCALAPPDATA\Larian Studios\Baldur's Gate 3\Mods"
$stage  = Join-Path $env:TEMP 'ArrowTrickster_stage'
$pak    = Join-Path $env:TEMP 'ArrowTrickster.pak'

# 0. ikony skilli: art/icons/AT_Icon_*.png -> atlas, lsx, TextureBank (lsx), DDS per ikona, Tricks.DDS
#    (tools/png_to_skill_icons.py; regeneruje tylko po zmianie zrodel; -P zamiast -I, bo wymaga Pillow/numpy z site-packages uzytkownika)
$modDir = Get-ChildItem "$root\Mods" -Directory | Select-Object -First 1
$pubDir = Join-Path "$root\Public" $modDir.Name
& python -P "$root\tools\png_to_skill_icons.py" "$root\art\icons" $modDir.FullName $pubDir
if ($LASTEXITCODE -ne 0) { throw 'png_to_skill_icons failed' }

# 0b. Generowane (budowa od zera, P0): rejestr tools/at_registry.json + tools/stats_src -> Core/Registry.lua
#     i Public/<mod>/Stats/Generated/Data/*.txt (makra list); Progressions.lsx -> ProgressionData.lua; BuildInfo.lua.
foreach ($gen in @('gen_registry.py', 'gen_progression_lua.py', 'gen_buildinfo.py')) {
    & python -I "$root\tools\$gen" --quiet
    if ($LASTEXITCODE -ne 0) { throw "$gen failed" }
}
# 0c. kontrola: check_mod = PASS albo brak buildu
& python -I "$root\tools\check_mod.py" | Select-Object -Last 1
if ($LASTEXITCODE -ne 0) { throw 'check_mod FAIL (python -I tools\check_mod.py)' }
if (-not (Test-Path "$($modDir.FullName)\ScriptExtender\Config.json")) { throw 'brak ScriptExtender/Config.json' }

# 1. lokalizacja: pakowana jako xml, bez konwersji do .loca
#    (wzor: Duskblade, Mind Weaver, Nightbringer, Death Archer maja w paku sam <jezyk>.xml)

# 2. staging: tylko Mods + Public
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory $stage | Out-Null
Copy-Item "$root\Mods"   "$stage\Mods"   -Recurse
Copy-Item "$root\Public" "$stage\Public" -Recurse

# 2a. kontrola: oba jezyki jako xml, zadnego .loca
foreach ($lang in @(@('English', 'english.xml'), @('Polish', 'polish.xml'))) {
    $xml = Get-ChildItem "$stage\Mods\*\Localization\$($lang[0])\$($lang[1])" -ErrorAction SilentlyContinue
    if (-not $xml) { throw "Brak Localization/$($lang[0])/$($lang[1])" }
}
if (Get-ChildItem $stage -Recurse -Filter *.loca) { throw 'W stagingu jest .loca (nie pakujemy .loca)' }

# 2b. metadane tekstur GUI (GUI/metadata.lsf), generowane z naglowkow DDS
Get-ChildItem "$stage\Mods" -Directory | ForEach-Object {
    $gui = Join-Path $_.FullName 'GUI'
    if (Test-Path $gui) {
        $lsx = Join-Path $gui 'metadata.lsx'
        & python -I "$root\tools\gen_gui_metadata.py" $gui $lsx | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'gen_gui_metadata failed' }
        & $divine -g bg3 -a convert-resource -s $lsx -d (Join-Path $gui 'metadata.lsf') -l warn
        if ($LASTEXITCODE -ne 0) { throw 'metadata convert failed' }
        Remove-Item $lsx -Force
    }
}

# 2c. zasoby Content (TextureBank atlasu ikon): lsx -> lsf (wzor: BM/DA/NB maja w paku .lsf)
Get-ChildItem "$stage\Public\*\Content" -Recurse -Filter *.lsx -ErrorAction SilentlyContinue | ForEach-Object {
    & $divine -g bg3 -a convert-resource -s $_.FullName -d ([IO.Path]::ChangeExtension($_.FullName, '.lsf')) -l warn
    if ($LASTEXITCODE -ne 0) { throw "Content convert failed: $($_.Name)" }
    Remove-Item -LiteralPath $_.FullName -Force  # -LiteralPath: "[PAK]" w sciezce to dla PS wzorzec
}
if (Get-ChildItem "$stage\Public\*\Content" -Recurse -Filter *.lsx -ErrorAction SilentlyContinue) { throw 'W Content zostal .lsx' }

# 2d. MultiEffectInfos (efekty AT_ kopiowane z DA, build 5b): lsx -> lsf (wzor: DA/vanilla maja w paku .lsf)
Get-ChildItem "$stage\Public\*\MultiEffectInfos\*.lsx" -ErrorAction SilentlyContinue | ForEach-Object {
    & $divine -g bg3 -a convert-resource -s $_.FullName -d ([IO.Path]::ChangeExtension($_.FullName, '.lsf')) -l warn
    if ($LASTEXITCODE -ne 0) { throw "MultiEffectInfos convert failed: $($_.Name)" }
    Remove-Item -LiteralPath $_.FullName -Force
}
if (Get-ChildItem "$stage\Public\*\MultiEffectInfos\*.lsx" -ErrorAction SilentlyContinue) { throw 'W MultiEffectInfos zostal .lsx' }

# 2e. RootTemplates (pakiet 4, build 4: przyzwany glif): pojedyncze <MapKey>.lsx -> .lsf (wzor: DA RootTemplates/<uuid>.lsf)
Get-ChildItem "$stage\Public\*\RootTemplates\*.lsx" -ErrorAction SilentlyContinue | ForEach-Object {
    & $divine -g bg3 -a convert-resource -s $_.FullName -d ([IO.Path]::ChangeExtension($_.FullName, '.lsf')) -l warn
    if ($LASTEXITCODE -ne 0) { throw "RootTemplates convert failed: $($_.Name)" }
    Remove-Item -LiteralPath $_.FullName -Force
}
if (Get-ChildItem "$stage\Public\*\RootTemplates\*.lsx" -ErrorAction SilentlyContinue) { throw 'W RootTemplates zostal .lsx' }

# 2f. Tags (zaczepy opisow skilli na ekranie awansu, 2026-12-03): <uuid>.lsx -> .lsf (wzor: vanilla Shared/Tags/<uuid>.lsf)
Get-ChildItem "$stage\Public\*\Tags\*.lsx" -ErrorAction SilentlyContinue | ForEach-Object {
    & $divine -g bg3 -a convert-resource -s $_.FullName -d ([IO.Path]::ChangeExtension($_.FullName, '.lsf')) -l warn
    if ($LASTEXITCODE -ne 0) { throw "Tags convert failed: $($_.Name)" }
    Remove-Item -LiteralPath $_.FullName -Force
}
if (Get-ChildItem "$stage\Public\*\Tags\*.lsx" -ErrorAction SilentlyContinue) { throw 'W Tags zostal .lsx' }

# 3. pak
if (Test-Path $pak) { Remove-Item $pak -Force }
& $divine -g bg3 -a create-package -s $stage -d $pak -l warn
if ($LASTEXITCODE -ne 0) { throw 'create-package failed' }
Write-Host "Pak: $pak ($((Get-Item $pak).Length) B)"

# 3b. kontrola: pak zawiera ScriptExtender/ (Config.json, BootstrapServer.lua)
$listing = & $divine -g bg3 -a list-package -s $pak -l warn | Out-String
foreach ($need in @('ScriptExtender/Config.json', 'ScriptExtender/Lua/BootstrapServer.lua', 'ScriptExtender/Lua/Core/Registry.lua')) {
    if ($listing -notmatch [regex]::Escape($need)) { throw "W paku brak $need" }
}
Write-Host "Pak zawiera ScriptExtender/ ($(([regex]::Matches($listing, 'ScriptExtender/')).Count) plikow)"

# 4. instalacja
if (-not $NoInstall) {
    Copy-Item $pak "$gameMods\ArrowTrickster.pak" -Force
    Write-Host "Zainstalowano w $gameMods"
}

# 5. wydanie: kopia paka z etykieta (np. v1.0)
if ($Release -ne '') {
    $relDir = Join-Path $root 'release'
    if (-not (Test-Path $relDir)) { New-Item -ItemType Directory $relDir | Out-Null }
    $relPak = Join-Path $relDir "ArrowTrickster_$Release.pak"
    Copy-Item $pak $relPak -Force
    Write-Host "Wydanie: $relPak"
}
