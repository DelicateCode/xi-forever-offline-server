/*
===========================================================================

  XI: Forever Offline (2026-12-02, Discord Tetsu): two of a player's gear rules for squad mates.

  CanShoot: a ranged attack needs what a player needs (CRangeState::CanUseRangedAttack): a throwing weapon (boomerang, or
  throwing ammo with nothing in the ranged slot), or a bow / crossbow / gun WITH ammo of its kind in the ammo slot.
  Squad mates shot a bow or gun with an empty ammo slot. Skills: xi::SkillType Archery 25, Marksmanship 26, Throwing 27;
  0 = nothing (a squad mate's stand-in weapon has no skill).

  CoverLookSlots: the appearance slots (head 4 .. feet 8) a worn piece covers, as charutils draws them for a player:
  rslotlook when the item has it, else rslot (a cloak covers the head: the head shows the cloak's model).

===========================================================================
*/

#pragma once

#include <cstdint>

namespace squad::gear
{

inline constexpr uint8_t SkillArchery      = 25;
inline constexpr uint8_t SkillMarksmanship = 26;
inline constexpr uint8_t SkillThrowing     = 27;

constexpr auto CanShoot(const uint8_t rangedSkill, const uint8_t ammoSkill) -> bool
{
    if (rangedSkill == SkillThrowing)
    {
        return true;
    }

    if (rangedSkill == SkillArchery || rangedSkill == SkillMarksmanship)
    {
        return ammoSkill == rangedSkill;
    }

    return rangedSkill == 0 && ammoSkill == SkillThrowing;
}

// the look slots 4 (head) .. 8 (feet) as a bitmask of slot numbers
inline constexpr uint16_t LookSlots = (1u << 4) | (1u << 5) | (1u << 6) | (1u << 7) | (1u << 8);

constexpr auto CoverLookSlots(const uint16_t removeSlotLookId, const uint16_t removeSlotId) -> uint16_t
{
    return static_cast<uint16_t>((removeSlotLookId != 0 ? removeSlotLookId : removeSlotId) & LookSlots);
}

} // namespace squad::gear
