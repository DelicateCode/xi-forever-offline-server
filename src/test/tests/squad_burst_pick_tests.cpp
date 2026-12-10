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

// XI: Forever Offline: which spell "Magic burst" prefers, now that elemental Ninjutsu bursts too
// (map/ai/helpers/squad_burst_pick.h).

#include "map/ai/helpers/squad_burst_pick.h"

#include <catch2/catch_test_macros.hpp>

using squad::burst::Better;
using squad::burst::Candidate;

TEST_CASE("burst pick: elemental magic before Ninjutsu at the same resistance", "[squad][burst]")
{
    constexpr Candidate fire3{ 0, 1, 146, 3000 }; // Fire III
    constexpr Candidate katon{ 0, 0, 320, 1000 }; // Katon: Ichi (higher id, faster)
    static_assert(Better(fire3, katon));
    static_assert(!Better(katon, fire3));
    CHECK(Better(fire3, katon));
}

TEST_CASE("burst pick: the lower resistance first, even for Ninjutsu", "[squad][burst]")
{
    constexpr Candidate fireResisted{ 2, 1, 146, 3000 };
    constexpr Candidate raiton{ 0, 0, 329, 1000 }; // the other element of the window, resisted less
    CHECK(Better(raiton, fireResisted));
}

TEST_CASE("burst pick: within Ninjutsu the higher tier, then the faster cast", "[squad][burst]")
{
    constexpr Candidate ichi{ 0, 0, 320, 1000 };
    constexpr Candidate ni{ 0, 0, 321, 1500 };
    CHECK(Better(ni, ichi)); // Katon: Ni over Ichi
    CHECK(Better(Candidate{ 0, 0, 321, 1000 }, ni)); // same spell, faster
    CHECK_FALSE(Better(ni, ni));
}

TEST_CASE("burst pick: Banish, Holy and Drain only when no nuke fits", "[squad][burst]")
{
    // (2026-12-10, Discord Drekster) Fusion: the monster resists fire more than light, still Fire III over Banish II
    constexpr Candidate fire3{ 2, 1, 146, 2000, true };
    constexpr Candidate banish2{ -1, 1, 29, 1500, false };
    static_assert(Better(fire3, banish2));
    CHECK(Better(fire3, banish2));
    CHECK_FALSE(Better(banish2, fire3));
    // with no nuke, the better of the others as before
    constexpr Candidate banish{ -1, 1, 28, 1000, false };
    CHECK(Better(banish2, banish));
}
