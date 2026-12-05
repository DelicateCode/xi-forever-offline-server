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

// XI: Forever Offline (2026-12-04 Discord batch): an enemy-only spell from a Self rule (squad_spell_target.h), the rules that
// read the mate's own TP before its weapon skill (squad_tp_rule.h) and a Behind mate that holds still under hate
// (squad_position.h HoldsWhileHated).

#include "map/ai/helpers/squad_position.h"
#include "map/ai/helpers/squad_spell_target.h"
#include "map/ai/helpers/squad_tp_rule.h"

#include <catch2/catch_test_macros.hpp>

TEST_CASE("Squad spell target: an enemy-only spell on a Self rule goes to the enemy")
{
    using namespace squad::spelltarget;
    // Fire from "Self: MP >= 50% -> Best nuke" (Discord Hyperion): to the mate's enemy, never the mate itself
    CHECK(ForEnemyOnly(true, false, true) == Aim::ToEnemy);
    // no enemy of its own: not cast
    CHECK(ForEnemyOnly(true, false, false) == Aim::Refuse);
    // already on a monster: kept
    CHECK(ForEnemyOnly(true, true, true) == Aim::Keep);
    // a Cure, a buff or a spell that can go on both: kept, whatever the target
    CHECK(ForEnemyOnly(false, false, true) == Aim::Keep);
    CHECK(ForEnemyOnly(false, false, false) == Aim::Keep);
}

TEST_CASE("Squad TP rules: which conditions read the mate's own TP")
{
    using namespace squad::tprule;
    CHECK(ReadsOwnTp(true, false, false, true));   // Self: TP >= 1000 -> Berserk
    CHECK(ReadsOwnTp(true, true, true, false));    // Enemy: This mate TP >= 1000 -> Sneak Attack
    CHECK_FALSE(ReadsOwnTp(true, false, false, false)); // Enemy: TP >= 1000 (the enemy's TP)
    CHECK_FALSE(ReadsOwnTp(true, true, false, true));   // subject: the enemy's target
    CHECK_FALSE(ReadsOwnTp(false, false, false, true)); // Self: HP < 50%
}

TEST_CASE("Squad TP rules: the weapon skill waits for a ready rule, at most MaxHoldSeconds")
{
    using namespace squad::tprule;
    CHECK_FALSE(HoldsWeaponSkill(false, 0, 100));
    CHECK(HoldsWeaponSkill(true, 0, 100));                       // first pass
    CHECK(HoldsWeaponSkill(true, 100, 100 + MaxHoldSeconds - 1)); // still within the cap
    CHECK_FALSE(HoldsWeaponSkill(true, 100, 100 + MaxHoldSeconds)); // the cap: the weapon skill goes
    CHECK(HoldsWeaponSkill(true, 200, 100));                       // a clock that went back: hold
}

TEST_CASE("Squad position: a Behind or TA partner mate under hate holds still within reach")
{
    using namespace squad::position;
    CHECK(HoldsWhileHated(Behind, true, 3.0f, 4.0f));
    CHECK(HoldsWhileHated(TaPartner, true, 3.0f, 4.0f));
    CHECK_FALSE(HoldsWhileHated(Behind, false, 3.0f, 4.0f)); // the enemy is on someone else: its spot behind
    CHECK_FALSE(HoldsWhileHated(Behind, true, 6.0f, 4.0f));  // out of reach: it closes in
    CHECK_FALSE(HoldsWhileHated(Normal, true, 3.0f, 4.0f));  // Normal: as before
    CHECK_FALSE(HoldsWhileHated(WithYou, true, 3.0f, 4.0f)); // With you keeps its spot next to the player
}
