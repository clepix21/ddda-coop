# Death and retry in the shared world (issue #11: after a death the checkpoint loaded with enemies only one player
# saw): two copies in stage 100 (saves/ocean.sav) walk to the goblins west of Cassardis; the guest goes down, then
# the host: every player is down, the host picks "Réessayer". The guest must reload with the host, and after both
# walk back to the goblins it must pair its enemies with the host's again. Prints PASS/FAIL lines and a summary.
# -HideOrigin: the guest's game hides its water map's cell origin for 60 s after the reload (test_hide_origin_ms), as
# when that map holds none: the origin from the minimap's cell must do (world places known, enemies paired).
param([ValidateSet("udp", "mock")][string]$Transport = "udp", [string[]]$ExtraIni = @(), [switch]$HideOrigin)
$tools = $PSScriptRoot
$tests = Join-Path $PSScriptRoot "..\tests"
$out = "J:\coop-test\re\runs\death_retry_$Transport$(if ($HideOrigin) { '_hide' })"
$guestExtra = if ($HideOrigin) { @("test_hide_origin_ms=60000") } else { @() }
$copy1 = if ($env:COOP_GOG -eq "1") { "J:\coop-test\gog1" } else { "J:\coop-test\DDDA" }
$copy2 = if ($env:COOP_GOG -eq "1") { "J:\coop-test\gog2" } else { "J:\coop-test\DDDA2" }
if ($Transport -eq "udp") {
    $hostNet = @("transport=udp"); $guestNet = @("transport=udp", "peer=127.0.0.1")
} else {
    Remove-Item "J:\coop-test\mock_steam\*" -ErrorAction SilentlyContinue
    $hostNet = @("transport=steam", "steam_mock=1", "mock_id=1", "mock_friends=2")
    $guestNet = @("transport=steam", "steam_mock=1", "mock_id=2", "mock_friends=1")
}
foreach ($d in $copy1, $copy2) { Get-ChildItem $d -Filter "dump_*" -File -ErrorAction SilentlyContinue | ForEach-Object { Remove-Item -LiteralPath $_.FullName } }
$run = & (Join-Path $tools "run_pair.ps1") -Seconds 430 -OutDir $out -Shots 200, 240, 280, 330, 420 -GuestSavesFromRole `
    -HostBot (Join-Path $tests "bot_load_game_p2.txt") -GuestBot (Join-Path $tests "bot_load_game_p2.txt") `
    -HostBridge @((Join-Path $tests "death_retry_host.txt")) -GuestBridge @((Join-Path $tests "death_retry_guest.txt")) `
    -HostIni (@("p2_pad=1", "idle_pad=3", "role=host", "port=27101", "bridge=1", "shared_world=1", "test_save=J:\coop-test\saves\ocean.sav") + $hostNet + $ExtraIni) `
    -GuestIni (@("p2_pad=1", "idle_pad=3", "role=guest", "port=27101", "bridge=1", "shared_world=1", "test_save=J:\coop-test\saves\guest_arisen.sav") + $guestNet + $ExtraIni + $guestExtra) 2>$null
$run | ForEach-Object { "   $_" }
Copy-Item "$copy1\dump_end_enemies.txt" (Join-Path $out "host_enemies.txt") -ErrorAction SilentlyContinue
Copy-Item "$copy2\dump_end_enemies.txt" (Join-Path $out "guest_enemies.txt") -ErrorAction SilentlyContinue
foreach ($f in "host_enemies.txt", "guest_enemies.txt") { if (-not (Test-Path (Join-Path $out $f))) { New-Item (Join-Path $out $f) | Out-Null } }
$checks = @(python -I (Join-Path $tools "check_death_retry.py") $out)
if ($run -match "saves and owner config unchanged: True") { $checks += "PASS  owner's saves and config unchanged" } else { $checks += "FAIL  owner's saves and config unchanged" }
if ($run -match "exited early True") { $checks += "FAIL  both copies still running at the end" } else { $checks += "PASS  both copies still running at the end" }
if ($HideOrigin) {
    $g = Get-Content (Join-Path $out "guest.log") -Raw
    if ($g -match "field: tests: the water map's cell origin hidden") { $checks += "PASS  the guest's water map origin was hidden after the reload" } else { $checks += "FAIL  the guest's water map origin was hidden after the reload" }
}
$failed = ($checks | Where-Object { $_ -like "FAIL*" }).Count
$checks | ForEach-Object { "   $_" }
$total = ($checks | Where-Object { $_ -like "PASS*" -or $_ -like "FAIL*" }).Count
"death retry suite ($Transport$(if ($HideOrigin) { ', origin hidden' })): $($total - $failed)/$total checks passed, $failed failed ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
if ($failed) { exit 1 }
