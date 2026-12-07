/*
===========================================================================

  Copyright (c) 2010-2015 Darkstar Dev Teams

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

#include <algorithm>
#include <array>

#include "entities/pet_entity.h"

#include "data/enums/mob_mod.h"
#include "mob_spell_container.h"
#include "recast_container.h"
#include "status_effect_container.h"
#include "utils/battleutils.h"

CMobSpellContainer::CMobSpellContainer(CMobEntity* PMob)
: m_PMob(PMob)
, m_POwner(PMob)
{
}

// XI: Forever Offline (unified gambits): the spell list of a character run by the gambit engine (gambit_char_controller.cpp).
// Everything the engine reads (MP, recasts, status, targets) is the owner's; a character has no mob mods, so the random
// picks that weigh them (GetSpell, GetAggroSpell) see 0.
CMobSpellContainer::CMobSpellContainer(CBattleEntity* POwner)
: m_PMob(dynamic_cast<CMobEntity*>(POwner))
, m_POwner(POwner)
{
}

auto CMobSpellContainer::MobMod(const xi::MobMod mod) const -> int32
{
    if (m_PMob == nullptr)
    {
        return 0;
    }

    return m_PMob->getMobMod(mod);
}

void CMobSpellContainer::ClearSpells()
{
    m_gaList.clear();
    m_damageList.clear();
    m_buffList.clear();
    m_debuffList.clear();
    m_healList.clear();
    m_naList.clear();
    m_raiseList.clear();
    m_severeList.clear();
    m_hasSpells = false;
}

void CMobSpellContainer::AddSpell(SpellID spellId)
{
    // get spell
    CSpell* spell = spell::GetSpell(spellId);

    if (spell == nullptr)
    {
        ShowDebug("Missing spellID = %d, given to mob. Check spell_list.sql", static_cast<uint16>(spellId));
        return;
    }

    m_hasSpells = true;

    // add spell to correct vector
    // try to add it to ga list first
    const uint8 aoe = spell->getAOE();
    if (aoe > 0 && spell->canTargetEnemy())
    {
        m_gaList.emplace_back(spellId);
    }
    else if (spell->isSevere())
    {
        // select spells like death and impact
        m_severeList.emplace_back(spellId);
    }
    else if (spell->canTargetEnemy() && !spell->isSevere())
    {
        // add to damage list
        m_damageList.emplace_back(spellId);
    }
    else if (spell->isDebuff())
    {
        m_debuffList.emplace_back(spellId);
    }
    else if (spell->isNa())
    {
        // na spell and erase
        m_naList.emplace_back(spellId);
    }
    else if (spell->isRaise())
    {
        // raise family
        m_raiseList.emplace_back(spellId);
    }
    else if (spell->isHeal())
    { // includes blue mage healing spells, wild carrot etc
        // add to healing
        m_healList.emplace_back(spellId);
    }
    else if (spell->isBuff())
    {
        // buff
        m_buffList.emplace_back(spellId);
    }
    else
    {
        ShowDebug("Where does this spell go? %d", static_cast<uint16>(spellId));
    }
}

void CMobSpellContainer::RemoveSpell(SpellID spellId)
{
    auto findAndRemove = [](std::vector<SpellID>& list, SpellID id)
    {
        std::erase(list, id);
    };

    findAndRemove(m_gaList, spellId);
    findAndRemove(m_damageList, spellId);
    findAndRemove(m_buffList, spellId);
    findAndRemove(m_debuffList, spellId);
    findAndRemove(m_healList, spellId);
    findAndRemove(m_naList, spellId);
    findAndRemove(m_raiseList, spellId);

    m_hasSpells = !(m_gaList.empty() && m_damageList.empty() && m_buffList.empty() && m_debuffList.empty() && m_healList.empty() && m_naList.empty() && m_raiseList.empty());
}

// Used in Gambits to see if the Trust can cast the spell
// Used in mob/automaton AI to see if the spell is castable
auto CMobSpellContainer::GetAvailable(SpellID spellId) -> Maybe<SpellID>
{
    auto* spell    = spell::GetSpell(spellId);
    bool  enoughMP = spell->getMPCost() <= m_POwner->health.mp ||
                     spell->getSkillType() == xi::SkillType::Ninjutsu ||
                     spell->getSkillType() == xi::SkillType::Singing ||
                     spell->getSkillType() == xi::SkillType::WindInstrument ||
                     spell->getSkillType() == xi::SkillType::StringInstrument ||
                     spell->getSkillType() == xi::SkillType::Geomancy ||
                     m_POwner->StatusEffectContainer->HasStatusEffect(xi::StatusEffect::Manafont);

    bool isNotInRecast = !m_POwner->PRecastContainer->Has(xi::RecastType::Magic, static_cast<xi::Recast>(spellId));

    return (isNotInRecast && enoughMP) ? Maybe<SpellID>(spellId) : std::nullopt;
}

// Used in Gambits to see if the Trust can cast the spell
auto CMobSpellContainer::GetBestAvailable(SPELLFAMILY family) -> Maybe<SpellID>
{
    std::vector<SpellID> matches;
    auto                 searchInList = [&](std::vector<SpellID>& list)
    {
        for (auto id : list)
        {
            auto* spell         = spell::GetSpell(id);
            bool  sameFamily    = (family == SPELLFAMILY_NONE) ? true : spell->getSpellFamily() == family;
            bool  enoughMP      = spell->getMPCost() <= m_POwner->health.mp ||
                                  spell->getSkillType() == xi::SkillType::Ninjutsu ||
                                  spell->getSkillType() == xi::SkillType::Singing ||
                                  spell->getSkillType() == xi::SkillType::WindInstrument ||
                                  spell->getSkillType() == xi::SkillType::StringInstrument ||
                                  spell->getSkillType() == xi::SkillType::Geomancy;
            bool  isNotInRecast = !m_POwner->PRecastContainer->Has(xi::RecastType::Magic, static_cast<xi::Recast>(id));
            if (sameFamily && enoughMP && isNotInRecast)
            {
                matches.emplace_back(id);
            }
        };
    };

    // TODO: After a good refactoring, this sort of hack won't be needed...
    if (family == SPELLFAMILY_NONE)
    {
        searchInList(m_damageList);
    }
    else
    {
        searchInList(m_gaList);
        searchInList(m_damageList);
        searchInList(m_buffList);
        searchInList(m_debuffList);
        searchInList(m_healList);
        searchInList(m_naList);
        searchInList(m_raiseList);
    }

    // Assume the highest ID is the best (back of the vector)
    // TODO: These will need to be organised by family, then merged
    return (!matches.empty()) ? Maybe<SpellID>{ matches.back() } : std::nullopt;
}

auto CMobSpellContainer::GetBestIndiSpell(CBattleEntity* PTarget) -> Maybe<SpellID>
{
    auto mJob          = PTarget->GetMJob();
    auto mTarget       = PTarget->GetBattleTarget();
    auto hitrate       = battleutils::GetHitRate(PTarget, mTarget);
    bool accBuffNeeded = hitrate < 65 ? true : false;
    auto mInt          = PTarget->getMod(xi::Mod::INT);
    auto tInt          = mTarget->getMod(xi::Mod::INT);
    auto intDiff       = mInt - tInt + 10;
    auto macc          = PTarget->getMod(xi::Mod::MACC);
    auto tMaeva        = mTarget->getMod(xi::Mod::MEVA);
    auto mSkill        = PTarget->GetSkill(xi::SkillType::ElementalMagic);
    auto maccFromInt   = mInt;

    if (mInt > tInt + 10)
    {
        maccFromInt = tInt + ((mInt - intDiff) * 0.5);
    }

    auto totalMacc      = mSkill + maccFromInt + macc;
    auto magicHitRate   = float(totalMacc - tMaeva) / 10;
    bool mAccBuffNeeded = magicHitRate < 10 ? true : false;

    Maybe<SpellID> choice    = std::nullopt;
    Maybe<SpellID> subChoice = SpellID::Indi_Regen;

    switch (mJob)
    {
        case xi::Job::WAR:
        case xi::Job::MNK:
        case xi::Job::THF:
        case xi::Job::DRK:
        case xi::Job::BST:
        case xi::Job::RNG:
        case xi::Job::SAM:
        case xi::Job::DRG:
        case xi::Job::BLU:
        case xi::Job::COR:
        case xi::Job::PUP:
        case xi::Job::DNC:
        {
            if (accBuffNeeded)
            {
                choice = SpellID::Indi_Precision;
            }
            else
            {
                choice = SpellID::Indi_Fury;
            }
            subChoice = SpellID::Indi_Regen;
            break;
        }
        case xi::Job::WHM:
        case xi::Job::BRD:
        case xi::Job::SMN:
        case xi::Job::GEO:
        {
            choice    = SpellID::Indi_Refresh;
            subChoice = SpellID::Indi_Refresh;
            break;
        }
        case xi::Job::BLM:
        case xi::Job::RDM:
        case xi::Job::SCH:
        {
            if (mAccBuffNeeded)
            {
                choice = SpellID::Indi_Focus;
            }
            else
            {
                choice = SpellID::Indi_Acumen;
            }
            subChoice = SpellID::Indi_Refresh;
            break;
        }
        case xi::Job::PLD:
        case xi::Job::RUN:
        case xi::Job::NIN:
        {
            choice    = SpellID::Indi_Haste;
            subChoice = SpellID::Indi_Regen;
            break;
        }
        default:
            break;
    }

    if (PTarget->GetMLevel() < 20)
    {
        choice = std::nullopt;
    }
    else if (PTarget->GetMLevel() < 93)
    {
        choice = subChoice;
        if (subChoice == SpellID::Indi_Refresh && PTarget->GetMLevel() < 30)
        {
            choice = SpellID::Indi_Regen;
        }
    }

    return choice;
}

auto CMobSpellContainer::GetBestEntrustedSpell(CBattleEntity* PTarget) -> Maybe<SpellID>
{
    auto           mastersJob = PTarget->GetMJob();
    Maybe<SpellID> choice     = std::nullopt;

    switch (mastersJob)
    {
        case xi::Job::WAR:
        case xi::Job::MNK:
        case xi::Job::THF:
        case xi::Job::DRK:
        case xi::Job::BST:
        case xi::Job::RNG:
        case xi::Job::SAM:
        case xi::Job::DRG:
        case xi::Job::BLU:
        case xi::Job::COR:
        case xi::Job::PUP:
        case xi::Job::DNC:
            choice = SpellID::Indi_Frailty;
            break;
        case xi::Job::WHM:
        case xi::Job::BRD:
        case xi::Job::SMN:
            choice = SpellID::Indi_Acumen;
            break;
        case xi::Job::BLM:
        case xi::Job::RDM:
        case xi::Job::SCH:
        case xi::Job::PLD:
        case xi::Job::RUN:
            choice = SpellID::Indi_Refresh;
            break;
        case xi::Job::NIN:
            choice = SpellID::Indi_Regen;
            break;
        case xi::Job::GEO:
        default:
            break;
    }

    return choice;
}

auto CMobSpellContainer::GetBestAgainstTargetWeakness(CBattleEntity* PTarget, SpellID spellId) -> Maybe<SpellID>
{
    // Look up what the target has the _least resistance to_:
    // clang-format off
    std::vector<int16> resistances
    {
        PTarget->getMod(xi::Mod::FIRE_RES_RANK),
        PTarget->getMod(xi::Mod::ICE_RES_RANK),
        PTarget->getMod(xi::Mod::WIND_RES_RANK),
        PTarget->getMod(xi::Mod::EARTH_RES_RANK),
        PTarget->getMod(xi::Mod::THUNDER_RES_RANK),
        PTarget->getMod(xi::Mod::WATER_RES_RANK),
        PTarget->getMod(xi::Mod::LIGHT_RES_RANK),
        PTarget->getMod(xi::Mod::DARK_RES_RANK),
    };
    // clang-format on

    // XI: Forever Offline (2026-12-06, Discord Fishsticks, Kupo Nut: a BLM/WHM cast its support job's Banish on light-weak
    // monsters) the elements from the weakest up, equal ranks in the list's order (Fire first, as min_element took). Only
    // the elemental nukes count, and Banish only for a White Mage or Paladin main job (divine magic at a support job's skill
    // does next to nothing); Drain is not a nuke. When the weakest element has no spell the caster can cast, the next
    // weakest is tried.
    // clang-format off
    constexpr std::array<SPELLFAMILY, 8> families
    {
        SPELLFAMILY_FIRE, SPELLFAMILY_BLIZZARD, SPELLFAMILY_AERO, SPELLFAMILY_STONE,
        SPELLFAMILY_THUNDER, SPELLFAMILY_WATER, SPELLFAMILY_BANISH, SPELLFAMILY_NONE,
    };
    // clang-format on
    std::array<std::size_t, 8> order{ 0, 1, 2, 3, 4, 5, 6, 7 };
    std::ranges::stable_sort(order, [&resistances](const std::size_t a, const std::size_t b)
                             {
                                 return resistances[a] < resistances[b];
                             });

    const auto divineMain = m_POwner->GetMJob() == xi::Job::WHM || m_POwner->GetMJob() == xi::Job::PLD;
    Maybe<SpellID> choice = std::nullopt;
    for (const auto index : order)
    {
        if (families[index] == SPELLFAMILY_NONE || (families[index] == SPELLFAMILY_BANISH && !divineMain))
        {
            continue;
        }

        // the spell the rule names, when it is of this element: as before, it is cast as it is
        if (const CSpell* PNamed = spell::GetSpell(spellId); PNamed != nullptr && static_cast<std::size_t>(PNamed->getElement()) == index + 1)
        {
            return spellId;
        }

        choice = GetBestAvailable(families[index]);
        if (choice)
        {
            break;
        }
    }
    // XI: Forever Offline (2026-11-21, Tasou: level 16 Black Mage mates only ever cast Shock, or Paralyze with a White
    // Mage support job): the monster's weakest element may be one the caster has not learned yet (Thunder at 21, while
    // Valkurm crabs are weak to it), and "the best spell of no family" then picked an enfeeble. Fall back to the strongest
    // elemental nuke the caster does know (highest MP cost = highest tier) before anything else.
    if (!choice)
    {
        uint16 bestCost = 0;
        for (const auto family : { SPELLFAMILY_THUNDER, SPELLFAMILY_BLIZZARD, SPELLFAMILY_FIRE, SPELLFAMILY_AERO, SPELLFAMILY_WATER, SPELLFAMILY_STONE })
        {
            const auto nuke = GetBestAvailable(family);
            if (!nuke)
            {
                continue;
            }

            if (const CSpell* PSpell = spell::GetSpell(*nuke); PSpell != nullptr && PSpell->getMPCost() > bestCost)
            {
                bestCost = PSpell->getMPCost();
                choice   = nuke;
            }
        }
    }

    // If all else fails, just cast the best you have!
    return !choice ? GetBestAvailable(SPELLFAMILY_NONE) : choice;
}

auto CMobSpellContainer::EnSpellAgainstTargetWeakness(CBattleEntity* PTarget) -> Maybe<SpellID>
{
    // XI: Forever Offline (2026-12-06, R17): no enemy (a gambit between fights) -> no Enspell, instead of a null pointer read
    if (PTarget == nullptr)
    {
        return std::nullopt;
    }

    // Look up what the target has the _least resistance to_:
    // clang-format off
    std::vector<int16> resistances
    {
        PTarget->getMod(xi::Mod::FIRE_RES_RANK),
        PTarget->getMod(xi::Mod::ICE_RES_RANK),
        PTarget->getMod(xi::Mod::WIND_RES_RANK),
        PTarget->getMod(xi::Mod::EARTH_RES_RANK),
        PTarget->getMod(xi::Mod::THUNDER_RES_RANK),
        PTarget->getMod(xi::Mod::WATER_RES_RANK),
        PTarget->getMod(xi::Mod::LIGHT_RES_RANK),
        PTarget->getMod(xi::Mod::DARK_RES_RANK),
    };
    // clang-format on

    std::size_t weakestIndex = std::ranges::distance(resistances.begin(), std::ranges::min_element(resistances));

    // TODO: Figure this out properly:
    Maybe<SpellID> choice = std::nullopt;
    switch (weakestIndex + 1) // Adjust to ignore ELEMENT_NONE
    {
        case ELEMENT_FIRE:
        {
            choice = GetBestAvailable(SPELLFAMILY_ENFIRE);
            break;
        }
        case ELEMENT_ICE:
        {
            choice = GetBestAvailable(SPELLFAMILY_ENBLIZZARD);
            break;
        }
        case ELEMENT_WIND:
        {
            choice = GetBestAvailable(SPELLFAMILY_ENAERO);
            break;
        }
        case ELEMENT_EARTH:
        {
            choice = GetBestAvailable(SPELLFAMILY_ENSTONE);
            break;
        }
        case ELEMENT_THUNDER:
        {
            choice = GetBestAvailable(SPELLFAMILY_ENTHUNDER);
            break;
        }
        case ELEMENT_WATER:
        {
            choice = GetBestAvailable(SPELLFAMILY_ENWATER);
            break;
        }
    }
    return choice;
}

auto CMobSpellContainer::StormDayAgainstTargetWeakness(CBattleEntity* PTarget) -> Maybe<SpellID>
{
    // Look up what the target has the _least resistance to_:
    // clang-format off
    std::vector<int16> resistances
    {
        PTarget->getMod(xi::Mod::FIRE_RES_RANK),
        PTarget->getMod(xi::Mod::ICE_RES_RANK),
        PTarget->getMod(xi::Mod::WIND_RES_RANK),
        PTarget->getMod(xi::Mod::EARTH_RES_RANK),
        PTarget->getMod(xi::Mod::THUNDER_RES_RANK),
        PTarget->getMod(xi::Mod::WATER_RES_RANK),
        PTarget->getMod(xi::Mod::LIGHT_RES_RANK),
        PTarget->getMod(xi::Mod::DARK_RES_RANK),
    };
    // clang-format on

    std::size_t weakestIndex = std::ranges::distance(resistances.begin(), std::ranges::min_element(resistances));

    // TODO: Figure this out properly:
    Maybe<SpellID> choice = std::nullopt;
    switch (weakestIndex + 1) // Adjust to ignore ELEMENT_NONE
    {
        case ELEMENT_FIRE:
        {
            choice = GetBestAvailable(SPELLFAMILY_FIRESTORM);
            break;
        }
        case ELEMENT_ICE:
        {
            choice = GetBestAvailable(SPELLFAMILY_HAILSTORM);
            break;
        }
        case ELEMENT_WIND:
        {
            choice = GetBestAvailable(SPELLFAMILY_WINDSTORM);
            break;
        }
        case ELEMENT_EARTH:
        {
            choice = GetBestAvailable(SPELLFAMILY_SANDSTORM);
            break;
        }
        case ELEMENT_THUNDER:
        {
            choice = GetBestAvailable(SPELLFAMILY_THUNDERSTORM);
            break;
        }
        case ELEMENT_WATER:
        {
            choice = GetBestAvailable(SPELLFAMILY_RAINSTORM);
            break;
        }
        case ELEMENT_LIGHT:
        {
            choice = GetBestAvailable(SPELLFAMILY_AURORASTORM);
            break;
        }
        case ELEMENT_DARK:
        {
            choice = GetBestAvailable(SPELLFAMILY_VOIDSTORM);
            break;
        }
    }
    return choice;
}

auto CMobSpellContainer::HelixAgainstTargetWeakness(CBattleEntity* PTarget) -> Maybe<SpellID>
{
    // Look up what the target has the _least resistance to_:
    // clang-format off
    std::vector<int16> resistances
    {
        PTarget->getMod(xi::Mod::FIRE_RES_RANK),
        PTarget->getMod(xi::Mod::ICE_RES_RANK),
        PTarget->getMod(xi::Mod::WIND_RES_RANK),
        PTarget->getMod(xi::Mod::EARTH_RES_RANK),
        PTarget->getMod(xi::Mod::THUNDER_RES_RANK),
        PTarget->getMod(xi::Mod::WATER_RES_RANK),
        PTarget->getMod(xi::Mod::LIGHT_RES_RANK),
        PTarget->getMod(xi::Mod::DARK_RES_RANK),
    };
    // clang-format on

    std::size_t weakestIndex = std::ranges::distance(resistances.begin(), std::ranges::min_element(resistances));

    // TODO: Figure this out properly:
    Maybe<SpellID> choice = std::nullopt;
    switch (weakestIndex + 1) // Adjust to ignore ELEMENT_NONE
    {
        case ELEMENT_FIRE:
        {
            choice = GetBestAvailable(SPELLFAMILY_PYROHELIX);
            break;
        }
        case ELEMENT_ICE:
        {
            choice = GetBestAvailable(SPELLFAMILY_CRYOHELIX);
            break;
        }
        case ELEMENT_WIND:
        {
            choice = GetBestAvailable(SPELLFAMILY_ANEMOHELIX);
            break;
        }
        case ELEMENT_EARTH:
        {
            choice = GetBestAvailable(SPELLFAMILY_GEOHELIX);
            break;
        }
        case ELEMENT_THUNDER:
        {
            choice = GetBestAvailable(SPELLFAMILY_IONOHELIX);
            break;
        }
        case ELEMENT_WATER:
        {
            choice = GetBestAvailable(SPELLFAMILY_HYDROHELIX);
            break;
        }
        case ELEMENT_LIGHT:
        {
            choice = GetBestAvailable(SPELLFAMILY_LUMINOHELIX);
            break;
        }
        case ELEMENT_DARK:
        {
            choice = GetBestAvailable(SPELLFAMILY_NOCTOHELIX);
            break;
        }
    }
    return choice;
}

auto CMobSpellContainer::GetStormDay() -> Maybe<SpellID>
{
    Maybe<SpellID> choice    = std::nullopt;
    std::size_t    dotwIndex = battleutils::GetDayElement();
    switch (dotwIndex)
    {
        case ELEMENT_FIRE:
        {
            choice = GetBestAvailable(SPELLFAMILY_FIRESTORM);
            break;
        }
        case ELEMENT_ICE:
        {
            choice = GetBestAvailable(SPELLFAMILY_HAILSTORM);
            break;
        }
        case ELEMENT_WIND:
        {
            choice = GetBestAvailable(SPELLFAMILY_WINDSTORM);
            break;
        }
        case ELEMENT_EARTH:
        {
            choice = GetBestAvailable(SPELLFAMILY_SANDSTORM);
            break;
        }
        case ELEMENT_THUNDER:
        {
            choice = GetBestAvailable(SPELLFAMILY_THUNDERSTORM);
            break;
        }
        case ELEMENT_WATER:
        {
            choice = GetBestAvailable(SPELLFAMILY_RAINSTORM);
            break;
        }
        case ELEMENT_LIGHT:
        {
            choice = GetBestAvailable(SPELLFAMILY_AURORASTORM);
            break;
        }
        case ELEMENT_DARK:
        {
            choice = GetBestAvailable(SPELLFAMILY_VOIDSTORM);
            break;
        }
    }
    return choice;
}

auto CMobSpellContainer::GetHelixDay() -> Maybe<SpellID>
{
    Maybe<SpellID> choice    = std::nullopt;
    std::size_t    dotwIndex = battleutils::GetDayElement();
    switch (dotwIndex)
    {
        case ELEMENT_FIRE:
        {
            choice = GetBestAvailable(SPELLFAMILY_PYROHELIX);
            break;
        }
        case ELEMENT_ICE:
        {
            choice = GetBestAvailable(SPELLFAMILY_CRYOHELIX);
            break;
        }
        case ELEMENT_WIND:
        {
            choice = GetBestAvailable(SPELLFAMILY_ANEMOHELIX);
            break;
        }
        case ELEMENT_EARTH:
        {
            choice = GetBestAvailable(SPELLFAMILY_GEOHELIX);
            break;
        }
        case ELEMENT_THUNDER:
        {
            choice = GetBestAvailable(SPELLFAMILY_IONOHELIX);
            break;
        }
        case ELEMENT_WATER:
        {
            choice = GetBestAvailable(SPELLFAMILY_HYDROHELIX);
            break;
        }
        case ELEMENT_LIGHT:
        {
            choice = GetBestAvailable(SPELLFAMILY_LUMINOHELIX);
            break;
        }
        case ELEMENT_DARK:
        {
            choice = GetBestAvailable(SPELLFAMILY_NOCTOHELIX);
            break;
        }
    }
    return choice;
}

auto CMobSpellContainer::HasSpells() const -> bool
{
    return m_hasSpells;
}

auto CMobSpellContainer::HasMPSpells() const -> bool
{
    const auto hasMPCost = [](SpellID spell)
    {
        return spell::GetSpell(spell)->hasMPCost();
    };

    return std::ranges::any_of(m_damageList, hasMPCost) || std::ranges::any_of(m_buffList, hasMPCost);
}

auto CMobSpellContainer::GetAggroSpell() -> Maybe<SpellID>
{
    // high chance to return ga spell
    if (HasGaSpells() && xirand::GetRandomNumber(100) < MobMod(xi::MobMod::GaChance))
    {
        return GetGaSpell();
    }

    // else to return damage spell
    return GetDamageSpell();
}

auto CMobSpellContainer::GetSpell() -> Maybe<SpellID>
{
    // prioritize curing if health low enough
    if (HasHealSpells() && m_POwner->GetHPP() <= MobMod(xi::MobMod::HpHealChance) &&
        xirand::GetRandomNumber(100) < MobMod(xi::MobMod::HealChance))
    {
        return GetHealSpell();
    }

    // almost always use na if I can
    if (HasNaSpells() && xirand::GetRandomNumber(100) < MobMod(xi::MobMod::NaChance))
    {
        // will return -1 if no proper na spell exists
        auto naSpell = GetNaSpell();
        if (naSpell)
        {
            return naSpell;
        }
    }

    // try something really destructive
    if (HasSevereSpells() && xirand::GetRandomNumber(100) < MobMod(xi::MobMod::SevereSpellChance))
    {
        return GetSevereSpell();
    }

    // try ga spell
    if (HasGaSpells() && xirand::GetRandomNumber(100) < MobMod(xi::MobMod::GaChance))
    {
        return GetGaSpell();
    }

    if (HasBuffSpells() && xirand::GetRandomNumber(100) < MobMod(xi::MobMod::BuffChance))
    {
        if (const auto maybeBuffSpell = GetBuffSpell(); maybeBuffSpell.has_value())
        {
            return maybeBuffSpell;
        }
    }

    // Grab whatever spell can be found
    // starting from damage spell
    if (HasDamageSpells())
    {
        // try damage spell
        return GetDamageSpell();
    }

    if (HasDebuffSpells())
    {
        return GetDebuffSpell();
    }

    if (HasBuffSpells())
    {
        if (const auto maybeBuffSpell = GetBuffSpell(); maybeBuffSpell.has_value())
        {
            return maybeBuffSpell;
        }
    }

    if (HasGaSpells())
    {
        return GetGaSpell();
    }

    if (HasHealSpells())
    {
        return GetHealSpell();
    }

    // Got no spells to use
    return {};
}

auto CMobSpellContainer::IsAnySpellAvailable() -> bool
{
    const auto isSpellAvailable = [&](auto spell) -> bool
    {
        return GetAvailable(spell).has_value();
    };

    const auto hasAvailableSpell = [&](const std::vector<SpellID>& list) -> bool
    {
        return std::ranges::any_of(list, isSpellAvailable);
    };

    const auto allLists = {
        std::cref(m_gaList),
        std::cref(m_damageList),
        std::cref(m_buffList),
        std::cref(m_debuffList),
        std::cref(m_healList),
        std::cref(m_naList),
        std::cref(m_raiseList),
        std::cref(m_severeList),
    };

    return std::ranges::any_of(allLists, hasAvailableSpell);
}

auto CMobSpellContainer::GetGaSpell() -> Maybe<SpellID>
{
    if (m_gaList.empty())
    {
        return {};
    }

    return m_gaList[xirand::GetRandomNumber(m_gaList.size())];
}

auto CMobSpellContainer::GetDamageSpell() -> Maybe<SpellID>
{
    if (m_damageList.empty())
    {
        return {};
    }

    return m_damageList[xirand::GetRandomNumber(m_damageList.size())];
}

namespace
{

auto targetLacksBuff(CBattleEntity* PTarget, const CSpell& spell) -> bool
{
    const auto statusEffect = spell.statusEffect();
    if (!statusEffect.has_value())
    {
        return true;
    }

    const auto* const PEffect = PTarget->StatusEffectContainer->GetStatusEffect(statusEffect.value());
    if (PEffect == nullptr)
    {
        return true;
    }

    // A tier of 0 on either side means the buff is considered already present.
    return spell.statusEffectTier() != 0 && PEffect->GetTier() != 0 && PEffect->GetTier() < spell.statusEffectTier();
}

} // namespace

// What buffs does the target have on them?
auto CMobSpellContainer::GetBuffSpellsFor(CBattleEntity* PTarget) -> std::vector<SpellID>
{
    std::vector<SpellID> missingBuffs;
    missingBuffs.reserve(m_buffList.size());
    for (const auto spellId : m_buffList)
    {
        const auto* const PSpell = spell::GetSpell(spellId);
        if (PSpell == nullptr || !GetAvailable(spellId).has_value())
        {
            continue;
        }

        if (PTarget != m_POwner && !PTarget->ValidTarget(m_POwner, PSpell->getValidTarget()))
        {
            continue;
        }

        if (targetLacksBuff(PTarget, *PSpell))
        {
            missingBuffs.emplace_back(spellId);
        }
    }

    return missingBuffs;
}

auto CMobSpellContainer::GetBuffSpell() -> Maybe<SpellID>
{
    // Buffs still active on the mob are skipped
    std::vector<SpellID> missingBuffs;
    missingBuffs.reserve(m_buffList.size());
    for (const auto spellId : m_buffList)
    {
        const auto statusEffect = spell::GetSpell(spellId)->statusEffect();
        if (!statusEffect.has_value() || !m_POwner->StatusEffectContainer->HasStatusEffect(statusEffect.value()))
        {
            missingBuffs.emplace_back(spellId);
        }
    }

    if (missingBuffs.empty())
    {
        return {};
    }

    return missingBuffs[xirand::GetRandomNumber(missingBuffs.size())];
}

auto CMobSpellContainer::GetDebuffSpell() -> Maybe<SpellID>
{
    if (m_debuffList.empty())
    {
        return {};
    }

    return m_debuffList[xirand::GetRandomNumber(m_debuffList.size())];
}

auto CMobSpellContainer::GetHealSpell() -> Maybe<SpellID>
{
    if (m_healList.empty())
    {
        return {};
    }

    return m_healList[xirand::GetRandomNumber(m_healList.size())];
}

auto CMobSpellContainer::GetNaSpell() -> Maybe<SpellID>
{
    if (m_naList.empty())
    {
        return {};
    }

    // paralyna
    if (HasNaSpell(SpellID::Paralyna) && m_POwner->StatusEffectContainer->HasStatusEffect(xi::StatusEffect::Paralysis))
    {
        return SpellID::Paralyna;
    }

    // cursna
    if (HasNaSpell(SpellID::Cursna) && m_POwner->StatusEffectContainer->HasStatusEffect({ xi::StatusEffect::CurseI, xi::StatusEffect::CurseIi }))
    {
        return SpellID::Cursna;
    }

    // erase
    if (HasNaSpell(SpellID::Erase) && m_POwner->StatusEffectContainer->HasStatusEffectByFlag(xi::StatusEffectFlag::Erasable))
    {
        return SpellID::Erase;
    }

    // blindna
    if (HasNaSpell(SpellID::Blindna) && m_POwner->StatusEffectContainer->HasStatusEffect(xi::StatusEffect::Blindness))
    {
        return SpellID::Blindna;
    }

    // poisona
    if (HasNaSpell(SpellID::Poisona) && m_POwner->StatusEffectContainer->HasStatusEffect(xi::StatusEffect::Poison))
    {
        return SpellID::Poisona;
    }

    // viruna? whatever ignore
    // silena ignore
    // stona ignore

    return {};
}

auto CMobSpellContainer::GetSevereSpell() -> Maybe<SpellID>
{
    if (m_severeList.empty())
    {
        return {};
    }

    return m_severeList[xirand::GetRandomNumber(m_severeList.size())];
}

auto CMobSpellContainer::HasGaSpells() const -> bool
{
    return !m_gaList.empty();
}

auto CMobSpellContainer::HasDamageSpells() const -> bool
{
    return !m_damageList.empty();
}

auto CMobSpellContainer::HasBuffSpells() const -> bool
{
    return !m_buffList.empty();
}

auto CMobSpellContainer::HasHealSpells() const -> bool
{
    return !m_healList.empty();
}

auto CMobSpellContainer::HasNaSpells() const -> bool
{
    return !m_naList.empty();
}

auto CMobSpellContainer::HasRaiseSpells() const -> bool
{
    return !m_raiseList.empty();
}

auto CMobSpellContainer::HasDebuffSpells() const -> bool
{
    return !m_debuffList.empty();
}

auto CMobSpellContainer::HasSevereSpells() const -> bool
{
    return !m_severeList.empty();
}

auto CMobSpellContainer::HasNaSpell(SpellID spellId) const -> bool
{
    return std::ranges::contains(m_naList, spellId);
}
