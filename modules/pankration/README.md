# Pankration (XI: Forever Offline)

Pankration in The Colosseum, built in phases from the Pankration build plan (Dec 2026). Retail added it in the
September 11, 2007 update, so it is in this server's era. On by default.

## Phase 0: the Pit is open

- `lua/pankration_door.lua`: Gate: The Pit in Aht Urhgan Whitegate works again.
  Phoenix hides it because Phoenix does not run Pankration; this module loads after Phoenix and undoes that.
- `lua/pankration_zandjarl.lua`: Zandjarl trades Imperial coins for jettons at retail's rates (1 a bronze piece,
  10 a silver, 30 a mythril, 200 a gold), and, not retail, buys jettons back at half that rate with
  `!coins bronze|silver|mythril|gold [count]` said by him (2, 20, 60 or 400 jettons a coin, 1 to 99 coins at a time).

Nothing in the core scripts changes, and no C++ or SQL: a server restart is enough.

Tests: `luajit modules/custom/tests/test_pankration.lua <server root>`.

## Switch

On by default. The launcher's switch (Era page, "Pankration") puts `#` before the `pankration` line in
`modules/init.txt` when you turn it off, and takes it away again when you turn it on. By hand: the same edit, then
restart the server. With it off, the Pit door is closed again, as Phoenix has it.
