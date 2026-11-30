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

// XI: Forever Offline: a Rule Set rule whose action is a Blood Pact (map/ai/helpers/squad_pact_rule.h).

#include "map/ai/helpers/gambits_support.h"
#include "map/ai/helpers/squad_pact_rule.h"

#include <catch2/catch_test_macros.hpp>

using namespace squad::pactrule;

TEST_CASE("pact rule: only a squad Summoner asks for a pact", "[squad][pact]")
{
    CHECK(MayAsk(true, SummonerJob));
    CHECK_FALSE(MayAsk(true, 4));            // a squad Black Mage
    CHECK_FALSE(MayAsk(false, SummonerJob)); // a Summoner trust that is not a squad mate (Shantotto's friends ...)
}

TEST_CASE("pact rule: out of combat never on a monster", "[squad][pact]")
{
    CHECK(AllowedOutOfCombat(true, false));  // "Party: Out of combat -> Earthen Ward"
    CHECK_FALSE(AllowedOutOfCombat(true, true));
    CHECK(AllowedOutOfCombat(false, true));  // in a fight: Claw on the enemy
}

TEST_CASE("pact rule: taken on = the rule is done, but the mate's turn stays free", "[squad][pact]")
{
    constexpr auto taken = AfterRequest(true);
    static_assert(taken.executed && !taken.usesTurn);
    constexpr auto refused = AfterRequest(false);
    static_assert(!refused.executed && !refused.usesTurn); // (refused: the next rule is tried)
    CHECK(taken.executed);
    CHECK_FALSE(refused.executed);
}

TEST_CASE("pact rule: an \"Out of combat\" pact rule runs between fights", "[squad][pact]")
{
    using namespace gambits::support;
    // the pact counts as an ability (gambits_container.cpp IsSupportGambit)
    CHECK(IsOutOfCombatRule(TargetParty, true, 1, 0, 1));
    CHECK_FALSE(IsOutOfCombatRule(TargetParty, false, 1, 0, 1));
}
