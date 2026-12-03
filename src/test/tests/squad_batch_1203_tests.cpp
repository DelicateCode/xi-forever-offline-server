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

// XI: Forever Offline (2026-12-03 Discord batch): a squad wyvern's breath rules (squad_wyvern.h), the party role Healer
// (squad_party_role.h) and the position With you (squad_position.h).

#include "map/ai/helpers/squad_party_role.h"
#include "map/ai/helpers/squad_position.h"
#include "map/ai/helpers/squad_wyvern.h"

#include <catch2/catch_test_macros.hpp>
#include <cmath>

TEST_CASE("Squad wyvern: what the dragoon's support job makes of it")
{
    using namespace squad::wyvern;
    CHECK(KindOf(1, 8) == Kind::Offensive);  // DRG/WAR (Discord Josh): no healing breath
    CHECK(KindOf(3, 8) == Kind::Defensive);  // DRG/WHM
    CHECK(KindOf(15, 8) == Kind::Defensive); // DRG/SMN
    CHECK(KindOf(7, 8) == Kind::Multi);      // DRG/PLD
    CHECK(KindOf(3, 0) == Kind::Offensive);  // a support job not unlocked yet
    CHECK(HealDivisor(Kind::Offensive) == 0);
    CHECK(HealDivisor(Kind::Defensive) == 3);
    CHECK(HealDivisor(Kind::Multi) == 4);
}

TEST_CASE("Squad wyvern: the healing breath of the master's level")
{
    using namespace squad::wyvern;
    CHECK(HealingTier(16) == 1); // Healing Breath III at 16 was the bug
    CHECK(HealingTier(20) == 2);
    CHECK(HealingTier(39) == 2);
    CHECK(HealingTier(40) == 3);
    CHECK(HealingTier(80) == 4);
    CHECK(BreathTier("healing_breath") == 1);
    CHECK(BreathTier("healing_breath_iii") == 3);
    CHECK(BreathTier("remove_poison") == 0);
}

TEST_CASE("Squad party role Healer: stored values and the White Mage")
{
    namespace pr = squad::partyrole;
    CHECK(pr::RolesOf(0, 3) == (pr::Mage | pr::Healer)); // a WHM by job
    CHECK(pr::RolesOf(0, 4) == pr::Mage);                // a BLM: Mage only
    CHECK(pr::RolesOf(5, 1) == pr::Healer);              // one role: 5
    CHECK(pr::RolesOf(pr::MultiBase + pr::Mage + pr::Healer, 1) == (pr::Mage | pr::Healer)); // 36
    CHECK(pr::RolesOf(pr::MultiBase + pr::Healer, 1) == pr::Healer);                         // 32
    CHECK(pr::RolesOf(21, 1) == (pr::Tank | pr::Mage));  // a value saved before (16 + 1 + 4) keeps its meaning
    CHECK(pr::RolesOf(48, 1) == pr::Melee);              // unknown: by job
    CHECK(pr::Has(0, 3, pr::Healer));
    CHECK_FALSE(pr::Has(0, 7, pr::Healer));
}

TEST_CASE("Squad position With you: spots next to the player")
{
    namespace sp = squad::position;
    const auto a = sp::WithYouSpot(10.0f, 20.0f, 0.0f, 0);
    const auto b = sp::WithYouSpot(10.0f, 20.0f, 0.0f, 1);
    CHECK(std::fabs(std::hypot(a.x - 10.0f, a.z - 20.0f) - sp::WithYouRadius) < 0.01f);
    CHECK(std::fabs(std::hypot(b.x - 10.0f, b.z - 20.0f) - sp::WithYouRadius) < 0.01f);
    CHECK(std::hypot(a.x - b.x, a.z - b.z) > 1.0f); // two mates do not share a spot
    CHECK(a.x < 10.0f);                              // facing +x: the first spot is behind the player
}
