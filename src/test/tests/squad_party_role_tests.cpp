/*
===========================================================================

  XI: Forever Offline (2026-12-01): a party member's roles (squad_party_role.h): one role per main job, the stored single
  roles 1-4 as before, and several roles (16 + mask).

===========================================================================
*/

#include "map/ai/helpers/squad_party_role.h"

#include <catch2/catch_test_macros.hpp>

using namespace squad::partyrole;

namespace
{
constexpr uint8_t WAR = 1, WHM = 3, PLD = 7, BRD = 10, RNG = 11, NIN = 13, BLU = 16, COR = 17, PUP = 18, RUN = 22;
} // namespace

TEST_CASE("One role per main job (the owner's choice)")
{
    CHECK(ByJob(PLD) == Tank);
    CHECK(ByJob(RUN) == Tank); // (before: Tank + Melee + Mage)
    CHECK(ByJob(BLU) == Mage); // (before: Melee + Mage)
    CHECK(ByJob(WHM) == (Mage | Healer)); // (2026-12-03: WHM is also the Healer, squad_party_role.h ByJob)
    CHECK(ByJob(BRD) == Mage);
    CHECK(ByJob(RNG) == Ranged);
    CHECK(ByJob(COR) == Ranged);
    CHECK(ByJob(WAR) == Melee);
    CHECK(ByJob(NIN) == Melee);
    CHECK(ByJob(PUP) == Melee);
    CHECK(ByJob(0) == 0);
    CHECK_FALSE(Has(0, PLD, Melee)); // (a paladin no longer gets the Melee songs by job)
}

TEST_CASE("A stored single role keeps its meaning")
{
    CHECK(RolesOf(1, WHM) == Tank);
    CHECK(RolesOf(2, WHM) == Melee);
    CHECK(RolesOf(3, WAR) == Mage);
    CHECK(RolesOf(4, WAR) == Ranged);
    CHECK(RolesOf(0, RUN) == Tank);
}

TEST_CASE("Several roles: 16 + mask; nothing ticked = by job")
{
    CHECK(RolesOf(MultiBase + (Tank | Mage), RUN) == (Tank | Mage));
    CHECK(Has(MultiBase + (Tank | Mage), RUN, Tank));
    CHECK(Has(MultiBase + (Tank | Mage), RUN, Mage));
    CHECK_FALSE(Has(MultiBase + (Tank | Mage), RUN, Melee));
    CHECK(RolesOf(MultiBase + All, WAR) == All);
    CHECK(RolesOf(MultiBase, BLU) == Mage);         // (16 alone: by job)
    CHECK(RolesOf(MultiBase + All + 1, WAR) == Melee); // (a value this engine does not know: by job)
    CHECK(RolesOf(7, WAR) == Melee);                  // (5-15 are not used: by job)
}
