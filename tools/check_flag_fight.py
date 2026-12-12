r"""Checks the flag fight run (suite_flag_fight.ps1): quest words 381-383 (sGameSys +0xACD98).
Host sets word 383 bit 30 (the guest's game undoes it) and word 382 bit 29; the guest sets word 381 bit 28.
Usage: check_flag_fight.py <run dir>"""
import re
import sys

out = sys.argv[1]


def lines(name):
    with open(f"{out}/{name}.log", encoding="utf-8", errors="replace") as f:
        return f.read().splitlines()


def check(ok, text):
    print(("PASS  " if ok else "FAIL  ") + text)


def last_words(ls):
    dumps = [ln for ln in ls if "bridge: gsbytes +ACD98:" in ln]
    if not dumps:
        return None
    b = [int(x, 16) for x in dumps[-1].split(":")[-1].split()]
    return [int.from_bytes(bytes(b[i:i + 4]), "little") for i in (0, 4, 8)]


h, g = lines("host"), lines("guest")
hw, gw = last_words(h), last_words(g)
check(hw is not None and gw is not None, f"both dumped the words at the end (host {hw}, guest {gw})")
if hw and gw:
    check(bool(gw[1] & 0x20000000), "the host's word 382 change reached the guest (shared as before)")
    check(bool(hw[0] & 0x10000000), "the guest's word 381 change reached the host (shared as before)")
    check(bool(hw[2] & 0x40000000), "the host kept its word 383 bit: the guest's game undoing it was not sent")
    check(not (gw[2] & 0x40000000), "the guest kept its own word 383 (undone there)")
undid = [ln for ln in g if "quest word 383" in ln and "kept to each game" in ln]
check(bool(undid), f"the guest saw its game undo the host's change and kept the word to each game ({len(undid)})")
cleared = [ln for ln in h if re.search(r"from another player: quest word 383 set 00000000 cleared 40000000$", ln)]
check(not cleared, "the host never took the guest's undo of word 383")
