# Ballista on demand

Player against player matches you can start whenever you like. Bot players fill both sides, and real players can take
a bot's place at any time.

## Playing

1. Type `!pvp`, or talk to a Pursuivant (Ru'Lude Gardens, Port Bastok, Windurst Waters, Northern San d'Oria, Aht Urhgan
   Whitegate) and pick **Play now with bots**.
2. Pick the side size, the level cap and the length, then **Start**. You are sent to Diorama Abdhaljs-Ghelsba.
3. One minute of briefing, then the match:
   - `/quarry` digs. You find petras and temporary items, petras mostly away from the rook.
   - Knocking out someone from the other side gives you and the teammates near you Gate Breach.
   - With petras and Gate Breach, use the rook from within five yalms to score. It stands halfway between the camps. One throw takes up to five petras.
   - Knocked out, you get up where you fell after 30 seconds, 15 more each time. Return to camp resets that wait. The petras you hold are lost.
   - `/sprint` runs faster for ten seconds, but not while you carry petras.
4. After the result you are paid and sent back where you came from.

Others join with `!pvp` and pick a side. A full side gives up its least useful bot. `!pvp` in a match lets you leave;
you cannot come back to the same match.

Your own squad waits where it is until you are back. A knock-out in a match costs no experience, and does not count
for Steel, Silver or permadeath characters.

## Bots

A match takes bot players who are free: in no party, no fight and no battlefield, and nobody's squad mate. With a level cap
it takes bots at the cap or over, down to ten levels under it. Without one it takes bots within ten levels of you. When too few
are free, the match is smaller and you are told.

Half of each side hunts, half digs. They follow the engine's rules and waiting times, like you. Every distance and
time they use is in `lua/ballista_data.lua`.

## Rewards

All in `lua/ballista_data.lua`:

- Ballista Points: 2 for each petra scored and 2 for each knock-out (the same player counts once in five minutes), then
  60 for a win or 30 for a loss or a draw. You can hold 2,000.
- Experience: 300 to 500 for a 30 minute match by level, as on retail, and a share of it for a shorter one.

## Files

| File | What it does |
| --- | --- |
| `lua/ballista_data.lua` | every number you may want to change |
| `lua/ballista_match.lua` | one match from start to end, travel, rewards |
| `lua/ballista_bots.lua` | picking bots and how they play |
| `lua/ballista_menu.lua` | `!pvp` and the Pursuivants' menu |

The match engine (scheduled matches, petras, quarry, rooks, Gate Breach) is zach2good's Conflict system, built on work
by InoUno and the Eden development team, under the GPLv3: `scripts/globals/conflict` and `src/map/conflict_*`.
