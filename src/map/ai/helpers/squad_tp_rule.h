/*
===========================================================================

  XI: Forever Offline (2026-12-04, Discord Jaymz: "THF SA/TA and MNK Berserk/Boost rules with TP >= 1000 almost never
  fire"): from 1000 TP a mate tries its weapon skill before any rule (gambits_container.cpp Tick: "Deal with TP skills
  before any gambits"), so a rule that waits for the mate's own TP (Self: TP >= 1000 -> Berserk) only ran on a pass where
  the weapon skill failed.

  Now a rule that reads the mate's own TP and could act right now (its conditions hold, not resting after its last use,
  its ability or spell ready) holds the weapon skill on that pass: the rules run in their order, the rule acts, and the
  weapon skill comes on a later pass. The hold has a cap (MaxHoldSeconds) so a rule that never really acts (a Sneak
  Attack waiting for its spot) cannot keep the weapon skill back for good.

  Pure rules (no game types): gambits_container.cpp and the tests.

===========================================================================
*/

#pragma once

#include <cstdint>

namespace squad::tprule
{

// the longest a ready TP rule may hold the weapon skill back, counted from the first pass it held it
inline constexpr uint32_t MaxHoldSeconds = 8;

// Does a condition read the mate's own TP? A TP condition (TP >= n, TP < n) with the subject "This mate", or with no
// subject on a rule whose target is the mate itself (Self, "Self -> its target").
constexpr auto ReadsOwnTp(const bool tpCondition, const bool hasSubject, const bool subjectSelf, const bool ruleOnSelf) -> bool
{
    if (!tpCondition)
    {
        return false;
    }

    return hasSubject ? subjectSelf : ruleOnSelf;
}

// Is the weapon skill held on this pass? readyTpRule: a rule that reads the mate's own TP could act now. holdSince: the
// time (s) of the first pass that held it (0: not holding); now: the time (s) now.
constexpr auto HoldsWeaponSkill(const bool readyTpRule, const uint32_t holdSince, const uint32_t now) -> bool
{
    if (!readyTpRule)
    {
        return false;
    }

    return holdSince == 0 || now < holdSince || now - holdSince < MaxHoldSeconds;
}

} // namespace squad::tprule
