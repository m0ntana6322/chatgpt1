if BaseGameMode == nil then
	_G.BaseGameMode = class({})
end

require("addon_init")
require("configs/settings_other")
require("utils/timers")
require("utils/table")
require("utils/stranger_functions")
require("libs/hero_editor")
Precache = require("utils/precache")

function Activate()
	BaseGameMode:InitGameMode()
    SendToServerConsole("tv_delay 0")
end

function BaseGameMode:InitGameMode()
    GameRules:SetShowcaseTime(0)
    GameRules:SetStrategyTime(0)
    GameRules:SetPreGameTime(900)
    GameRules:SetCustomGameTeamMaxPlayers( DOTA_TEAM_BADGUYS, 5 )
	GameRules:SetCustomGameTeamMaxPlayers( DOTA_TEAM_GOODGUYS, 5 )
    if IsInToolsMode() then
        GameRules:SetCustomGameSetupAutoLaunchDelay(0)
	    GameRules:SetCustomGameSetupTimeout(-1)
    end
    GameRules:SetCustomGameTeamMaxPlayers(1, 3)
    GameRules:GetGameModeEntity():SetUseDefaultDOTARuneSpawnLogic(true);
	GameRules:GetGameModeEntity():SetTowerBackdoorProtectionEnabled(true);
	GameRules:GetGameModeEntity():SetFreeCourierModeEnabled(true);
	GameRules:GetGameModeEntity():SetXPRuneSpawnInterval(420);
	GameRules:SetTimeOfDay(0.25)
    GameRules:GetGameModeEntity():SetExecuteOrderFilter( Dynamic_Wrap( self, "ExecuteOrderFilter" ), self )
    ListenToGameEvent("npc_spawned", Dynamic_Wrap(self, "OnUnitSpawned"), self)
    ListenToGameEvent("entity_killed", Dynamic_Wrap( self, 'OnEntityKilled' ), self )
    ListenToGameEvent("game_rules_state_change", Dynamic_Wrap( self, 'OnGameRulesStateChange' ), self )
    ListenToGameEvent("player_chat", Dynamic_Wrap( self, "OnChat" ), self )
    GameRules:SetSameHeroSelectionEnabled(true)
    GameRules:GetGameModeEntity():SetPauseEnabled( false )
    GameRules:GetGameModeEntity():SetCustomGameForceHero("npc_dota_hero_pudge")
end

function BaseGameMode:OnEntityKilled(event)
    local killedUnit = EntIndexToHScript(event.entindex_killed)
    if not killedUnit then return end
    local killedTeam = killedUnit:GetTeam()
    local hero = event.entindex_attacker and EntIndexToHScript(event.entindex_attacker)
    local allHeroes = HeroList:GetAllHeroes()
    if killedUnit and killedUnit:IsRealHero() then
        for _, attacker in ipairs(allHeroes) do
            for i = 0, killedUnit:GetNumAttackers() - 1 do
                if attacker:GetPlayerOwnerID() == killedUnit:GetAttacker(i) then
                    if hero and attacker ~= hero then
                        attacker:UpdateDNKCounter(HeroEditor.DNK_ASSISTANCE, {target = attacker, caster = attacker})
                        HeroEditor:IncreasePlayerKillsSkeleton(attacker:GetPlayerOwnerID())
                    end
                end
            end
        end
        if hero then
            HeroEditor:IncreasePlayerKillsSkeleton(hero:GetPlayerOwnerID())
        end
    end
end

function BaseGameMode:OnChat(data)
    if IsInToolsMode() then
        if data.text == "1" then
            HeroEditor:PlayerStartEditorHero(PlayerResource:GetSelectedHeroEntity(0), 0)
        end
        if data.text == "3" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            HeroEditor:OpenPlayerRandomCategoryItem(0, hero, true)
        end
        if data.text == "4" then
            local hero = PlayerResource:GetSelectedHeroEntity(0)
            HeroEditor:AddSkeletonToPlayer(0, hero:GetAbsOrigin())
        end
    end
end

function BaseGameMode:OnGameRulesStateChange(params)
	local nNewState = GameRules:State_Get()
	if nNewState == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        GameRules:SetTimeOfDay(0.5)
        HeroEditor:InitTimer()
        BaseGameMode:InitTowers()
	end
end

function BaseGameMode:OnUnitSpawned(event)
    local spawnedUnit = EntIndexToHScript(event.entindex)
    if spawnedUnit and spawnedUnit:IsHero() and not spawnedUnit.InitWearable then
        if spawnedUnit ~= nil and spawnedUnit:IsHero() then
            local children = spawnedUnit:GetChildren()
            for k,child in pairs(children) do
                if child:GetClassname() == "dota_item_wearable" then
                    child:RemoveSelf()
                end
            end
        end
        HeroEditor:InitPlayer(spawnedUnit)
        spawnedUnit.InitWearable = true
        if spawnedUnit:IsIllusion() then
            HeroEditor:CopyIllusion(spawnedUnit)
        end
        if spawnedUnit:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
            spawnedUnit:SetMaterialGroup("radiant")
        elseif spawnedUnit:GetTeamNumber() == DOTA_TEAM_BADGUYS then
            spawnedUnit:SetMaterialGroup("dire")
        end
        spawnedUnit:AddNewModifier(spawnedUnit, nil, "modifier_spore_player_logic", {})
        spawnedUnit:AddNewModifier(spawnedUnit, nil, "modifier_aoe_increace_headliner", {})
    end
    if spawnedUnit and not spawnedUnit:IsBuilding() and not spawnedUnit:IsHero() and not spawnedUnit:IsOther() then
        spawnedUnit:SetDayTimeVisionRange(DEFAULT_NO_HERO_VISION_DAY)
        spawnedUnit:SetNightTimeVisionRange(DEFAULT_NO_HERO_VISION_NIGHT)
    end
end

function BaseGameMode:ExecuteOrderFilter(params)
	local target = params.entindex_target ~= 0 and EntIndexToHScript(params.entindex_target) or nil
	local player = PlayerResource:GetPlayer(params["issuer_player_id_const"])
 	local unit
    if params.units and params.units["0"] then
        unit = EntIndexToHScript(params.units["0"])
    end
    if not player then return true end
    local hero = player:GetAssignedHero()
    if not hero then return true end
    if unit:HasModifier("modifier_player_model_creator") then return false end
	return true
end

function BaseGameMode:InitTowers()
    local units = FindUnitsInRadius(DOTA_TEAM_NEUTRALS, Vector(0,0,0), nil, 99999, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
	for _, unit in pairs(units) do
        if string.find(unit:GetUnitName(), "tower") then
            unit:SetBaseHealthRegen(unit:GetBaseHealthRegen() + BONUS_BUILDING_HEALTH_REGEN)
			if string.find(unit:GetUnitName(), "tower") then
                unit:SetBaseDamageMin(unit:GetBaseDamageMin() + (unit:GetBaseDamageMin() / 100 * BONUS_BUILDING_DAMAGE_PERCENTAGE))
                unit:SetBaseDamageMax(unit:GetBaseDamageMax() + (unit:GetBaseDamageMin() / 100 * BONUS_BUILDING_DAMAGE_PERCENTAGE))
            end
		end
    end
end