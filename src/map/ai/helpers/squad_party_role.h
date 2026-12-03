/*
===========================================================================

  XI: Forever Offline (2026-12-01): a party member's roles for Gambits' Tank / Melee / Mage / Ranged targets and the
  Party role conditions.

  The squad stores a role in the local var SQUAD_ROLE (!squad partyrole, Gambits' Party roles):
    0         by main job (below);
    1 .. 4    one role, as before: 1 Tank, 2 Melee, 3 Mage, 4 Ranged (every value saved before this keeps its meaning);
    16 + mask several roles, the mask of RoleBit values (16 + Tank + Mage = 21). 16 alone (no box ticked) = by main job.
  By main job, each job has ONE role (the owner's choice, 2026-12-01): PLD and RUN Tank; WHM, BLM, RDM, BRD, SMN, BLU, SCH,
  GEO Mage; RNG and COR Ranged; every other job Melee. Before, the engine's own job lists overlapped (PLD Tank + Melee, RUN
  Tank + Melee + Mage, BLU Melee + Mage), so a "Melee" song reached the paladin and a "Mage" rule fired on a rune fencer.

===========================================================================
*/

#pragma once

#include <cstdint>

namespace squad::partyrole
{

inline constexpr uint8_t Tank   = 1;
inline constexpr uint8_t Melee  = 2;
inline constexpr uint8_t Mage   = 4;
inline constexpr uint8_t Ranged = 8;
// (2026-12-03, Discord Zariyah / Kupo Nut; the owner: "a role for the healer is reasonable") Healer: the fifth bit. It fits the
// stored values without changing any saved one: one role 5 = Healer; several = 16 + mask, now 17 .. 47 (Healer alone: 32).
inline constexpr uint8_t Healer = 16;
inline constexpr uint8_t All    = Tank | Melee | Mage | Ranged | Healer;

inline constexpr uint32_t MultiBase = 16; // SQUAD_ROLE = MultiBase + mask

// the role of a main job (xi::Job numbers: 1 WAR .. 22 RUN); 0 for no job. One role each, except the White Mage: Mage, as
// before (songs and rules "for a Mage" still reach it), and Healer.
constexpr auto ByJob(const uint8_t job) -> uint8_t
{
    switch (job)
    {
        case 7:  // PLD
        case 22: // RUN
            return Tank;
        case 3: // WHM
            return Mage | Healer;
        case 4:  // BLM
        case 5:  // RDM
        case 10: // BRD
        case 15: // SMN
        case 16: // BLU
        case 20: // SCH
        case 21: // GEO
            return Mage;
        case 11: // RNG
        case 17: // COR
            return Ranged;
        default:
            return job >= 1 && job <= 22 ? Melee : 0;
    }
}

// the roles a member has: its stored SQUAD_ROLE, else its main job's
constexpr auto RolesOf(const uint32_t stored, const uint8_t job) -> uint8_t
{
    if (stored > MultiBase && stored <= MultiBase + All)
    {
        return static_cast<uint8_t>(stored - MultiBase);
    }

    switch (stored)
    {
        case 1:
            return Tank;
        case 2:
            return Melee;
        case 3:
            return Mage;
        case 4:
            return Ranged;
        case 5:
            return Healer; // (2026-12-03)
        default:
            return ByJob(job); // (0, 16 = nothing ticked, or a value this engine does not know)
    }
}

constexpr auto Has(const uint32_t stored, const uint8_t job, const uint8_t bit) -> bool
{
    return (RolesOf(stored, job) & bit) != 0;
}

} // namespace squad::partyrole
