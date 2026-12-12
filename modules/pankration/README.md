# Pankration (XI: Forever Offline)

Pankration in The Colosseum, built in phases from the Pankration build plan (Dec 2026). Retail added it in the
September 11, 2007 update, so it is in this server's era. On by default.

## Phase 0: the Pit is open

- `lua/pankration_door.lua`: Gate: The Pit in Aht Urhgan Whitegate works again.
  Phoenix hides it because Phoenix does not run Pankration; this module loads after Phoenix and undoes that.
- `lua/pankration_zandjarl.lua`: Zandjarl trades Imperial coins for jettons at retail's rates (1 a bronze piece,
  10 a silver, 30 a mythril, 200 a gold), and, not retail, buys jettons back at half that rate with
  `!coins bronze|silver|mythril|gold [count]` said by him (2, 20, 60 or 400 jettons a coin, 1 to 99 coins at a time).

## Phase 1: from a soul plate to an official reflector

- `lua/pankration_reflectors.lua`, in The Colosseum, one of each per cage:
  - Soul Reflector Managers (Abhrem, Idjham, Biwhal, Whashai): trade a soul plate and an ice crystal, get a Soul
    Reflector. Refused if the plate's family is on the prohibited list (`xi.pankration.prohibitedFamilies`). The
    reflector gets the plate's monster, a random English first and last name, a random temperament and
    aggressiveness, discipline 0, a starting level of the plate's level / 10 (at least 1), and the plate's feral
    skill as its innate skill (slot 6), at that level.
  - Official soul screeners (Kadjayhal, Ghalizham, Wharoub, Zhashdi): trade a Soul Reflector, get an Official Soul
    Reflector with the same monster. You can hold one official reflector (it's a rare item).
  - Forgers (Bebo Jhatabia, Masya Rhaliduva, Saco Alyahka, Vyki Parabuji; a guess): trade an Official Soul Reflector
    to read your monster's data (you keep it). `!pitname <first> <last>` by a forger renames it; `!pitname list`
    shows the 32 English first and last names.
  - Their retail scenes and menus aren't decoded yet, so they speak in chat lines. `!pitevent` maps events in game:
    see `EVENTS.md`.

## Phase 2: the first match

- `lua/pankration_match.lua`, the Annihilation cage:
  - Kaheema signs you up: trade her your Official Soul Reflector (you keep it).
  - Kanawawa sends you to the command platform and the match starts: your monster against a computer monster
    (retail's stand-in when nobody was waiting) with a random name and temperament, within 3 levels of yours. Two of
    The Colosseum's Pit_Monster slots take the two monsters' looks, moves and levels and are set on opposite sides.
  - Three minutes. 0 HP loses at once; at the gong the one with more HP left (in percent) wins, and equal is a draw.
    You're sent back out by Kanawawa.
  - Talk to Kaheema within 3 days to confirm: your monster gets the experience and you get the same number of
    jettons, from retail's table (200/100 against a monster 8 or more levels above yours, down to 5/5 against one 8
    or more below; a draw pays half the win). Level 50 is the top.
- `lua/pankration_data.lua`: the table above, the round's length, how much experience a level takes (not retail:
  100 + 3 x level, about 86 even wins from 1 to 50), and where the cage, the platform and the way out are. Those
  positions are a guess: change them here if the monsters or you land in the wrong place (`!pos` shows where you
  stand).
- `lua/pankration_pools.lua`: each monster's look, size and moves, copied from `data/zones/*/mobs.yaml` by
  `tools/make_pool_data.py` (run it again after changing a monster pool there), and the computer's monster list.
- Not yet: giving orders from the platform (phase 3), the other three cages, Diablo's bigger pay, retail's scenes.

Nothing in the core scripts changes, and no C++ or SQL: a server restart is enough. The Pit's NPCs have no core
script, so the module makes the tables the map server reads for them.

Tests: `luajit modules/custom/tests/test_pankration.lua <server root>`,
`luajit modules/custom/tests/test_pankration_reflectors.lua <server root>` and
`luajit modules/custom/tests/test_pankration_match.lua <server root>`.

## Switch

On by default. The launcher's switch (Rules, Expansions, "Pankration") puts `#` before the `pankration` line in
`modules/init.txt` when you turn it off, and takes it away again when you turn it on. By hand: the same edit, then
restart the server. With it off, the Pit door is closed again, as Phoenix has it, and the Pit's NPCs are silent.
