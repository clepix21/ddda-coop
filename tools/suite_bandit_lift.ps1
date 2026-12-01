# Bandit lifts (issue #10 bug 1, shared world; saves/ocean.sav, where the open world's cell origin is found): both
# copies jump to stage 100 point 7 (the issue's host came there from Gran Soren), the host walks the issue's way to
# the bandits (group 82) and grabs one (RT) ten times, the guest keeps next to the pawn showing the host. The host's
# place for a lifted bandit must stay sane, the guest's pawn must hold it. A grab can miss (the bandits fight back):
# the lift checks fail then, run again. PASS/FAIL and a summary.
param([ValidateSet("udp", "mock")][string]$Transport = "udp")
$tools = $PSScriptRoot
$tests = Join-Path $PSScriptRoot "..\tests"
$out = "J:\coop-test\re\runs\bandit_lift_$Transport"
$shots = @(); for ($t = 250.0; $t -le 400; $t += 10) { $shots += $t }
$run = & (Join-Path $tools "run_pair.ps1") -Seconds 410 -OutDir $out -Shots $shots -GuestSavesFromRole `
    -HostBot (Join-Path $tests "bot_load_game_p2.txt") -GuestBot (Join-Path $tests "bot_load_game_p2.txt") `
    -HostBridge @((Join-Path $tests "bandit_lift_host.txt")) -GuestBridge @((Join-Path $tests "bandit_lift_guest.txt")) `
    -HostIni @("p2_pad=1", "idle_pad=3", "role=host", "port=27101", "bridge=1", "shared_world=1", "transport=udp", "test_save=J:\coop-test\saves\ocean.sav") `
    -GuestIni (@("p2_pad=1", "idle_pad=3", "role=guest", "port=27101", "bridge=1", "shared_world=1", "transport=udp", "peer=127.0.0.1", "test_save=J:\coop-test\saves\ocean.sav")) 2>$null
$run | ForEach-Object { "   $_" }
$checks = @(python -I (Join-Path $tools "check_lift.py") $out)
$h = Get-Content (Join-Path $out "host.log") -ErrorAction SilentlyContinue
# a lift of a bandit, not of the host's own pawn ("holding enemy -1": not in the enemy table; a run of 2026-12-01
# lifted the main pawn, cmcId 0)
$heldBandit = @($h | Select-String "holding enemy (\d+) \(cPlAct\w*Lift").Count
$checks += $(if ($heldBandit -gt 0) { "PASS  the host lifted a bandit ($heldBandit samples)" } else { "FAIL  the host lifted a bandit (0 samples: no grab landed on one, or it lifted a pawn)" })
$g = Get-Content (Join-Path $out "guest.log") -ErrorAction SilentlyContinue
$bandits = @($g | Select-String "enemy: new #\d+ uHumanEnemy").Count
$checks += $(if ($bandits -ge 5) { "PASS  the bandits spawned on the guest ($bandits)" } else { "FAIL  the bandits spawned on the guest ($bandits)" })
$hang = @($g | Select-String "uHumanEnemy far from host .*cPlCliffHang").Count
$checks += $(if ($hang -eq 0) { "PASS  no bandit copy moved while it hung from a ledge on the guest" } else { "FAIL  bandit copies moved while hanging from a ledge on the guest ($hang)" })
if ($run -match "saves and owner config unchanged: True") { $checks += "PASS  owner's saves and config unchanged" } else { $checks += "FAIL  owner's saves and config unchanged" }
if ($run -match "exited early True") { $checks += "FAIL  both copies still running at the end" } else { $checks += "PASS  both copies still running at the end" }
$failed = ($checks | Where-Object { $_ -like "FAIL*" }).Count
$checks | ForEach-Object { "   $_" }
$total = ($checks | Where-Object { $_ -like "PASS*" -or $_ -like "FAIL*" }).Count
"bandit lift suite ($Transport): $($total - $failed)/$total checks passed, $failed failed ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
if ($failed) { exit 1 }
