/*
===========================================================================

  XI: Forever Offline (2026-12-03, Discord Josh: a squad DRG/WAR's wyvern used Healing Breath III at level 16): a squad
  mate's wyvern follows the player's wyvern rules (scripts/globals/pets/wyvern.lua). A squad mate's pet is run as a monster
  that picks at random from its skill list, which holds every Healing Breath tier and the Remove breaths.

  KindOf: what the master's support job makes of the wyvern (wyvern.lua wyvernTypes): a mage-type support job (WHM, BLM,
  RDM, SMN, BLU, SCH, GEO) makes it defensive (healing breaths for the party below 1/3 HP, the Remove breaths), PLD, DRK,
  BRD, NIN and RUN make it "multi" (healing breaths for the party below 1/4 HP, and the damage breaths), every other job
  offensive (damage breaths only). No support job (level 0): offensive.
  HealingTier: Healing Breath II from level 20, III from 40, IV from 80 (the master's level).
  BreathTier: the tier a skill name stands for ("healing_breath" 1, "_ii" 2, "_iii" 3, "_iv" 4; 0 = not a healing breath).

===========================================================================
*/

#pragma once

#include <cstdint>
#include <string_view>

namespace squad::wyvern
{

enum class Kind : uint8_t
{
    Offensive = 0,
    Defensive = 1,
    Multi     = 2,
};

// xi::Job numbers: 1 WAR .. 22 RUN
constexpr auto KindOf(const uint8_t subJob, const uint8_t subLevel) -> Kind
{
    if (subLevel == 0)
    {
        return Kind::Offensive;
    }

    switch (subJob)
    {
        case 3:  // WHM
        case 4:  // BLM
        case 5:  // RDM
        case 15: // SMN
        case 16: // BLU
        case 20: // SCH
        case 21: // GEO
            return Kind::Defensive;
        case 7:  // PLD
        case 8:  // DRK
        case 10: // BRD
        case 13: // NIN
        case 22: // RUN
            return Kind::Multi;
        default:
            return Kind::Offensive;
    }
}

constexpr auto HealingTier(const uint8_t masterLevel) -> uint8_t
{
    return masterLevel >= 80 ? 4 : masterLevel >= 40 ? 3 : masterLevel >= 20 ? 2 : 1;
}

// the HP share (1 / divisor) a member must be at or below for a healing breath; 0 = never
constexpr auto HealDivisor(const Kind kind) -> int
{
    return kind == Kind::Defensive ? 3 : kind == Kind::Multi ? 4 : 0;
}

constexpr auto BreathTier(const std::string_view name) -> uint8_t
{
    if (name == "healing_breath")
    {
        return 1;
    }
    if (name == "healing_breath_ii")
    {
        return 2;
    }
    if (name == "healing_breath_iii")
    {
        return 3;
    }
    if (name == "healing_breath_iv")
    {
        return 4;
    }
    return 0;
}

} // namespace squad::wyvern
