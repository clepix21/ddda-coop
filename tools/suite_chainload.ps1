# DDDA Coop loaded by another mod's DLL loader (Nexus 2026-12: a player wanted "dinput8.dll hooks", which loads more
# DLLs listed in its .ini, together with DDDA Coop): both copies get a stand-in loader as dinput8.dll
# (tools\test_loader, build it first) and the mod as coop_dinput8.dll, then the shared suite's run. -Late: the
# loader loads the mod at the game's first DirectInput8Create call instead of from its DllMain. -TlsFill: the loader
# takes the first 64 TLS indexes first, so the mod's input redirect runs on TEB expansion slots (as after other mods).
param([switch]$Late, [switch]$TlsFill)
$tools = $PSScriptRoot
$tests = Join-Path $PSScriptRoot "..\tests"
$copy1 = if ($env:COOP_GOG -eq "1") { "J:\coop-test\gog1" } else { "J:\coop-test\DDDA" }
$copy2 = if ($env:COOP_GOG -eq "1") { "J:\coop-test\gog2" } else { "J:\coop-test\DDDA2" }
$out = "J:\coop-test\re\runs\chainload$(if ($Late) { '_late' })$(if ($TlsFill) { '_tls' })"
$loader = Join-Path $PSScriptRoot "..\build\test_loader\dinput8.dll"
if (-not (Test-Path $loader)) { "build the loader first: tools\test_loader\build.ps1"; exit 1 }
foreach ($d in $copy1, $copy2) {
    Copy-Item (Join-Path $PSScriptRoot "..\build\dinput8.dll") (Join-Path $d "coop_dinput8.dll")
    # -Late: the host only. Loaded late, the mod's multi-instance patch (tests only) comes after the game's
    # one-copy mutex, so a second late copy closes itself at start (2026-12-12); a player runs one copy.
    Set-Content -Path (Join-Path $d "loader_test.ini") -Encoding ascii -Value $(if ($Late -and $d -eq $copy1) { @("late", "coop_dinput8.dll") } else { @($(if ($TlsFill) { "tls_fill" }), "coop_dinput8.dll") })
    Remove-Item (Join-Path $d "loader_test.log") -ErrorAction SilentlyContinue
}
$run = & (Join-Path $tools "run_pair.ps1") -Seconds 260 -OutDir $out -Shots 120, 230 -GuestSavesFromRole -Dll $loader `
    -HostBot (Join-Path $tests "bot_load_game_p2.txt") -GuestBot (Join-Path $tests "shared_guest_walk.txt") `
    -HostBridge @((Join-Path $tests "talk_wait.txt"), (Join-Path $tests "route_guild_to_underground.txt")) `
    -HostIni @("p2_pad=1", "idle_pad=3", "role=host", "port=27101", "bridge=1", "shared_world=1", "transport=udp") `
    -GuestIni @("p2_pad=1", "idle_pad=3", "role=guest", "port=27101", "shared_world=1", "transport=udp", "peer=127.0.0.1", "test_save=J:\coop-test\saves\guest_arisen.sav") 2>$null
$run | ForEach-Object { "   $_" }
$checks = @()
foreach ($p in @(@{N = "host"; D = $copy1}, @{N = "guest"; D = $copy2})) {
    $ll = Get-Content (Join-Path $p.D "loader_test.log") -ErrorAction SilentlyContinue
    $checks += $(if ($ll -match "loaded coop_dinput8.dll: [0-9A-F]{8} \(error 0\)") { "PASS  $($p.N): the loader loaded coop_dinput8.dll" } else { "FAIL  $($p.N): the loader loaded coop_dinput8.dll ($ll)" })
    Copy-Item (Join-Path $p.D "loader_test.log") (Join-Path $out "$($p.N)_loader.log") -ErrorAction SilentlyContinue
}
foreach ($n in "host", "guest") {
    $r = Select-String -Path (Join-Path $out "$n.log") -Pattern "redirect: \d+ sites patched" -ErrorAction SilentlyContinue
    $checks += $(if ($r) { "PASS  ${n}: input redirect installed" } else { "FAIL  ${n}: input redirect installed" })
    if ($TlsFill) {
        $t = Select-String -Path (Join-Path $out "$n.log") -Pattern "TLS slots (6[4-9]|[7-9]\d|\d{3})/" -ErrorAction SilentlyContinue
        $checks += $(if ($t) { "PASS  ${n}: input redirect on TLS expansion slots" } else { "FAIL  ${n}: input redirect on TLS expansion slots" })
    }
}
# -Late: only loading is checked. The host's copy, not in front, never leaves its first screen: the tests' "always
# active" hook comes after the game read its window state (0 frames, 2026-12-12); a player's window is in front.
if (-not $Late) { $checks += @(python -I (Join-Path $tools "check_shared.py") $out 30) }
if ($run -match "saves and owner config unchanged: True") { $checks += "PASS  owner's saves and config unchanged" } else { $checks += "FAIL  owner's saves and config unchanged" }
if ($run -match "exited early True") { $checks += "FAIL  both copies still running at the end" } else { $checks += "PASS  both copies still running at the end" }
foreach ($d in $copy1, $copy2) { foreach ($f in "coop_dinput8.dll", "loader_test.ini", "loader_test.log") { Remove-Item (Join-Path $d $f) -ErrorAction SilentlyContinue } }
$failed = ($checks | Where-Object { $_ -like "FAIL*" }).Count
$checks | ForEach-Object { "   $_" }
$total = ($checks | Where-Object { $_ -like "PASS*" -or $_ -like "FAIL*" }).Count
"chainload suite$(if ($Late) { ' (late)' })$(if ($TlsFill) { ' (TLS filled)' }): $($total - $failed)/$total checks passed, $failed failed ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
if ($failed) { exit 1 }
