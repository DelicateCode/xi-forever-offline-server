/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#pragma once

#include <cstdint>

// XI: Forever Offline (2026-11-30, squad Corsair Gambits): the Phantom Roll conditions of a Rule Set, so a squad Corsair can
// Double-Up the way a player does: "Roll below 9 -> Double-Up", "Roll below its lucky number -> Double-Up", "Roll is unlucky ->
// Double-Up". The roll is the one the Double-Up chance (DOUBLE_UP_CHANCE) is for; its total is that roll effect's sub power
// (scripts/globals/job_utils/corsair.lua corsairSetup / applyCorsairEffect). Pure, so Catch2 tests it without the game.
namespace squad::roll
{

struct Numbers
{
    uint8_t lucky   = 0;
    uint8_t unlucky = 0;
};

// The lucky and unlucky numbers of each roll, by job ability id (sql/abilities.sql; the numbers are the roll scripts' headers,
// scripts/actions/abilities/*_roll.lua). { 0, 0 } for an id that is no roll.
constexpr auto NumbersOf(const uint16_t abilityId) -> Numbers
{
    switch (abilityId)
    {
        case 98: return { 5, 9 };   // Fighter's Roll
        case 99: return { 3, 7 };   // Monk's Roll
        case 100: return { 3, 7 };  // Healer's Roll
        case 101: return { 5, 9 };  // Wizard's Roll
        case 102: return { 4, 8 };  // Warlock's Roll
        case 103: return { 5, 9 };  // Rogue's Roll
        case 104: return { 3, 7 };  // Gallant's Roll
        case 105: return { 4, 8 };  // Chaos Roll
        case 106: return { 4, 8 };  // Beast Roll
        case 107: return { 2, 6 };  // Choral Roll
        case 108: return { 4, 8 };  // Hunter's Roll
        case 109: return { 2, 6 };  // Samurai Roll
        case 110: return { 4, 8 };  // Ninja Roll
        case 111: return { 4, 8 };  // Drachen Roll
        case 112: return { 5, 9 };  // Evoker's Roll
        case 113: return { 2, 6 };  // Magus's Roll
        case 114: return { 5, 9 };  // Corsair's Roll
        case 115: return { 3, 7 };  // Puppet Roll
        case 116: return { 3, 7 };  // Dancer's Roll
        case 117: return { 2, 6 };  // Scholar's Roll
        case 118: return { 3, 9 };  // Bolter's Roll
        case 119: return { 2, 7 };  // Caster's Roll
        case 120: return { 3, 9 };  // Courser's Roll
        case 121: return { 4, 9 };  // Blitzer's Roll
        case 122: return { 5, 8 };  // Tactician's Roll
        case 302: return { 3, 10 }; // Allies' Roll
        case 303: return { 5, 7 };  // Miser's Roll
        case 304: return { 2, 10 }; // Companion's Roll
        case 305: return { 4, 8 };  // Avenger's Roll
        case 390: return { 3, 7 };  // Naturalist's Roll
        case 391: return { 4, 8 };  // Runeist's Roll
        default: return {};
    }
}

enum class Check : uint8_t
{
    Below,      // ROLL_BELOW: the total is below the rule's number (2-11)
    BelowLucky, // ROLL_BELOW_LUCKY: the total is below the roll's lucky number
    Unlucky,    // ROLL_UNLUCKY: the total is the roll's unlucky number
    Lucky,      // ROLL_LUCKY (2026-12-01): the total is the roll's lucky number
    NotLucky,   // ROLL_NOT_LUCKY (2026-12-01): there is a roll (1-11) and its total is not the lucky number
};

// Does the roll (abilityId, total 1-11; 12 and more is a bust, 0 = no roll) meet the check? below: ROLL_BELOW's number.
constexpr auto Matches(const Check check, const uint16_t abilityId, const uint8_t total, const uint32_t below) -> bool
{
    if (total < 1 || total > 11)
    {
        return false;
    }

    const Numbers numbers = NumbersOf(abilityId);
    switch (check)
    {
        case Check::Below:
            return total < below;
        case Check::BelowLucky:
            return numbers.lucky != 0 && total < numbers.lucky;
        case Check::Unlucky:
            return numbers.unlucky != 0 && total == numbers.unlucky;
        case Check::Lucky:
            return numbers.lucky != 0 && total == numbers.lucky;
        case Check::NotLucky:
            return numbers.lucky != 0 && total != numbers.lucky;
    }

    return false;
}

} // namespace squad::roll
