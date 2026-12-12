# Probe (issue #11): the encampment's training on both copies (guild.sav for the host).
param([int]$Seconds = 260, [string]$Tag = "a", [string]$HostScript = "train_probe_host.txt", [string]$HostSave = "")
$tools = $PSScriptRoot
$tests = Join-Path $PSScriptRoot "..\tests"
$out = "J:\coop-test\re\runs\train_probe_$Tag"
& (Join-Path $tools "run_pair.ps1") -Seconds $Seconds -OutDir $out -Shots @(110.0, 125.0, 140.0, 160.0, 200.0) -GuestSavesFromRole `
    -HostBot (Join-Path $tests "bot_load_game_p2.txt") -GuestBot (Join-Path $tests "bot_load_game_p2.txt") `
    -HostBridge @((Join-Path $tests $HostScript)) -GuestBridge @((Join-Path $tests "train_probe_guest.txt")) `
    -HostIni (@("p2_pad=1", "idle_pad=3", "role=host", "port=27101", "bridge=1", "shared_world=1", "transport=udp") + $(if ($HostSave) { @("test_save=$HostSave") } else { @() })) `
    -GuestIni (@("p2_pad=1", "idle_pad=3", "role=guest", "port=27101", "bridge=1", "shared_world=1", "transport=udp", "peer=127.0.0.1", "test_save=J:\coop-test\saves\guest_arisen.sav")) 2>$null
