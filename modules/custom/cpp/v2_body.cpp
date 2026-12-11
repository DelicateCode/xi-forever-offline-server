//
// XI: Forever Offline, Squadmates V2 step 3 (2026-12-11, design "Squadmates V2", section 3.3): what a perk gives a
// squad mate's body is LAID OVER its own and never written to the character.
//
// "Nothing a perk gives is written to the character" (design 3.3). The recruits wrote two such things: the level limit
// borrowed from the owner (player:setLevelCap, which updates char_jobs.genkai) and the world's "max skills"
// (player:setSkillLevel, which updates char_skills), so a released bot kept both. These set the same values in the
// map server's memory only; the character's own values stay in the database and come back at its next log in or
// change of area, and squad_recruits.lua lays the perk over again while it serves (R.sync, R.maxSkills).
//
//   Lua:
//     V2BodyLevelCap(charid, cap) -> bool      the highest level it may reach, in memory (jobs.genkai)
//     V2BodySkill(charid, skill, amount) -> bool
//         one combat or magic skill (amount in tenths, as setSkillLevel), in memory: the skill tables are built again
//         as setSkillLevel does, but nothing is saved. A skill-up of that skill is not possible at the cap, so the
//         game does not save it either (charutils::TrySkillUP saves only a skill that went up).
//     V2BodyEngine() -> 1                      marker: this map server lays the perks over in memory
// Both answer false for a character that is not in this map server's memory.
//

#include "map/utils/moduleutils.h"

#include "common/lua.h"
#include "map/entities/char_entity.h"
#include "map/job_points.h"
#include "map/utils/charutils.h"
#include "map/utils/zoneutils.h"

namespace
{

auto levelCap(uint32 charId, uint8 cap) -> bool
{
    CCharEntity* PChar = zoneutils::GetChar(charId);
    if (PChar == nullptr || cap == 0)
    {
        return false;
    }

    PChar->jobs.genkai = cap;
    return true;
}

auto skill(uint32 charId, uint8 skillId, uint16 amount) -> bool
{
    CCharEntity* PChar = zoneutils::GetChar(charId);
    if (PChar == nullptr || skillId >= MAX_SKILLTYPE)
    {
        return false;
    }

    PChar->RealSkills.skill[skillId]    = amount;
    PChar->WorkingSkills.skill[skillId] = (amount / 10) * 0x20 + PChar->WorkingSkills.rank[skillId];

    jobpointutils::RefreshGiftMods(PChar);
    charutils::BuildingCharSkillsTable(PChar);
    charutils::CheckWeaponSkill(PChar, skillId);
    return true;
}

} // namespace

class V2BodyModule : public CPPModule
{
    void OnInit() override
    {
        TracyZoneScoped;

        ::lua.set_function("V2BodyLevelCap", levelCap);
        ::lua.set_function("V2BodySkill", skill);
        ::lua.set_function("V2BodyEngine", []() -> int32 { return 1; });
    }
};

REGISTER_CPP_MODULE(V2BodyModule);
