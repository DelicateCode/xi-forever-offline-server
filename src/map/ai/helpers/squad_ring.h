/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#pragma once

#include <cstdint>

// XI: Forever Offline (2026-11-30): the idle ring. While the player stands still out of a fight (squad.lua SQUAD_IDLEFUN
// keeps the player's local var SQUAD_RING in the future), squad mates stand on a ring around the player instead of in a
// follow line. The ring is laid out from where the player stood and faced when the still spell began (SQUAD_RING_X/Z,
// SQUAD_RING_ROT), so it stays put while the player turns. Each mate's radius (SQUAD_RING_R, yalms x 100) is chosen in
// Lua between MinRadius and MaxRadius for some variation. (r18) squad.lua now picks a loose group instead: each mate's
// own spot (SQUAD_RING_SX/SZ, see Decode) and facing (SQUAD_RING_FACE); the even ring is the fallback without them.
namespace squad::ring
{

constexpr float Pi            = 3.14159265f;
constexpr float MinRadius     = 2.5f;
constexpr float MaxRadius     = 4.0f;
constexpr float DefaultRadius = 2.5f;
constexpr float Arrive        = 0.7f; // yalms from the spot: there

// Offset (radians, from the player's facing; nearPosition's convention) of the spot of the mate at `index` among `count`
// mates. The count + 1 slots are spread evenly around the player and slot 0, straight ahead, is left free, so no mate
// stands between the player and the camera's view ahead.
constexpr auto Offset(uint8_t index, uint8_t count) -> float
{
    if (count == 0)
    {
        count = 1;
    }

    if (index >= count)
    {
        index = static_cast<uint8_t>(count - 1);
    }

    return 2.0f * Pi * static_cast<float>(index + 1) / static_cast<float>(count + 1);
}

// The radius kept in SQUAD_RING_R (yalms x 100): 0 = the default, else held between MinRadius and MaxRadius.
constexpr auto Radius(uint32_t hundredths) -> float
{
    if (hundredths == 0)
    {
        return DefaultRadius;
    }

    const float r = static_cast<float>(hundredths) / 100.0f;
    return r < MinRadius ? MinRadius : (r > MaxRadius ? MaxRadius : r);
}

// A coordinate kept in a local var by squad.lua: (v + 1000) x 100 (SQUAD_IDLEREST.enc).
constexpr auto Decode(uint32_t encoded) -> float
{
    return static_cast<float>(encoded) / 100.0f - 1000.0f;
}

} // namespace squad::ring
