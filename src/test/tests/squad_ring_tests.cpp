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

// XI: Forever Offline (2026-11-30): the idle ring's layout in map/ai/helpers/squad_ring.h.

#include "map/ai/helpers/squad_ring.h"

#include <catch2/catch_test_macros.hpp>

#include <cmath>

namespace
{
using namespace squad::ring;

auto approx(float a, float b) -> bool
{
    return std::fabs(a - b) < 0.001f;
}
} // namespace

TEST_CASE("Squad ring: the spot straight ahead stays free", "[squad][ring]")
{
    for (uint8_t count = 1; count <= 5; ++count)
    {
        for (uint8_t i = 0; i < count; ++i)
        {
            const float o = Offset(i, count);
            CHECK(o > 0.1f);
            CHECK(o < 2.0f * Pi - 0.1f);
        }
    }
}

TEST_CASE("Squad ring: mates are spread evenly, in party order", "[squad][ring]")
{
    // five mates: six slots of 60 degrees, the first (ahead) free
    CHECK(approx(Offset(0, 5), Pi / 3.0f));
    CHECK(approx(Offset(4, 5), 5.0f * Pi / 3.0f));
    for (uint8_t i = 1; i < 5; ++i)
    {
        CHECK(approx(Offset(i, 5) - Offset(i - 1, 5), Pi / 3.0f));
    }

    // one mate: right behind the player
    CHECK(approx(Offset(0, 1), Pi));
    // two mates: behind-left and behind-right, symmetric
    CHECK(approx(Offset(0, 2) + Offset(1, 2), 2.0f * Pi));
}

TEST_CASE("Squad ring: a bad index or count never leaves the ring", "[squad][ring]")
{
    CHECK(approx(Offset(0, 0), Pi));
    CHECK(approx(Offset(9, 3), Offset(2, 3)));
}

TEST_CASE("Squad ring: the radius kept by squad.lua", "[squad][ring]")
{
    CHECK(approx(Radius(0), DefaultRadius));
    CHECK(approx(Radius(250), 2.5f));
    CHECK(approx(Radius(325), 3.25f));
    CHECK(approx(Radius(400), 4.0f));
    CHECK(approx(Radius(100), MinRadius));
    CHECK(approx(Radius(2000), MaxRadius));
}

TEST_CASE("Squad ring: coordinates kept by squad.lua", "[squad][ring]")
{
    CHECK(approx(Decode(100000), 0.0f));
    CHECK(approx(Decode(87550), -124.5f));
    CHECK(approx(Decode(112345), 123.45f));
}
