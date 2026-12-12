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

Nothing in the core scripts changes, and no C++ or SQL: a server restart is enough. The phase 1 NPCs have no core
script, so the module makes the tables the map server reads for them.

Tests: `luajit modules/custom/tests/test_pankration.lua <server root>` and
`luajit modules/custom/tests/test_pankration_reflectors.lua <server root>`.

## Switch

On by default. The launcher's switch (Rules, Expansions, "Pankration") puts `#` before the `pankration` line in
`modules/init.txt` when you turn it off, and takes it away again when you turn it on. By hand: the same edit, then
restart the server. With it off, the Pit door is closed again, as Phoenix has it, and the Pit's NPCs are silent.
