"""Writes modules/custom/lua/bots_zone_caps_data.lua: how many bot parties each zone holds at each party level.

(2026-12-19) Each zone's cap for a party whose lowest member is Lv L comes from OUR zone data (data/zones/<zone>/
mobs.yaml and regions.yaml), by placing camps on the zone the way the bot parties hunt:
  * the monsters worth exp to it: steady spawns (no NM, event, fished, scripted or lottery spawn; a respawn time set)
    of Lv L to L+OVER (a party's highest member is about L+2, and a monster under that by 3+ checks easy prey: no exp;
    its cap min(guard + 3, lowest + 5) - scripts/data/experience_table.lua, bots_hunt_camps.lua partyFit); a monster
    whose level range is only partly in it counts for that part; one out at night / in the evening / in fog or weather
    only, for the share of the time it is out; a 'slots' group (one of them up at a time) once; at its ERA respawn
    (300 s counts 1; the launcher's MOB_RESPAWN_RATE is left out);
  * where they are: each spawn spread evenly over the surface of its spawn region (its outline's area, CELL yalm
    cells); a fixed spawn point at its point; floors (height bands of FLOOR_H) apart;
  * the camps: the spot whose nearest NEED monsters are closest (within REACH, as H.campReach lets a party hunt out
    to PULL_FAR where its monsters are sparse) takes those NEED; the next camp stays SPACE (PARTY_SPACE) from it;
    again until no spot has NEED within REACH. NEED 5 at a 5 minute respawn: 60 kills an hour for a party's ~40.
  * the cap: that number of camps, at most CAP_MAX; 0: no camp for that level there (the zone's row is left out).

    python modules/custom/tools/gen_bots_zone_caps.py          (writes the Lua file, prints the table)
Run it again after a release changes the zone data, or after PARTY_AREAS or the camp table gets a new zone.
"""

import collections
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_bots_camps_data as G  # noqa: E402

OUT = os.path.join(G.ROOT, "modules", "custom", "lua", "bots_zone_caps_data.lua")
DATA = os.path.join(G.ROOT, "modules", "custom", "lua", "bots_hunt_data.lua")
CAMPS = os.path.join(G.ROOT, "modules", "custom", "lua", "bots_camps_data.lua")

LV_FIRST, LV_LAST = 10, 75
OVER = 4  # the monsters worth exp to a party of Lv L: L to L+OVER
LATER = {"asa"}  # content of a later add-on, up for its missions only (three Blest Bones in the Sanctuary of Zi'Tah)
NEED = 5.0  # monsters a camp needs (at a 300 s respawn)
REACH = 90.0  # H.PULL_FAR: as far as a party hunts from its camp where its monsters are sparse
SPACE = 80.0  # PARTY_SPACE: two parties' camps at least this far apart
CELL = 20.0  # yalms: a region's surface in cells this wide
FLOOR_H = 12.0  # yalms of height: another floor
CAP_MAX = 30
OUT_SHARE = {"at_night": 1 / 3, "at_evening": 0.15, "weather": 0.1, "fog": 0.1}

def party_zones():
    """the zone ids of PARTY_AREAS and of the camp table"""
    ids = set()
    src = open(DATA, encoding="utf-8").read()
    block = src[src.index("local PARTY_AREAS = {"):]
    block = re.sub(r"--[^\n]*", "", block[: block.index("\n}\n")])
    for m in re.findall(r"\{\s*\d+,\s*\d+,\s*(\d+),\s*\d+\s*\}", block):
        ids.add(int(m))
    for m in re.findall(r"zone = (\d+),", open(CAMPS, encoding="utf-8").read()):
        ids.add(int(m))
    return ids

def respawns(folder):
    """template name -> its respawn (s); none: not a steady spawn (an NM)"""
    out, cur, sec, later = {}, None, None, set()
    with open(os.path.join(folder, "mobs.yaml"), encoding="utf-8") as f:
        for line in f:
            m = re.match(r"^([a-z_]+):", line)
            if m:
                sec = m.group(1)
                continue
            if sec != "templates":
                continue
            m = re.match(r"^  (\S+):\s*$", line)
            if m:
                cur = m.group(1)
                continue
            m = re.match(r"^\s+respawn:\s*(\d+)", line)
            if m and cur:
                out[cur] = int(m.group(1))
                continue
            m = re.match(r"^    content:\s*(\w+)", line)
            if m and cur and m.group(1) in LATER:
                later.add(cur)
    return {name: s for name, s in out.items() if name not in later}

def inside(x, z, poly):
    c, n = False, len(poly)
    for i in range(n):
        x1, _, z1 = poly[i]
        x2, _, z2 = poly[(i + 1) % n]
        if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
            c = not c
    return c

