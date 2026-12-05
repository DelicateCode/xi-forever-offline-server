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

// XI: Forever Offline: a squad mate shoots only with ammo for its bow or gun, and a covering piece's look
// (map/ai/helpers/squad_gear_rules.h).

#include "map/ai/helpers/squad_gear_rules.h"

#include <catch2/catch_test_macros.hpp>

using namespace squad::gear;

TEST_CASE("Squad: a bow or gun needs ammo of its kind")
{
    CHECK_FALSE(CanShoot(SkillArchery, 0));                 // bow, empty ammo slot (Discord Tetsu)
    CHECK(CanShoot(SkillArchery, SkillArchery));            // bow + arrows
    CHECK_FALSE(CanShoot(SkillArchery, SkillMarksmanship)); // bow + bullets
    CHECK_FALSE(CanShoot(SkillMarksmanship, 0));            // gun, empty ammo slot
    CHECK(CanShoot(SkillMarksmanship, SkillMarksmanship));  // gun + bullets, crossbow + bolts
    CHECK_FALSE(CanShoot(SkillArchery, SkillThrowing));     // a shuriken does not feed a bow
}

TEST_CASE("Squad: throwing needs no ammo")
{
    CHECK(CanShoot(SkillThrowing, 0));     // a boomerang
    CHECK(CanShoot(0, SkillThrowing));     // shuriken / darts with nothing in the ranged slot
    CHECK_FALSE(CanShoot(0, 0));           // nothing at all
    CHECK_FALSE(CanShoot(0, SkillArchery)); // arrows without a bow
    CHECK_FALSE(CanShoot(1, 0));           // not a ranged skill (an instrument has none: 0 anyway)
}

TEST_CASE("Squad bags level 3: which shots use up bag ammo")
{
    CHECK(UsesAmmo(SkillArchery, SkillArchery));               // bow + arrows
    CHECK(UsesAmmo(SkillMarksmanship, SkillMarksmanship));     // gun + bullets, crossbow + bolts
    CHECK(UsesAmmo(0, SkillThrowing));                         // shuriken / darts thrown from the ammo slot
    CHECK_FALSE(UsesAmmo(SkillThrowing, 0));                   // a boomerang in the ranged slot uses nothing
    CHECK_FALSE(UsesAmmo(SkillArchery, 0));                    // nothing to use
    CHECK_FALSE(UsesAmmo(SkillArchery, SkillMarksmanship));    // wrong kind: it does not shoot at all
    CHECK_FALSE(UsesAmmo(0, 0));                               // a jug, pet food or stats ammo: not counted
}

TEST_CASE("Squad bags level 3: never more shots than the bag holds")
{
    CHECK(AmmoToSpend(1, 12) == 1);
    CHECK(AmmoToSpend(3, 2) == 2); // Triple Shot with two arrows left
    CHECK(AmmoToSpend(2, 0) == 0);
    CHECK(AmmoToSpend(0, 5) == 0);
}

TEST_CASE("Squad bags level 3: the names of the bag copy vars (squad_bag_items.lua)")
{
    CHECK(std::string(BagCountedVar) == "SQUAD_BAG_ON");
    CHECK(BagItemVar(1179) == "SQUAD_BAG_1179"); // Shihei
    CHECK(BagItemVar(2974) == "SQUAD_BAG_2974"); // Trump Card
}

TEST_CASE("Squad: the look slots a covering piece takes")
{
    CHECK(CoverLookSlots(0, 1u << 4) == (1u << 4));                                   // a cloak: rslot head
    CHECK(CoverLookSlots((1u << 6) | (1u << 7) | (1u << 8), 1u << 7) == ((1u << 6) | (1u << 7) | (1u << 8))); // rslotlook first
    CHECK(CoverLookSlots(0, 0) == 0);                                                 // an ordinary piece
    CHECK(CoverLookSlots(0, (1u << 1) | (1u << 4)) == (1u << 4));                     // only head .. feet count for the look
}
