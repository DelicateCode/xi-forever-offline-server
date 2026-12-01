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

// XI: Forever Offline: the Phantom Roll conditions of a squad Corsair's Rule Set (map/ai/helpers/squad_roll_pick.h).

#include "map/ai/helpers/squad_roll_pick.h"

#include <catch2/catch_test_macros.hpp>

using squad::roll::Check;
using squad::roll::Matches;
using squad::roll::NumbersOf;

namespace
{
constexpr uint16_t ChaosRoll    = 105;
constexpr uint16_t CorsairsRoll = 114;
constexpr uint16_t SamuraiRoll  = 109;
constexpr uint16_t NotARoll     = 123; // Double-Up
} // namespace

TEST_CASE("Lucky and unlucky numbers of the rolls")
{
    CHECK(NumbersOf(ChaosRoll).lucky == 4);
    CHECK(NumbersOf(ChaosRoll).unlucky == 8);
    CHECK(NumbersOf(CorsairsRoll).lucky == 5);
    CHECK(NumbersOf(CorsairsRoll).unlucky == 9);
    CHECK(NumbersOf(SamuraiRoll).lucky == 2);
    CHECK(NumbersOf(SamuraiRoll).unlucky == 6);
    CHECK(NumbersOf(NotARoll).lucky == 0);
    CHECK(NumbersOf(NotARoll).unlucky == 0);
}

TEST_CASE("Roll below a number")
{
    CHECK(Matches(Check::Below, ChaosRoll, 1, 9));
    CHECK(Matches(Check::Below, ChaosRoll, 8, 9));
    CHECK_FALSE(Matches(Check::Below, ChaosRoll, 9, 9));
    CHECK_FALSE(Matches(Check::Below, ChaosRoll, 10, 9));
    CHECK(Matches(Check::Below, ChaosRoll, 10, 11));
    CHECK_FALSE(Matches(Check::Below, ChaosRoll, 11, 11)); // (11 is the best a roll can be)
    CHECK_FALSE(Matches(Check::Below, ChaosRoll, 12, 11)); // (a bust is no roll)
    CHECK_FALSE(Matches(Check::Below, ChaosRoll, 0, 9));   // (no roll)
    CHECK(Matches(Check::Below, NotARoll, 3, 9));           // (the number needs no table)
}

TEST_CASE("Roll below its lucky number")
{
    CHECK(Matches(Check::BelowLucky, ChaosRoll, 1, 0));
    CHECK(Matches(Check::BelowLucky, ChaosRoll, 3, 0));
    CHECK_FALSE(Matches(Check::BelowLucky, ChaosRoll, 4, 0)); // (lucky: stop)
    CHECK_FALSE(Matches(Check::BelowLucky, ChaosRoll, 5, 0)); // (past it: stop)
    CHECK(Matches(Check::BelowLucky, CorsairsRoll, 4, 0));
    CHECK_FALSE(Matches(Check::BelowLucky, CorsairsRoll, 5, 0));
    CHECK_FALSE(Matches(Check::BelowLucky, SamuraiRoll, 2, 0));
    CHECK(Matches(Check::BelowLucky, SamuraiRoll, 1, 0));
    CHECK_FALSE(Matches(Check::BelowLucky, NotARoll, 1, 0));
}

TEST_CASE("Roll is unlucky")
{
    CHECK(Matches(Check::Unlucky, ChaosRoll, 8, 0));
    CHECK_FALSE(Matches(Check::Unlucky, ChaosRoll, 7, 0));
    CHECK_FALSE(Matches(Check::Unlucky, ChaosRoll, 4, 0));
    CHECK(Matches(Check::Unlucky, CorsairsRoll, 9, 0));
    CHECK(Matches(Check::Unlucky, SamuraiRoll, 6, 0));
    CHECK_FALSE(Matches(Check::Unlucky, NotARoll, 8, 0));
    CHECK_FALSE(Matches(Check::Unlucky, ChaosRoll, 12, 0));
}

TEST_CASE("Roll is / is not its lucky number (2026-12-01, Discord Syfin)")
{
    CHECK(Matches(Check::Lucky, ChaosRoll, 4, 0));
    CHECK_FALSE(Matches(Check::Lucky, ChaosRoll, 3, 0));
    CHECK(Matches(Check::Lucky, CorsairsRoll, 5, 0));
    CHECK_FALSE(Matches(Check::Lucky, NotARoll, 4, 0));
    CHECK_FALSE(Matches(Check::Lucky, ChaosRoll, 0, 0)); // (no roll)

    // "Roll below 6 + not lucky": Double-Up on 1-3 and 5, stop on 4
    CHECK(Matches(Check::NotLucky, ChaosRoll, 3, 0));
    CHECK(Matches(Check::NotLucky, ChaosRoll, 5, 0));
    CHECK_FALSE(Matches(Check::NotLucky, ChaosRoll, 4, 0));
    CHECK_FALSE(Matches(Check::NotLucky, ChaosRoll, 0, 0));  // (no roll: false, so no Double-Up)
    CHECK_FALSE(Matches(Check::NotLucky, ChaosRoll, 12, 0)); // (bust)
    CHECK_FALSE(Matches(Check::NotLucky, NotARoll, 3, 0));
}