def surface(poly):
    """the cells (floor, cx, cz) of a region's surface"""
    xs = [p[0] for p in poly]
    zs = [p[2] for p in poly]
    floor = round(sum(p[1] for p in poly) / len(poly) / FLOOR_H)
    cells = []
    for cx in range(int(math.floor(min(xs) / CELL)), int(math.ceil(max(xs) / CELL)) + 1):
        for cz in range(int(math.floor(min(zs) / CELL)), int(math.ceil(max(zs) / CELL)) + 1):
            if inside((cx + 0.5) * CELL, (cz + 0.5) * CELL, poly):
                cells.append((floor, cx, cz))
    if not cells:
        c = G.centroid(poly)
        cells = [(floor, int(c[0] // CELL), int(c[2] // CELL))]
    return cells

def load(folder_name):
    """the zone id, its steady spawns [(level range, weight, cells)], and its spawn surface (square yalms)"""
    z = G.read_zone(folder_name)
    folder = os.path.join(G.ZONES, folder_name)
    resp = respawns(folder)
    regions = G.read_regions(folder)
    _, raw = G.read_mobs(folder)
    meta = {s["id"]: s for s in raw}
    slot_size = collections.Counter(s["slot"] for s in z["spawns"])
    cache, spawns = {}, []
    for s in z["spawns"]:
        r = meta[s["id"]]
        rs = resp.get(r["template"])
        if not rs:
            continue
        reg = r["region"]
        if reg and regions.get(reg):
            if reg not in cache:
                cache[reg] = surface(regions[reg])
            cells = cache[reg]
        elif r["at"] and not (r["at"][0] == 1 and r["at"][2] == 1):
            cells = [(round(r["at"][1] / FLOOR_H), int(r["at"][0] // CELL), int(r["at"][2] // CELL))]
        else:
            continue
        weight = (300.0 / rs) / slot_size[s["slot"]] * OUT_SHARE.get(s["timed"], 1.0)
        spawns.append((s["lv"], weight, cells))
    area = sum(len(c) for c in cache.values()) * CELL * CELL
    return z["id"], spawns, area

def share(lv, lo, hi):
    a, b = lv
    return max(0, min(b, hi) - max(a, lo) + 1) / (b - a + 1)

R = int(REACH // CELL) + 1
OFFS = sorted(
    (math.hypot(dx * CELL, dz * CELL), dx, dz)
    for dx in range(-R, R + 1)
    for dz in range(-R, R + 1)
    if math.hypot(dx * CELL, dz * CELL) <= REACH
)
S = int(SPACE // CELL) + 1
BLOCK = [(dx, dz) for dx in range(-S, S + 1) for dz in range(-S, S + 1) if math.hypot(dx * CELL, dz * CELL) < SPACE]

def camps(spawns, lo, hi):
    """(camps placed, monsters worth exp) for a party of levels lo..hi"""
    grid = collections.defaultdict(float)
    total = 0.0
    for lv, w, cells in spawns:
        f = share(lv, lo, hi) * w
        if f <= 0:
            continue
        total += f
        for c in cells:
            grid[c] += f / len(cells)
    n, blocked = 0, set()
    while True:
        best = None
        for c in list(grid):
            if c in blocked or grid[c] <= 0:
                continue
            fl, x, z = c
            got = 0.0
            for d, dx, dz in OFFS:
                got += grid.get((fl, x + dx, z + dz), 0.0)
                if got >= NEED:
                    if best is None or d < best[0]:
                        best = (d, c)
                    break
        if best is None:
            return n, total
        n += 1
        fl, x, z = best[1]
        left = NEED
        for d, dx, dz in OFFS:
            k = (fl, x + dx, z + dz)
            v = grid.get(k, 0.0)
            if v > 0:
                take = min(v, left)
                grid[k] = v - take
                left -= take
                if left <= 1e-9:
                    break
        for dx, dz in BLOCK:
            blocked.add((fl, x + dx, z + dz))

def main():
    want = party_zones()
    folders = {}
    for f in sorted(os.listdir(G.ZONES)):
        p = os.path.join(G.ZONES, f, "mobs.yaml")
        if not os.path.exists(p):
            continue
        with open(p, encoding="utf-8") as fh:
            for line in fh:
                m = re.match(r"^  (\d{8}):\s*$", line)
                if m:
                    zid = G.zone_id_of(int(m.group(1)))
                    if zid in want and zid not in folders:
                        folders[zid] = f
                    break
    rows = []
    for zid in sorted(folders):
        _, spawns, area = load(folders[zid])
        caps, worth = [], []
        for lv in range(LV_FIRST, LV_LAST + 1):
            n, tot = camps(spawns, lv, lv + OVER)
            caps.append(min(n, CAP_MAX))
            worth.append(tot)
        rows.append((zid, folders[zid], caps, worth, area))

    lines = [
        "-----------------------------------",
        "-- How many bot parties each zone holds at each party level (its lowest member's). GENERATED: do not edit by hand.",
        "--   python modules/custom/tools/gen_bots_zone_caps.py",
        "-- From our data/zones/*/mobs.yaml and regions.yaml at the era respawn times: the monsters worth exp to the party,",
        f"-- spread over their spawn regions' surface; camps placed where {NEED:g} of them are nearest (within {REACH:g} yalms,",
        f"-- {SPACE:g} apart), at most {CAP_MAX}. 0: no camp for that level there. [zone id] = {{ Lv{LV_FIRST}, ... Lv{LV_LAST} }}",
        "-----------------------------------",
        "return {",
    ]
    for zid, f, caps, _, area in rows:
        lines.append(f"    [{zid}] = {{ {', '.join(str(c) for c in caps)} }}, -- {f} ({area / 1000:.0f}k sq yalms of spawn ground)")
    lines.append("}")
    with open(OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(lines) + "\n")
    print(f"{len(rows)} zones -> {OUT}")
    for zid, f, caps, worth, area in rows:
        shown = [f"{LV_FIRST + i}:{c}({w:.0f})" for i, (c, w) in enumerate(zip(caps, worth)) if w >= 1]
        print(f"{zid:4d} {f:26s} {area / 1000:5.0f}k  " + " ".join(shown))

if __name__ == "__main__":
    main()
