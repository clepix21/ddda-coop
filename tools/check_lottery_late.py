r"""Checks a late-area lottery run (suite_lottery_late.ps1, 0.11.3): the guest entered stage 600 more than 5 minutes
after the host, and both games still drew its random spawns with the same seed (the areas' list kept the step).
Prints PASS/FAIL lines. Usage: check_lottery_late.py <dir>"""
import re
import sys
from datetime import datetime

out = sys.argv[1]


def lines(name):
    with open(f"{out}/{name}", encoding="utf-8", errors="replace") as f:
        return f.read().splitlines()


def check(ok, text):
    print(("PASS  " if ok else "FAIL  ") + text)


def loads(ls, stage):
    r = []
    for ln in ls:
        m = re.match(r"(\d\d:\d\d:\d\d\.\d+) lottery: area (\d+) loads: the game's generator seeded with (\w+) \(next number (\w+)\)", ln)
        if m and int(m[2]) == stage:
            r.append((datetime.strptime(m[1], "%H:%M:%S.%f"), m[3], m[4]))
    return r


host, guest = lines("host.log"), lines("guest.log")
h, g = loads(host, 600), loads(guest, 600)
check(bool(h), f"the host loaded the underground with a seeded draw ({len(h)})")
check(bool(g), f"the guest loaded the underground with a seeded draw ({len(g)})")
if h and g:
    gap = (g[-1][0] - h[0][0]).total_seconds()
    check(gap > 300, f"the guest came more than 5 minutes after the host ({gap:.0f} s)")
    check(h[0][1] == g[-1][1] and h[0][2] == g[-1][2],
          f"same seed and first number on both (host {h[0][1]} {h[0][2]}, guest {g[-1][1]} {g[-1][2]})")
steps = [ln for ln in guest if "lottery: area 600" in ln and "step" in ln]
print(f"info  guest's list lines for 600: {steps[:2]}")
draws = lambda ls: sorted({m[1] for ln in ls for m in [re.search(r"draw in stage 600: .* -> seed (\w+)", ln)] if m})
check(bool(draws(host)) and draws(host) == draws(guest), f"the set manager's draws in 600 the same (host {draws(host)}, guest {draws(guest)})")
check(not any("crash?" in ln for ln in host + guest), "no crash")
