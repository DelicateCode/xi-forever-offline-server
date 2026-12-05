/*
===========================================================================

  XI: Forever Offline (2026-12-04, Discord Hyperion: "a damage spell of my RDM draws on himself ... and also hits the
  caster"): a spell from a rule whose target is the mate itself or a party member ("Self: MP >= 50% -> Best nuke") was
  cast on that target, whatever the spell: Fire on the mate itself ("Quinn casts Fire. Quinn takes 59 points of damage"),
  Paralyze on itself. A player cannot do that, and the rules' job abilities already go to the enemy
  (gambits_container.cpp: "enemy abilities (Provoke, Shield Bash) to the enemy").

  ForEnemyOnly: a spell that can only go on an enemy, aimed at something that is not one, goes to the mate's own enemy;
  with none, it is not cast. Everything else keeps its target. Pure rules (no game types): trust_controller.cpp Cast and
  the tests.

===========================================================================
*/

#pragma once

#include <cstdint>

namespace squad::spelltarget
{

enum class Aim : uint8_t
{
    Keep,    // the target the rule gave
    ToEnemy, // the mate's own enemy (its battle target)
    Refuse,  // not cast: an enemy spell with no enemy to go to
};

// enemyOnly: the spell's valid targets hold the enemy flag and none of self / player / party / alliance / NPC
// targetIsFoe: the rule's target is a monster; hasEnemy: the mate has a living enemy of its own
constexpr auto ForEnemyOnly(const bool enemyOnly, const bool targetIsFoe, const bool hasEnemy) -> Aim
{
    if (!enemyOnly || targetIsFoe)
    {
        return Aim::Keep;
    }

    return hasEnemy ? Aim::ToEnemy : Aim::Refuse;
}

} // namespace squad::spelltarget
