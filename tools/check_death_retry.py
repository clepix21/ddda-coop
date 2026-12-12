r"""Checks the death and retry run (suite_death_retry.ps1, issue #11): the guest goes down, the host dies and
retries ("Réessayer"); the guest must reload with the host, not stay down, and pair its enemies with the host's
new ones afterwards. Usage: check_death_retry.py <run dir>"""
import re
import sys
from datetime import datetime

out = sys.argv[1]


def lines(name):
    with open(f"{out}/{name}.log", encoding="utf-8", errors="replace") as f:
        return f.read().splitlines()


def t(ln):
    return datetime.strptime(ln[:12], "%H:%M:%S.%f")


def check(ok, text):
    print(("PASS  " if ok else "FAIL  ") + text)


h, g = lines("host"), lines("guest")
down = [ln for ln in g if "revive: down (" in ln]
check(bool(down), f"the guest went down ({len(down)})")
retry = [ln for ln in h if re.search(r"stage: load \d+ point \d+ .*caller 004FB(924|094)", ln)]  # Steam 004FB924, GOG 004FB094 (2026-12-12)
check(bool(retry), "the host died and retried (a reload from the game-over screen)")
if retry:
    r = t(retry[0])
    gl = [ln for ln in g if "stage: load " in ln and t(ln) >= r]
    lag = (t(gl[0]) - r).total_seconds() if gl else None
    check(lag is not None and lag < 15, f"the guest reloaded with the host ({'%.1f s later' % lag if lag is not None else 'never'})")
    asked = [ln for ln in g if "reloads the host's" in ln or "reloads its world" in ln]
    print(f"info  guest: {asked[:1]}")
    back = [ln for ln in g if "revive: back next to a player" in ln and t(ln) >= r]
    check(not back, f"the guest did not stay down until the 60 s rule after the retry ({len(back)})")
    if gl:
        g0 = t(gl[0])
        pairs = [ln for ln in g if "paired with host" in ln and t(ln) > g0]
        far = [float(m[1]) for ln in pairs if (m := re.search(r"spawns ([\d.]+) u apart", ln)) and float(m[1]) > 1000]  # 1000: one spawn entry of uEm8602 puts its creature at points 200-500 u apart in each game (2026-12-12); the bugs were 2450, 9984, 136015 u
        check(len(pairs) >= 3, f"after the reload the guest paired its enemies with the host's ({len(pairs)} pairs)")
        check(not far, f"no pair of enemies spawned over 1000 u apart after the reload ({len(far)}: {far[:5]})")
        check(len(pairs) < 60, f"no pair flapping between two enemies ({len(pairs)} pair lines)")
        # the guest knows its world places after the reload (GOG: a jump to the entry point left none, 2026-12-12)
        lost = [ln for ln in g if "where origin" in ln and "none found" in ln and t(ln) > g0]
        check(not lost, f"the guest knew its world places after the reload ({len(lost)} 'none found')")
