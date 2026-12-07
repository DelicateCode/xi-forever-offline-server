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

#pragma once

#include "common/timer.h"

#include <chrono>
#include <functional>

class CBattleEntity;
class CSpell;

namespace gambits::stepin
{

using namespace std::chrono_literals;

// XI: Forever Offline (unified gambits, review #68 S3): the area-buff step-in, one decision for a squad mate (CTrustController)
// and a character the gambit engine runs (gambit_char_controller.cpp). A spell that helps everyone around its caster
// (Protectra, Shellra, the Bar spells; not songs) waits out of a fight while the leader, or a party member near the leader,
// stands outside it; the caster walks in and the party closes up around the leader (the leader's SQUAD_GATHER). It is cast
// once everyone stands inside it, or after WaitFor, from wherever the caster stands. In a fight there is no step-in.

constexpr float LeaderFar    = 40.0f; // yalms: a leader farther away (or in another area) ends the step-in
constexpr float MemberNear   = 25.0f; // yalms: a member farther from the leader (left behind) is not waited for
constexpr auto  MasterStill  = 3s;    // "Out of combat" rules wait until the leader stood still this long
constexpr int   GatherOnHold = 5;     // seconds of SQUAD_GATHER when the spell is first held back
constexpr int   GatherOnWalk = 4;     // seconds of SQUAD_GATHER renewed while the caster walks in

// true for a spell that spreads from its caster and is cast on the caster itself
auto IsAreaSelfSpell(const CSpell* PSpell, const CBattleEntity* PTarget, const CBattleEntity* PCaster) -> bool;

// after this long the spell is cast from where the caster stands (4 s if a fight began meanwhile, else 7 s)
auto WaitFor(bool fighting) -> timer::duration;

// the leader inside the spell and, out of a fight, every member forMembers names that is near the leader, alive, not
// fighting and not pulling (each body lists its own members: a mate the squad's other mates, a character its party)
auto Covers(const CBattleEntity* PCaster, const CBattleEntity* PLeader, float radius, const std::function<void(const std::function<void(const CBattleEntity*)>&)>& forMembers) -> bool;

// the party closes up around the leader for the next `seconds` (squad mates and bots read SQUAD_GATHER)
void Gather(CBattleEntity* PLeader, int seconds);

} // namespace gambits::stepin
