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

// XI: Forever Offline (2026-11-30, the owner: "Blood Pacts handled like ordinary Rule Set rules"): a Rule Set rule whose action is
// a Blood Pact (G_REACTION::PACT). The squad Summoner's avatar uses the pact, not the mate, and it may first need its avatar
// summoned or switched (paid with MP). So the engine does not use it: it asks squad_summoner.lua (listener SQUAD_PACT_REQUEST on
// the mate: target, pact ability id, rule index), which takes it on as an intent of its planner (summon, switch, MP, timers,
// retries) and answers at once in the mate's local var SQUAD_PACT_ACCEPTED (1 = taken on, or already on its way).
//  - Only a squad mate whose main job is Summoner may ask; for anyone else the action cannot run.
//  - Out of combat (an "Out of combat" pact rule) never a pact on a monster.
//  - Taken on: the rule counts as done (its "then wait" starts), but the mate's own turn is not used up: the avatar acts, so a
//    later rule may still cure, nuke or swing on the same pass. Refused: the rule did nothing and the next one is tried.
// Free of engine types so it can be unit tested on its own (src/test/tests/squad_pact_rule_tests.cpp).
namespace squad::pactrule
{

constexpr int SummonerJob = 15; // xi::Job::SMN

// whether the mate may ask for a pact at all
constexpr auto MayAsk(const bool squadMate, const int mainJob) -> bool
{
    return squadMate && mainJob == SummonerJob;
}

// out of combat: a pact on a monster is never asked for
constexpr auto AllowedOutOfCombat(const bool outOfCombatPass, const bool aimIsMonster) -> bool
{
    return !outOfCombatPass || !aimIsMonster;
}

// what the rule's pass does after the request: done (its retry starts), and whether the mate's turn was used up
struct Outcome
{
    bool executed = false;
    bool usesTurn = false;
};

constexpr auto AfterRequest(const bool accepted) -> Outcome
{
    return Outcome{ .executed = accepted, .usesTurn = false };
}

} // namespace squad::pactrule
