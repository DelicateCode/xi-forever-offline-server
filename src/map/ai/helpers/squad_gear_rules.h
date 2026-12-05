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
#include <string>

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

// (2026-12-03, squad bags level 3, D4) does a shot use up the item in the ammo slot? A bow / crossbow / gun shoots its ammo,
// throwing ammo (shuriken, a pebble) is thrown itself; a throwing weapon in the ranged slot (boomerang, chakram) is not
// used up, as for a player (CBattleEntity::OnRangedAttack: rangedThrowing clears the ammo).
constexpr auto UsesAmmo(const uint8_t rangedSkill, const uint8_t ammoSkill) -> bool
{
    if (rangedSkill == SkillArchery || rangedSkill == SkillMarksmanship)
    {
        return ammoSkill == rangedSkill;
    }

    return rangedSkill == 0 && ammoSkill == SkillThrowing;
}

// How many of `wanted` shots / rounds may be spent when `left` are left in the bag: never more than are left.
constexpr auto AmmoToSpend(const uint32_t wanted, const uint32_t left) -> uint32_t
{
    return wanted < left ? wanted : left;
}

// The trust's local vars (squad_bag_gear.lua sets them when the mate is called at level 3; 0 / missing = not counted)
inline constexpr const char* AmmoCountedVar = "SQUAD_AMMO_BAG";  // 1 = this mate's ammo comes out of its bag
inline constexpr const char* AmmoLeftVar    = "SQUAD_AMMO_LEFT"; // how many are left in the bag

// (step 4) the other items a level-3 mate uses up: a copy of its bag's counts (squad_bag_items.lua I.arm)
inline constexpr const char* BagCountedVar = "SQUAD_BAG_ON"; // 1 = level 3: these come out of its bag

inline auto BagItemVar(const uint16_t itemId) -> std::string // "SQUAD_BAG_<item id>" = how many it has
{
    return "SQUAD_BAG_" + std::to_string(itemId);
}

// the look slots 4 (head) .. 8 (feet) as a bitmask of slot numbers
inline constexpr uint16_t LookSlots = (1u << 4) | (1u << 5) | (1u << 6) | (1u << 7) | (1u << 8);

constexpr auto CoverLookSlots(const uint16_t removeSlotLookId, const uint16_t removeSlotId) -> uint16_t
{
    return static_cast<uint16_t>((removeSlotLookId != 0 ? removeSlotLookId : removeSlotId) & LookSlots);
}

} // namespace squad::gear
