if HeroEditor == nil then
    _G.HeroEditor = class({})
end

require("configs/settings_admin")
require("configs/settings")
require("configs/items_list")

function HeroEditor:InitConst()
    if HeroEditor.IS_INIT then return end
    HeroEditor.LOCKED_SLOTS = {}
    HeroEditor.PLAYERS_READY_LIST = {}
    HeroEditor.IS_EDITOR_ENABLE = false
    HeroEditor.SpawnAllHeroes = 0
    HeroEditor.HERO_DNK_COUNTER = {}
    HeroEditor.PLAYER_ABILITIES_LIST = {}
    HeroEditor.PLAYER_ABILITIES_LIST_CURRENT = {}
    HeroEditor.EDITOR_TIMEOUT = {}
    HeroEditor.EDITOR_TIMEOUT_TIMERS = {}
    HeroEditor.PLAYERS_IDS_SAVE = {}

    HeroEditor.CALLER_UNITS = {}
    HeroEditor.REGISTER_POINTS = {}
    HeroEditor.REGISTER_POINTS_FORWARD = {}
    HeroEditor.SAVE_OLD_POSITION = {}
    HeroEditor.REGISTER_SLOTS_FREE = {[2] = 5, [3] = 5}
    HeroEditor.PLAYERS_EDITOR_SUCCESS = {}
    HeroEditor.UNIQUE_PLAYER_ITEMS_LIST = {}
    HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL = {}
    HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS = {}
    HeroEditor.KILLS_SKELETON = {}
    HeroEditor.ITEM_PRICES_UNIQUE = {}
    HeroEditor.HIDDEN_ITEMS_LIST = {}
    
    HeroEditor.PLAYERS_IN_EDITOR_STAGE = {}
    HeroEditor.ABILITIES_TYPE_ULTIMATES = 
    {
        ["empty_0_custom"] = "ABILITY_TYPE_BASIC",
        ["empty_1_custom"] = "ABILITY_TYPE_BASIC",
        ["empty_2_custom"] = "ABILITY_TYPE_BASIC",
        ["empty_3_custom"] = "ABILITY_TYPE_BASIC",
        ["empty_4_custom"] = "ABILITY_TYPE_BASIC",
        ["empty_5_custom"] = "ABILITY_TYPE_ULTIMATE",
    }

    CustomNetTables:SetTableValue("editor_data", "editor_abilities_type", HeroEditor.ABILITIES_TYPE_ULTIMATES)
end

function HeroEditor:Init()
    CustomGameEventManager:RegisterListener("SPORE_CHANGE_ITEM_POSIITION", Dynamic_Wrap(self, "OnWearableChangePositionEvent"))
    CustomGameEventManager:RegisterListener("SPORE_CLOSE_EDITOR", Dynamic_Wrap(self, "CloseEditorEvent"))
    CustomGameEventManager:RegisterListener("SPORE_CLOSE_EDITOR_OFF", Dynamic_Wrap(self, "CloseEditorEvent_off"))
    CustomGameEventManager:RegisterListener("SPORE_CHOOSE_ITEM", Dynamic_Wrap(self, "OnChooseItemEvent"))
    CustomGameEventManager:RegisterListener("SPORE_CANCEL_ITEM", Dynamic_Wrap(self, "SporeOnCancelItemEvent"))
    CustomGameEventManager:RegisterListener("SPORE_SELECT_ABILITY_FROM_LIST", Dynamic_Wrap(self, "OnSelectedAbilityListEvent"))
    CustomGameEventManager:RegisterListener("SPORE_LOCKED_ITEM", Dynamic_Wrap(self, "SporeLockedItemEvent"))
    CustomGameEventManager:RegisterListener("SPORE_SWAP_DIRECTION", Dynamic_Wrap(self, "SporeSwapDirectionEvent"))
    CustomGameEventManager:RegisterListener("SPORE_LOCK_UNLOCK_ITEMS", Dynamic_Wrap(self, "SporeLockUnlockEvent"))
end

function HeroEditor:InitPlayer(hero)
    hero.hero_items = {}
    if hero:IsRealHero() then
        local player_id = hero:GetPlayerOwnerID()
        HeroEditor.HERO_DNK_COUNTER[player_id] = 0
        HeroEditor.ITEM_PRICES_UNIQUE[player_id] = {}
        HeroEditor.KILLS_SKELETON[player_id] = 
        {
            max_kills = HeroEditor.HOW_KILLS_START_TO_SKELETON,
            current_kills = 0,
        }
        HeroEditor.PLAYER_ABILITIES_LIST[player_id] = {}
        HeroEditor.EDITOR_TIMEOUT[player_id] = 0
        HeroEditor.HIDDEN_ITEMS_LIST[player_id] = {}
        HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id] = 
        {
            [1] = "empty_0_custom",
            [2] = "empty_1_custom",
            [3] = "empty_2_custom",
            [4] = "empty_3_custom",
            [5] = "empty_4_custom",
            [6] = "empty_5_custom",
        }
        hero.abilities_list = {}
        HeroEditor.LOCKED_SLOTS[player_id] = {}
        hero.ALL_ITEMS_LOCKED = 1
        HeroEditor.SpawnAllHeroes = HeroEditor.SpawnAllHeroes + 1
        hero:UpdateDNKCounter(HeroEditor.FIRST_DNK_COUNTER)
        hero.CURRENT_FORWARD_VECTOR = "up"
        HeroEditor:GenerateItemsForPlayer(player_id)
        local spectr_counter = PlayerResource:GetPlayerCountForTeam(1)
        if HeroEditor.SpawnAllHeroes >= (PlayerResource:GetPlayerCount() - spectr_counter) and not HeroEditor.START_FIRST_EDITOR then
            HeroEditor.START_FIRST_EDITOR = true
            Timers:CreateTimer(1, function()
                HeroEditor:StartAllEditor(HeroEditor.FIRST_TIME_EDITOR)
            end)
        end
        CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_current_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id])
        CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST[player_id])
        CustomNetTables:SetTableValue("player_items", tostring(player_id), hero.hero_items)
        CustomNetTables:SetTableValue("kills_skeleton", tostring(player_id), HeroEditor.KILLS_SKELETON[player_id])
        table.insert(HeroEditor.PLAYERS_IDS_SAVE, player_id)
        local editor_start = hero:FindAbilityByName("editor_start")
        if editor_start then
            editor_start:SetLevel(1)
            editor_start:SetActivated(false)
        end
    end
end

function HeroEditor:IncreasePlayerKillsSkeleton(player_id)
    if not HeroEditor.KILLS_SKELETON[player_id] then return end
    HeroEditor.KILLS_SKELETON[player_id].current_kills = HeroEditor.KILLS_SKELETON[player_id].current_kills + 1
    if HeroEditor.KILLS_SKELETON[player_id].current_kills >= HeroEditor.KILLS_SKELETON[player_id].max_kills then
        HeroEditor.KILLS_SKELETON[player_id].max_kills = HeroEditor.KILLS_SKELETON[player_id].max_kills + HeroEditor.HOW_KILLS_INCREASED_TO_SKELETON
        HeroEditor.KILLS_SKELETON[player_id].current_kills = 0
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        HeroEditor:OpenPlayerRandomCategoryItem(player_id, hero)
    end
    CustomNetTables:SetTableValue("kills_skeleton", tostring(player_id), HeroEditor.KILLS_SKELETON[player_id])
end

function HeroEditor:StartAllEditor(timer_new)
    if HeroEditor.IS_EDITOR_ENABLE then return end
    HeroEditor.IS_EDITOR_ENABLE = true
    for _, player_id in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        if hero then
            HeroEditor:PlayerStartEditorHero(hero, player_id, timer_new)
        end
    end
    GameRules:SetCreepSpawningEnabled(false)
end

function HeroEditor:CloseAllEditor()
    if not HeroEditor.IS_EDITOR_ENABLE then return end
    HeroEditor.IS_EDITOR_ENABLE = false
    for _, player_id in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        if hero then
            HeroEditor:PlayerCloseEditorHero(hero, player_id)
        end
    end
    GameRules:SetCreepSpawningEnabled(true)
    local nNewState = GameRules:State_Get()
    if nNewState == DOTA_GAMERULES_STATE_PRE_GAME then
        HeroEditor.PLAYERS_READY_LIST = {}
        local game_time_for_gong = HeroEditor.TIME_TO_START_GAME_FIRST
        CustomGameEventManager:Send_ServerToAllClients("change_game_time", {time = game_time_for_gong})
        Timers:CreateTimer(1, function()
            if GameRules:State_Get() == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then return end
            game_time_for_gong = game_time_for_gong - 1
            CustomGameEventManager:Send_ServerToAllClients("change_game_time", {time = game_time_for_gong})
            if game_time_for_gong <= 0 then
                GameRules:SetCreepSpawningEnabled(true)
                GameRules:ForceGameStart()
                Tutorial:ForceGameStart()
                return
            end
            return 1
        end)
    end
end

function HeroEditor:PlayerStartEditorHero(hero, player_id, timer_new)
    if not HeroEditor.REGISTER_POINTS[player_id] then
        local get_free_slot = HeroEditor.REGISTER_SLOTS_FREE[hero:GetTeamNumber()]
        local model_creator = Entities:FindByName(nil, "model_creator_"..get_free_slot)
        local camera_caller = Entities:FindByName(nil, "camera_caller_"..get_free_slot)
        if not camera_caller then return end
        if not model_creator then return end
        model_creator:SetModel("models/development/invisiblebox.vmdl")
        camera_caller:SetModel("models/development/invisiblebox.vmdl")
        local camera_caller_unit = CreateUnitByName("npc_dota_editor_camera", camera_caller:GetAbsOrigin(), false, nil, nil, hero:GetTeamNumber())
        camera_caller_unit:AddNewModifier(camera_caller_unit, nil, "modifier_camera_caller_unit", {})
        camera_caller_unit:SetModel("models/development/invisiblebox.vmdl")
        camera_caller_unit:SetOriginalModel("models/development/invisiblebox.vmdl")
        HeroEditor.CALLER_UNITS[player_id] = camera_caller_unit
        HeroEditor.REGISTER_POINTS[player_id] = model_creator:GetAbsOrigin()
        HeroEditor.REGISTER_POINTS_FORWARD[player_id] = model_creator:GetForwardVector()
        HeroEditor.REGISTER_SLOTS_FREE[hero:GetTeamNumber()] = HeroEditor.REGISTER_SLOTS_FREE[hero:GetTeamNumber()] - 1
    end
    hero.CURRENT_FORWARD_VECTOR = "up"
    -- Очистка способностей героя
    for _, ability_handle in pairs(hero.abilities_list) do
        if ability_handle then
            HeroEditor:RemoveAbilityHandle(hero, ability_handle)
        end
    end
    hero.abilities_list = {}
    --
    local teleport_origin = HeroEditor.REGISTER_POINTS[player_id]
    local teleport_forward = HeroEditor.REGISTER_POINTS_FORWARD[player_id]
    hero:Stop()
    hero:SetBlackScreen(true)
    hero:AddNewModifier(hero, nil, "modifier_invul_duration", {duration = 1})
    hero:AddNewModifier(hero, nil, "modifier_editor_hidden", {})
    hero:AddNewModifier(hero, nil, "modifier_editor_active", {x = teleport_origin.x, y = teleport_origin.y, z = teleport_origin.z})
    HeroEditor.PLAYERS_IN_EDITOR_STAGE[player_id] = true
    CustomNetTables:SetTableValue("editor_data", "PlayersOnEditor", HeroEditor.PLAYERS_IN_EDITOR_STAGE)
    hero:UpdateDNKCounter(0)
    HeroEditor.SAVE_OLD_POSITION[player_id] = hero:GetAbsOrigin()

    -- После телепортации включается все
    Timers:CreateTimer(1.1, function()
        hero:Stop()
        hero:AddNewModifier(hero, nil, "modifier_player_model_creator", {})
        hero:SetAbsOrigin(teleport_origin)
        hero:SetForwardVector(teleport_forward)
        PlayerResource:SetCameraTarget(player_id, HeroEditor.CALLER_UNITS[player_id])
        PlayerResource:SetOverrideSelectionEntity(player_id, hero)
        HeroEditor:StartTimeToPlayer(hero, player_id, timer_new)
        Timers:CreateTimer(1, function()
            CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_open_hero_editor", {})
            hero:SetBlackScreen(false)
        end)
    end)

    if not HeroEditor.IS_INFINITY_EDITOR_TIME then
        local editor_start = hero:FindAbilityByName("editor_start")
        if editor_start then
            editor_start:SetActivated(false)
        end
        local nNewState = GameRules:State_Get()
        local is_player_low_level = false
        local heroes_list = {}
        for _, player_id_f in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
            local hero = PlayerResource:GetSelectedHeroEntity(player_id_f)
            if hero and not hero:IsNull() then
                table.insert(heroes_list, {hero = hero, level = hero:GetLevel()})
            end
        end
        table.sort(heroes_list, function(a,b) return ( a.level < b.level ) end)
        if (#heroes_list > 0) then
            if ((heroes_list[1] and heroes_list[1].hero == hero) or  (heroes_list[2] and heroes_list[2].hero == hero)) then
                is_player_low_level = true
            end
        end
        if nNewState == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
            hero.CURRENT_BONUS_EDITOR_DNK = (hero.CURRENT_BONUS_EDITOR_DNK or 0) + HeroEditor.BONUS_DNK_COST_TO_EDITOR
            local current_bonus = hero.CURRENT_BONUS_EDITOR_DNK
            if is_player_low_level then
                current_bonus = current_bonus + HeroEditor.BONUS_DNK_LOW_LEVEL
            end
            hero:UpdateDNKCounter(current_bonus)
            HeroEditor:OpenPlayerRandomCategoryItem(player_id, hero)
        end
    end

    if not HeroEditor.IS_INFINITY_EDITOR_TIME then
        CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_update_button_editor_disable", {})
    end

    -- CustomNetTables:SetTableValue("spore_items", "items_info_"..tostring(player_id), HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id])
end

function HeroEditor:StartTimeToPlayer(hero, player_id, timer_new)
    local time = timer_new or HeroEditor.TIME_EDITOR
    HeroEditor.EDITOR_TIMEOUT[player_id] = time
    HeroEditor.EDITOR_TIMEOUT_TIMERS[player_id] = Timers:CreateTimer(0, function()
        if HeroEditor.EDITOR_TIMEOUT_TIMERS[player_id] == nil then return end
        HeroEditor.EDITOR_TIMEOUT[player_id] = HeroEditor.EDITOR_TIMEOUT[player_id] - 1
        CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_update_dnk_timer", {time = HeroEditor.EDITOR_TIMEOUT[player_id]})
        if HeroEditor.EDITOR_TIMEOUT[player_id] <= 0 then
            HeroEditor:PlayerCloseEditorHero(hero, player_id)
            return
        end
        return 1
    end)
end

function HeroEditor:PlayerCloseEditorHero(hero, player_id)
    -- Раскрываем экран и отключаем редактор
    hero:SetBlackScreen(true)
    CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_close_hero_editor", {})
    HeroEditor:SetPlayerReRandomFreeAbilities(hero, player_id)
    -- Через секунду снимаем все модификаторы и возвращаем игрока
    Timers:CreateTimer(1, function()
        hero:DeleteModifiersList({"modifier_player_model_creator", "modifier_editor_hidden", "modifier_editor_active", "modifier_editor_start_active"})
        local origin = HeroEditor.SAVE_OLD_POSITION[player_id]
        FindClearSpaceForUnit(hero, origin, true)
        local nNewState = GameRules:State_Get()
        if nNewState == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
            hero:AddNewModifier(hero, nil, "modifier_editor_save_buff", {duration = 3.2})
        end
        PlayerResource:SetCameraTarget(player_id, hero)
        HeroEditor.PLAYERS_IN_EDITOR_STAGE[player_id] = nil
        CustomNetTables:SetTableValue("editor_data", "PlayersOnEditor", HeroEditor.PLAYERS_IN_EDITOR_STAGE)
        Timers:CreateTimer(0.2, function()
            for slot, ability_name in pairs(HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id]) do
                HeroEditor:AddAbility(hero, ability_name, (slot-1))
            end
            PlayerResource:SetOverrideSelectionEntity(player_id, nil)
            PlayerResource:SetCameraTarget(player_id, nil)
            hero:SetBlackScreen(false)
        end)
        HeroEditor:ClearNotPrivateItems(hero)
        table.insert(HeroEditor.PLAYERS_EDITOR_SUCCESS, player_id)
    end)
    hero:SetHealth(hero:GetMaxHealth())
    hero:SetMana(hero:GetMaxMana())
    for ability_id = 0, hero:GetAbilityCount() - 1 do
        local ability = hero:GetAbilityByIndex(ability_id)
        if ability then
            ability:EndCooldown()
            ability:RefreshCharges()
        end
    end
    if HeroEditor.EDITOR_TIMEOUT_TIMERS[player_id] then
        Timers:RemoveTimer(HeroEditor.EDITOR_TIMEOUT_TIMERS[player_id])
        HeroEditor.EDITOR_TIMEOUT_TIMERS[player_id] = nil
    end
end

function HeroEditor:CloseEditorEvent_off(params)
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    hero:AddNewModifier(hero, nil, "modifier_editor_active", {})
    local nNewState = GameRules:State_Get()
    if nNewState == DOTA_GAMERULES_STATE_PRE_GAME then
        HeroEditor.PLAYERS_READY_LIST[player_id] = nil
        CustomGameEventManager:Send_ServerToAllClients("meepo_spore_update_players", HeroEditor.PLAYERS_READY_LIST)
    end
end

function HeroEditor:CloseEditorEvent(params)
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    hero:DeleteModifiersList({"modifier_editor_active"})
    local nNewState = GameRules:State_Get()
    if nNewState == DOTA_GAMERULES_STATE_PRE_GAME then
        local players_counter = HeroEditor:UpdatePlayersReady(player_id)
        if players_counter >= #HeroEditor.PLAYERS_IDS_SAVE then
            Timers:CreateTimer(1.5, function()
                HeroEditor:CloseAllEditor()
                HeroEditor.PLAYERS_READY_LIST = {}
            end)
        end
    else
        HeroEditor:PlayerCloseEditorHero(hero, player_id)
    end
end

function HeroEditor:UpdatePlayersReady(player_id)
    local players_counter = 0
    HeroEditor.PLAYERS_READY_LIST[player_id] = true
    CustomGameEventManager:Send_ServerToAllClients("meepo_spore_update_players", HeroEditor.PLAYERS_READY_LIST)
    for _, is_ready in pairs(HeroEditor.PLAYERS_READY_LIST) do
        if is_ready then
            players_counter = players_counter + 1
        end
    end
    return players_counter
end

function HeroEditor:EnableEditorForAll(is_infinity)
    HeroEditor.IS_EDITOR_ENABLE = true
    for _, player_id in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        if hero then
            local editor_start = hero:FindAbilityByName("editor_start")
            if editor_start then
                editor_start:SetActivated(true)
            end
        end
    end
    if not is_infinity then
        local units = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, 99999, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
        for _, unit in pairs(units) do
            local modifier_fountain_glyph = unit:FindModifierByName("modifier_fountain_glyph")
            if modifier_fountain_glyph then
                modifier_fountain_glyph:Destroy()
            end
            unit:AddNewModifier(unit, nil, "modifier_fountain_glyph", {})
        end
    end
    CustomGameEventManager:Send_ServerToAllClients("meepo_spore_update_button_editor_enable", {})
    if is_infinity then
        HeroEditor.IS_INFINITY_EDITOR_TIME = true
        CustomGameEventManager:Send_ServerToAllClients("meepo_spore_notification", {text = "meepo_spore_notification_editor_enable_infinity"})
    else
        CustomGameEventManager:Send_ServerToAllClients("meepo_spore_notification", {text = "meepo_spore_notification_editor_enable"})
    end
end

function HeroEditor:DisableEditorForAll()
    for _, player_id in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        if hero then
            local editor_start = hero:FindAbilityByName("editor_start")
            if editor_start then
                editor_start:SetActivated(false)
            end
        end
    end
    local units = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, 99999, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        local modifier_fountain_glyph = unit:FindModifierByName("modifier_fountain_glyph")
        if modifier_fountain_glyph then
            modifier_fountain_glyph:Destroy()
        end
    end
    if not HeroEditor.IS_INFINITY_EDITOR_TIME then
        CustomGameEventManager:Send_ServerToAllClients("meepo_spore_update_button_editor_disable", {})
    end
    CustomGameEventManager:Send_ServerToAllClients("meepo_spore_notification", {text = "meepo_spore_notification_editor_disable"})
end

function HeroEditor:InitTimer()
    if HeroEditor.init then return end
    HeroEditor.init = true
    Timers:CreateTimer(1, function()
        HeroEditor:TimerStage()
        return 1
    end)
    Timers:CreateTimer(1, function()
        HeroEditor:NetworthDefender()
        return 10
    end)
end

function HeroEditor:TimerStage()
    HeroEditor.SKELETON_SPAWN_DELAY_SAVE["dire"] = HeroEditor.SKELETON_SPAWN_DELAY_SAVE["dire"] - 1
    HeroEditor.SKELETON_SPAWN_DELAY_SAVE["radiant"] = HeroEditor.SKELETON_SPAWN_DELAY_SAVE["radiant"] - 1
    if HeroEditor.SKELETON_SPAWN_DELAY_SAVE["dire"] <= 0 then
        HeroEditor.SKELETON_SPAWN_DELAY_SAVE["dire"] = HeroEditor.SKELETON_SPAWN_DELAY + RandomInt(-60, 60)
        HeroEditor:SpawnRandomBones("dire")
    end
    if HeroEditor.SKELETON_SPAWN_DELAY_SAVE["radiant"] <= 0 then
        HeroEditor.SKELETON_SPAWN_DELAY_SAVE["radiant"] = HeroEditor.SKELETON_SPAWN_DELAY + RandomInt(-60, 60)
        HeroEditor:SpawnRandomBones("radiant")
    end
    if HeroEditor.CURRENT_STATE == nil or HeroEditor.CURRENT_STATE == 0 then 
        return 
    end
    if not HeroEditor.CURRENT_TIME or HeroEditor.CURRENT_TIME <= 0 then
        HeroEditor.CURRENT_TIME = HeroEditor.STAGES_UNIQUE_TIME[HeroEditor.CURRENT_STATE]
        if not HeroEditor.STAGES_UNIQUE_TIME[HeroEditor.CURRENT_STATE] then
            HeroEditor:StartStageForInfinity()
            return
        end
    end
    if HeroEditor.IS_INFINITY_EDITOR_TIME then return end
    if not HeroEditor.IS_EDITOR_ENABLE then
        HeroEditor.CURRENT_TIME = HeroEditor.CURRENT_TIME - 1
        CustomGameEventManager:Send_ServerToAllClients("event_timer_spore_editor_start", {time = HeroEditor.CURRENT_TIME} )
    end
    if HeroEditor.CURRENT_TIME <= 0 then
        HeroEditor.CURRENT_STATE = HeroEditor.CURRENT_STATE + 1
        HeroEditor:EnableEditorForAll()
        local time = HeroEditor.TIME_TO_DISABLE_EDITOR
        local full_disabled = false
        HeroEditor.PLAYERS_EDITOR_SUCCESS = {}
        Timers:CreateTimer(0, function()
            time = time - 1
            CustomGameEventManager:Send_ServerToAllClients("event_timer_spore_editor_start", {time = time, is_active_editor = 1} )
            if time <= 0 or #HeroEditor.PLAYERS_EDITOR_SUCCESS >= #HeroEditor.PLAYERS_IDS_SAVE then
                HeroEditor:DisableEditorForAll()
                HeroEditor.IS_EDITOR_ENABLE = false
                return
            end
            return 1
        end)
    end
end

function HeroEditor:StartStageForInfinity()
    CustomGameEventManager:Send_ServerToAllClients("event_timer_spore_editor_start", {infinity = true} )
    if HeroEditor.IS_EDITOR_ENABLE then return end
    HeroEditor.CURRENT_STATE = HeroEditor.CURRENT_STATE + 1
    HeroEditor:EnableEditorForAll(true)
    HeroEditor.IS_EDITOR_ENABLE = true
end

function HeroEditor:OnChooseItemEvent(params)
    local item_name = params.item_name
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    HeroEditor:CreateItemForHero(hero, item_name)
end

function HeroEditor:SporeOnCancelItemEvent(params)
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    local index = params.index
    local get_delete_item_name = hero.hero_items[index]
    HeroEditor:DeleteItem(hero, index)
    Timers:CreateTimer(FrameTime(), function()
        HeroEditor:UpdaterItems(hero)
    end)
    if get_delete_item_name and get_delete_item_name:GetModelName() == "models/wings/1.vmdl" then
        HeroEditor:OnSelectedAbilityListEvent({PlayerID = player_id, ability_name = "empty_3_custom", ability_slot = 4})
        HeroEditor:OnSelectedAbilityListEvent({PlayerID = player_id, ability_name = "empty_4_custom", ability_slot = 5})
    end
    EmitSoundOnClient("underdraft_reroll", PlayerResource:GetPlayer(hero:GetPlayerOwnerID()))
end

function HeroEditor:SporeLockedItemEvent(params)
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    local index = params.index
    local get_delete_item_name = hero.hero_items[index]
    if get_delete_item_name then
        local modifier_unselectable_custom = get_delete_item_name:FindModifierByName("modifier_unselectable_custom")
        if modifier_unselectable_custom then
            modifier_unselectable_custom:Destroy()
        else
            modifier_unselectable_custom = get_delete_item_name:AddNewModifier(get_delete_item_name, nil, "modifier_unselectable_custom", {})
        end
    end
    Timers:CreateTimer(FrameTime(), function()
        HeroEditor:UpdaterItems(hero)
    end)
    --EmitSoundOnClient("underdraft_reroll", PlayerResource:GetPlayer(hero:GetPlayerOwnerID()))
end

function HeroEditor:ClearNotPrivateItems(hero)
    for index, item_handle in pairs(hero.hero_items) do
        if item_handle and not item_handle:IsNull() and not item_handle.merge_parent then
            HeroEditor:DeleteItem(hero, index, item_handle)
        end
    end
    HeroEditor:UpdaterItems(hero)
end

function HeroEditor:DeleteItem(hero, index, item_handle)
    local find_item = item_handle or hero.hero_items[index]
    if find_item then
        local get_item_info = HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[hero:GetPlayerOwnerID()][find_item:GetModelName()]
        if get_item_info then
            local item_cost = find_item.price_cost or 0
            hero:UpdateDNKCounter(item_cost)
            hero.hero_items[index] = nil
            if find_item.merge_parent then
                HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][find_item.merge_parent] = nil
            end
            find_item.merge_parent = nil
            Timers:CreateTimer(FrameTime(), function()
                UTIL_Remove(find_item)
                HeroEditor:UpdatePlayerOtherCostItems(hero:GetPlayerOwnerID())
            end)
        end
    end
end

function HeroEditor:UpdaterItems(hero)
    local player_hero_items_list = HeroEditor:GetPlayerRealItemsList(hero)
    CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_update_trash_can", {list = player_hero_items_list})
    CustomNetTables:SetTableValue("player_items", tostring(hero:GetPlayerOwnerID()), player_hero_items_list)
end

function HeroEditor:GetPlayerRealItemsList(hero)
    local player_hero_items_list = {}
    for index, item_handle in pairs(hero.hero_items) do
        if item_handle and not item_handle:IsNull() and not item_handle.IsCopyItem then
            local item_enable = 0
            if item_handle.modifier and not item_handle.modifier:IsNull() then
                item_enable = item_handle.modifier:GetStackCount()
            end
            local item_locked = 0
            if item_handle:HasModifier("modifier_unselectable_custom") then
                item_locked = 1
            end
            table.insert(player_hero_items_list, {index = index, item_name = item_handle:GetModelName(), has_attach = item_handle.merge_parent ~= nil, item_enable = item_enable, creation_time = item_handle.CreationTime, item_locked = item_locked})
        end
    end
    table.sort(player_hero_items_list, function(a, b) return a.creation_time < b.creation_time end)
    return player_hero_items_list
end

function HeroEditor:IsPlayerHasItemByName(item_name, hero)
    local player_hero_items_list = HeroEditor:GetPlayerRealItemsList(hero)
    for _, data_item in pairs(player_hero_items_list) do
        if string.find(data_item.item_name, item_name) then
            return true
        end
    end
    return false
end

function HeroEditor:CreateItemForHero(hero, model_name, copy_original, no_price)
    local spawn_direction = hero:GetLeftVector()
    if hero.CURRENT_FORWARD_VECTOR == "down" then
        spawn_direction = hero:GetRightVector()
    end
    local position = (hero:GetAbsOrigin() + spawn_direction * 200) + Vector(0,0,100)
    if not hero:IsIllusion() then
        if not hero:HasModifier("modifier_editor_active") then return end
    end
    local item_cost = 0
    local item_level = 1
    if not no_price then
        local get_item_info = HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[hero:GetPlayerOwnerID()][model_name]
        if get_item_info then
            item_cost = get_item_info["price"] or 0
            item_level = get_item_info["level_need"] or 1
            if HeroEditor.HERO_DNK_COUNTER[hero:GetPlayerOwnerID()] < item_cost then return end
            if hero:GetLevel() < item_level then return end
            hero:UpdateDNKCounter(-item_cost)
        end
        if HeroEditor:IsPlayerHasItemByName("wings", hero) then
            if string.find(model_name, "wings") then
                return
            end
        end
    end
    local teleport_forward = HeroEditor.REGISTER_POINTS_FORWARD[hero:GetPlayerOwnerID()]
    local npc_dota_donate_item_illusion = CreateUnitByName("npc_dota_donate_item_illusion", Vector(0,0,-500), false, nil, nil, hero:GetTeamNumber())
    npc_dota_donate_item_illusion.CreationTime = GameRules:GetGameTime()
    npc_dota_donate_item_illusion:SetModel(model_name)
    npc_dota_donate_item_illusion:SetOriginalModel(model_name)
    npc_dota_donate_item_illusion:SetAbsOrigin(position)
    npc_dota_donate_item_illusion:SetDayTimeVisionRange(0)
    npc_dota_donate_item_illusion:SetNightTimeVisionRange(0)
    npc_dota_donate_item_illusion:AddNewModifier(hero, nil, "modifier_npc_dota_donate_item_illusion", {})
    npc_dota_donate_item_illusion:SetForwardVector(teleport_forward)
    npc_dota_donate_item_illusion.price_cost = item_cost
    if copy_original then
        npc_dota_donate_item_illusion.IsCopyItem = copy_original
        npc_dota_donate_item_illusion:AddNewModifier(npc_dota_donate_item_illusion, nil, "modifier_unselectable_custom", {})
    else
        if not hero:IsIllusion() then
            local particle = ParticleManager:CreateParticleForTeam("particles/ui_mouseactions/ping_custom.vpcf", PATTACH_WORLDORIGIN, nil, hero:GetTeamNumber())
            ParticleManager:SetParticleControl(particle, 0, position)
            ParticleManager:ReleaseParticleIndex(particle)
            EmitSoundOnClient("ui.inv_drop_robes", PlayerResource:GetPlayer(hero:GetPlayerOwnerID()))
            EmitSoundOnClient("ui.crafting_gem_applied", PlayerResource:GetPlayer(hero:GetPlayerOwnerID()))
        end
    end
    if not hero:IsIllusion() then
        npc_dota_donate_item_illusion:SetAbsOrigin(position)
        hero.hero_items[npc_dota_donate_item_illusion:entindex()] = npc_dota_donate_item_illusion
        HeroEditor:UpdaterItems(hero)
        HeroEditor:UpdatePlayerOtherCostItems(hero:GetPlayerOwnerID())
    end
    return npc_dota_donate_item_illusion
end

function HeroEditor:OnWearableChangePositionEvent(params)
    local origin = Vector(params.x, params.y, params.z)
    local hero = PlayerResource:GetSelectedHeroEntity(params.PlayerID)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    local entity = nil
    local child = hero.hero_items[params.index]
    local attachments_list = HeroEditor.attachments_list
    if hero.CURRENT_FORWARD_VECTOR == "down" then
        attachments_list = HeroEditor.attachments_list_back
    end
    local origin_draw = child:GetAbsOrigin()
    local find_nearest_attachments = nil
    local attachments_sort = {}
    -- Отображение центра атача в тулзах
    if IsInToolsMode() then
        DebugDrawSphere(origin_draw, Vector(0,255,0), 255, 2, true, FrameTime())
    end
    -- Отбираем атачи не используемые
    for _, attach in pairs(attachments_list) do
        local is_enable_attach = true
        if HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][attach] and HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][attach] ~= child then
            is_enable_attach = false
        end
        if is_enable_attach then
            table.insert(attachments_sort, {name = attach, distance = (hero:GetAttachmentOrigin(hero:ScriptLookupAttachment(attach)) - Vector(params.x, params.y, params.z)):Length2D()})
        end
    end
    -- Сортируем атачи по дальности
    table.sort(attachments_sort, function(a,b) return ( a.distance < b.distance ) end)
    -- Проходим по атачам
    for _, attach_inf in pairs(attachments_sort) do
        local attach = attach_inf.name
        local attach_origin = hero:GetAttachmentOrigin(hero:ScriptLookupAttachment(attach))
        -- Отображение точек для предметов
        if IsInToolsMode() then
            DebugDrawSphere(attach_origin, Vector(255,0,0), 255, 2, true, FrameTime())
        end
        local diff_checkout = Vector(params.x, params.y, params.z)
        diff_checkout.y = 0
        local diff_checkout_2 = hero:GetAttachmentOrigin(hero:ScriptLookupAttachment(attach))
        diff_checkout_2.y = 0
        local attach_diff = (diff_checkout - diff_checkout_2):Length2D()
        local height_diff = math.abs(diff_checkout.z - (diff_checkout_2.z))
        if (attach_diff < 10 and height_diff < 10 and not find_nearest_attachments) then
            find_nearest_attachments = attach
        end
    end
    if child then
        local child_origin = child:GetAbsOrigin()
        if find_nearest_attachments then
            HeroEditor:FollowEntityCustom(child, find_nearest_attachments, hero)
        else
            if child.current_animation then
                child:RemoveGesture(child.current_animation)
                child.current_animation = nil
            end
            local teleport_forward = HeroEditor.REGISTER_POINTS_FORWARD[hero:GetPlayerOwnerID()]
            child:SetAbsOrigin(origin)
            child:SetForwardVector(teleport_forward)
            HeroEditor:FollowEntityCustom(child, nil, hero)
        end
    end
end

function HeroEditor:FollowEntityCustom(child, parent, hero)
    local save_merge_parent = child.merge_parent
    child.merge_parent = parent
    -- Если предмет снимается от атачмента или внезапно меняется на другой атачмент
    if parent == nil or (save_merge_parent ~= nil and save_merge_parent ~= parent) then
        if child.timer_parent then 
            Timers:RemoveTimer(child.timer_parent)
            child.timer_parent = nil
        end
        if save_merge_parent then
            HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][save_merge_parent] = nil
        end
        if child.modifier and not child.modifier:IsNull() then
            child.modifier:Destroy()
        end
        if (save_merge_parent ~= nil and save_merge_parent ~= parent) then
            HeroEditor:UpdaterItems(hero)
        end
        child:SetParent(nil, "")
        if not hero:IsIllusion() then
            EmitSoundOnClient("crafting_gem_drop", PlayerResource:GetPlayer(hero:GetPlayerOwnerID()))
        end
        local modifier_unselectable_custom = child:FindModifierByName("modifier_unselectable_custom")
        if modifier_unselectable_custom then
            modifier_unselectable_custom:Destroy()
        end
        return
    end
    -- Если предмет уже имеет атачмент и он не изменился
    if child.timer_parent then return end
    local current_model = child:GetModelName()
    local item_full_info = HeroEditor.ITEM_INFOMARTION_FULL[current_model]
    -- Должна ли измениться модель предмета взависимости от атачмента
    if item_full_info and item_full_info["change_model_from_attachment"] then
        if item_full_info["change_model_from_attachment"][parent] then
            child:SetModel(item_full_info["change_model_from_attachment"][parent])
            child:SetOriginalModel(item_full_info["change_model_from_attachment"][parent])
            -- Изменение информации о предмете, если он изменил модель
            current_model = child:GetModelName()
            item_full_info = HeroEditor.ITEM_INFOMARTION_FULL[current_model]
        end
    end
    -- Расположения
    local attachment = hero:ScriptLookupAttachment(parent)
    local origin = hero:GetAttachmentOrigin(attachment)
    local forward = hero:GetAttachmentForward(attachment)
    local angles = hero:GetAttachmentAngles(attachment)
    local offset = Vector(0, 0, 0) * 1 * hero:GetModelScale()
    angles = QAngle(angles.x, angles.y, angles.z)

    -- Изменение расположения Custom
    if item_full_info then
        if item_full_info["origin_between"] and item_full_info["origin_between"][parent] then
            offset = Vector(tonumber(item_full_info["origin_between"][parent].x), tonumber(item_full_info["origin_between"][parent].y), tonumber(item_full_info["origin_between"][parent].z)) * 1 * hero:GetModelScale()
            --origin = origin + item_full_info["origin_between"][parent]
        end
        if item_full_info["rotate_between"] and item_full_info["rotate_between"][parent] then
            local custom_rotate_data = item_full_info["rotate_between"][parent]
            angles = RotateOrientation(angles, RotationDelta(QAngle(custom_rotate_data.x, custom_rotate_data.y, custom_rotate_data.z), QAngle(0,0,0)))
        end
    end

    origin = origin + RotatePosition(Vector(0,0,0), angles, offset)

    -- Изменение расположения уже у предмета
    child:SetAbsOrigin(origin)
    child:SetAngles(angles.x, angles.y, angles.z)
    child:SetParent(hero, parent)
    -- Сохранение предмета в слот атачмента
    HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][parent] = child
    -- Если это скопированный предмет, то надо сохранить атачмент от оригинала
    local save_attach_double = nil
    if child.IsCopyItem then
        save_attach_double = child.IsCopyItem.merge_parent
    end
    -- Если это не копирующий предмет и мы его присоединяем, то вот это все
    if not child.IsCopyItem and child.merge_parent then
        child.modifier = hero:AddNewModifier(hero, nil, "modifier_item_buff_custom", {item_name = child:GetModelName()})
        if not hero:IsIllusion() then
            EmitSoundOnClient("ui.crafting_confirm_socket", PlayerResource:GetPlayer(hero:GetPlayerOwnerID()))
        end
        HeroEditor:UpdaterItems(hero)
        -- child.particle = ParticleManager:CreateParticle("particles/shade_smooth.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, hero)
        -- ParticleManager:SetParticleControlEnt(child.particle, 0, hero, PATTACH_POINT_FOLLOW, parent, hero:GetAbsOrigin(), true)
        -- child.modifier:AddParticle(child.particle, true, false, -1, false, false)
    end
    -- Обновление анимаций итд
    HeroEditor:UpdateFollowChild(child, hero, save_attach_double)
    -- Создание зеркального предмета
    if item_full_info and item_full_info["copy_attachment"] and item_full_info["copy_attachment"][parent] and not child.IsCopyItem then
        local copy_item = HeroEditor:CreateItemForHero(hero, child:GetModelName(), child, true)
        if copy_item then
            HeroEditor:FollowEntityCustom(copy_item, item_full_info["copy_attachment"][parent], hero)
        end
    end
end

function HeroEditor:UpdateFollowChild(child, hero, save_attach_double)
    local save_merge_parent = child.merge_parent
    child.timer_parent = Timers:CreateTimer(0, function()
        if child.timer_parent == nil then return end
        
        -- Открепление зеркального предмета, если родитель откреплен
        if child.IsCopyItem and (child.IsCopyItem:IsNull() or (not child.IsCopyItem.merge_parent or save_attach_double ~= child.IsCopyItem.merge_parent)) then
            if child.modifier and not child.modifier:IsNull() then
                child.modifier:Destroy()
            end
            if save_merge_parent then
                HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][save_merge_parent] = nil
            end
            child.timer_parent = nil
            UTIL_Remove(child)
            return
        end

        -- Открепление предмета
        if child.merge_parent == nil then
            if save_merge_parent then
                HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][save_merge_parent] = nil
            end
            if child.modifier and not child.modifier:IsNull() then
                child.modifier:Destroy()
            end
            local modifier_unselectable_custom = child:FindModifierByName("modifier_unselectable_custom")
            if modifier_unselectable_custom then
                modifier_unselectable_custom:Destroy()
            end
            child.timer_parent = nil
            return
        end
        
        -- Таймер был принудительно удален
        if child.timer_parent == nil then
            if save_merge_parent then
                HeroEditor.LOCKED_SLOTS[hero:GetPlayerOwnerID()][save_merge_parent] = nil
            end
            if child.modifier and not child.modifier:IsNull() then
                child.modifier:Destroy()
            end
            local modifier_unselectable_custom = child:FindModifierByName("modifier_unselectable_custom")
            if modifier_unselectable_custom then
                modifier_unselectable_custom:Destroy()
            end
            return
        end

        if not child.IsCopyItem then
            if hero.ALL_ITEMS_LOCKED == 1 then
                if not child:HasModifier("modifier_unselectable_custom") then
                    child:AddNewModifier(child, nil, "modifier_unselectable_custom", {})
                end
            else
                local modifier_unselectable_custom = child:FindModifierByName("modifier_unselectable_custom")
                if modifier_unselectable_custom then
                    modifier_unselectable_custom:Destroy()
                end
            end
        end

        -- Смена анимаций
        if string.find(hero:GetSequence(), "idle") then
            child:ChangeAnimation(ACT_DOTA_IDLE, true)
        elseif string.find(hero:GetSequence(), "run") then
            child:ChangeAnimation(ACT_DOTA_RUN, true)
        elseif string.find(hero:GetSequence(), "spawn") then
            child:ChangeAnimation(ACT_DOTA_IDLE, true)
        elseif string.find(hero:GetSequence(), "attack") then
            child:ChangeAnimation(ACT_DOTA_ATTACK, true)
        end
        return FrameTime()
    end)
end

function HeroEditor:AddAbilityToList(player_id, ability_name)
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    if HeroEditor.PLAYER_ABILITIES_LIST[player_id][ability_name] then return end
    HeroEditor.PLAYER_ABILITIES_LIST[player_id][ability_name] = true
    local ability_data = GetAbilityKeyValuesByName(ability_name)
    if ability_data then
        HeroEditor.ABILITIES_TYPE_ULTIMATES[ability_name] = ability_data["AbilityType"]
        CustomNetTables:SetTableValue("editor_data", "editor_abilities_type", HeroEditor.ABILITIES_TYPE_ULTIMATES)
    end
    CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST[player_id])
    return ability_name
end

function HeroEditor:RemoveAbilityFromList(player_id, ability_name)
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    HeroEditor.PLAYER_ABILITIES_LIST[player_id][ability_name] = nil
    for slot_id, ability_name_in_slot in pairs(HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id]) do
        if ability_name_in_slot == ability_name then
            local save_ability_from_new_slot = "empty_"..(slot_id-1).."_custom"
            HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][slot_id] = save_ability_from_new_slot
        end
    end
    CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_current_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id])
    CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST[player_id])
end

function HeroEditor:AddAbility(target, ability_name, slot)
    if target:HasAbility(ability_name) then return end
    local ability = target:AddAbility(ability_name)
    if ability then
        ability:SetLevel(0)
    end
    target:SwapAbilities("empty_"..slot.."_custom", ability_name, false, true)
    table.insert(target.abilities_list, ability)
    return ability
end

function HeroEditor:RemoveAbilityHandle(hero, ability_handle)
    local player_has_shadowraze = false
    for i=0, 5 do
        if hero:GetAbilityByIndex(i) and string.find(hero:GetAbilityByIndex(i):GetAbilityName(), "shadowraze") and hero:GetAbilityByIndex(i) ~= ability_handle then
            player_has_shadowraze = true
        end
    end
    local stacks = ability_handle:GetLevel()
    if not player_has_shadowraze then
        hero:SetAbilityPoints(hero:GetAbilityPoints() + stacks)
    end
    hero:SwapAbilities(ability_handle:GetAbilityName(), "empty_"..ability_handle:GetAbilityIndex().."_custom", false, true)
    hero:RemoveAbilityByHandle(ability_handle)
end

function HeroEditor:OnSelectedAbilityListEvent(params)
    local ability_name = params.ability_name
    local ability_slot = params.ability_slot
    local player_id = params.PlayerID
    local is_copy = false
    for slot_id, ability_name_in_slot in pairs(HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id]) do
        if ability_name_in_slot == ability_name then
            if slot_id ~= ability_slot then
                local save_ability_from_slot_copy = HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][slot_id]
                local save_ability_from_new_slot = HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][ability_slot]
                if string.find(save_ability_from_new_slot, "empty") then
                    save_ability_from_new_slot = "empty_"..(slot_id-1).."_custom"
                end
                HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][ability_slot] = save_ability_from_slot_copy
                HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][slot_id] = save_ability_from_new_slot
                is_copy = true
                break
            end
        end
    end
    if not is_copy then
        HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][ability_slot] = ability_name
    end
    CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_current_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id])
end

function HeroEditor:CopyIllusion(spawnedUnit)
    local player_id = spawnedUnit:GetPlayerOwnerID()
    local original_hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not original_hero then return end
    spawnedUnit.illusion_items = {}
    spawnedUnit:AddNewModifier(spawnedUnit, nil, "modifier_item_illusion_custom", {})
    for index, item_handle in pairs(original_hero.hero_items) do
        if item_handle and not item_handle:IsNull() and item_handle.merge_parent then
            local copy_item = HeroEditor:CreateItemForHero(spawnedUnit, item_handle:GetModelName(), nil, true)
            if copy_item then
                copy_item:AddNewModifier(copy_item, nil, "modifier_illusion", {})
                HeroEditor:FollowEntityCustom(copy_item, item_handle.merge_parent, spawnedUnit)
                table.insert(spawnedUnit.illusion_items, copy_item)
            end
        end
    end
    for i=0, spawnedUnit:GetAbilityCount()-1 do
        local hAbility = spawnedUnit:GetAbilityByIndex(i)
        if hAbility and not string.find(hAbility:GetAbilityName(), "special_bonus") then
            spawnedUnit:RemoveAbility(hAbility:GetAbilityName())
        end
    end
    for i=0, original_hero:GetAbilityCount()-1 do
        local hOriginalHeroAbility = original_hero:GetAbilityByIndex(i)
        if hOriginalHeroAbility and hOriginalHeroAbility.GetAbilityName then
            local sOriginalAbilityName = hOriginalHeroAbility:GetAbilityName()
            if not string.find(sOriginalAbilityName, "special_bonus") then
                local hNewAbility = spawnedUnit:AddAbility(sOriginalAbilityName)
                local nLevel = hOriginalHeroAbility:GetLevel()  
                if hNewAbility and not hNewAbility:IsNull() then
                    hNewAbility:SetHidden(hOriginalHeroAbility:IsHidden())
                    if nLevel > 0 then
                        hNewAbility:SetLevel(nLevel)
                    end
                end
            end
        end
    end
end

function HeroEditor:SetPlayerReRandomFreeAbilities(hero, player_id)
    local all_abilities = HeroEditor.PLAYER_ABILITIES_LIST[player_id]
    for slot_id=1, 6 do
        local is_agree_random = true
        if slot_id == 4 or slot_id == 5 then
            if not HeroEditor:IsPlayerHasItemByName("models/wings/1.vmdl", hero) then
                is_agree_random = false
            end
        end
        if string.find(HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][slot_id], "empty_") and is_agree_random then
            local get_ability_free = nil
            for ab_name, _ in pairs(all_abilities) do
                get_ability_free = ab_name
                for i=1, 6 do
                    if HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][i] == ab_name then
                        get_ability_free = nil
                    end
                end
                if slot_id == 6 and HeroEditor.ABILITIES_TYPE_ULTIMATES[ab_name] ~= "ABILITY_TYPE_ULTIMATE" then
                    get_ability_free = nil
                end
                if slot_id ~= 6 and HeroEditor.ABILITIES_TYPE_ULTIMATES[ab_name] == "ABILITY_TYPE_ULTIMATE" then
                    get_ability_free = nil
                end
                if get_ability_free then
                    break
                end
            end
            if get_ability_free then
                HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id][slot_id] = get_ability_free
                CustomNetTables:SetTableValue("player_abilities", "player_abilities_list_current_"..player_id, HeroEditor.PLAYER_ABILITIES_LIST_CURRENT[player_id])
            end
        end
    end
end

function HeroEditor:GenerateItemsForPlayer(player_id)
    HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id] = {}
    HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id] = table.deepcopy(HeroEditor.ITEM_INFOMARTION)

    HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][0] = {} -- Головы
    HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][1] = {} -- Руки
    HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][2] = {} -- Ноги

    HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 2)
    HeroEditor:GenerateItem(player_id, 0, 1, 3, HeroEditor.head_stats_table[2], 2, 2, 1)
    HeroEditor:GenerateItem(player_id, 0, 1, 2, HeroEditor.head_stats_table[3], 3, 2, 2)

    HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 1)
    HeroEditor:GenerateItem(player_id, 1, 1, 3, HeroEditor.hands_stats_table[2], 2, 1, 1)
    HeroEditor:GenerateItem(player_id, 1, 1, 2, HeroEditor.hands_stats_table[3], 3, 1, 2)

    HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 1)
    HeroEditor:GenerateItem(player_id, 2, 1, 3, HeroEditor.legs_stats_table[2], 2, 1, 1)
    HeroEditor:GenerateItem(player_id, 2, 1, 2, HeroEditor.legs_stats_table[3], 3, 1, 2)

    if SPORE_ADMIN_SETTING_GIVE_ALL_ITEMS then
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 0, 1, 4, HeroEditor.head_stats_table[1], 1, 0)

        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 1, 1, 4, HeroEditor.hands_stats_table[1], 1, 0)

        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
        HeroEditor:GenerateItem(player_id, 2, 1, 4, HeroEditor.legs_stats_table[1], 1, 0)
    end

    for _, item_name in pairs(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][3]) do
        if HeroEditor.ITEM_INFOMARTION_FULL[item_name] then
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name] = table.deepcopy(HeroEditor.ITEM_INFOMARTION_FULL[item_name])
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["origin_between"] = nil
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["rotate_between"] = nil
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["change_model_from_attachment"] = nil
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["copy_attachment"] = nil
        end
    end
    
    for _, item_name in pairs(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][4]) do
        if HeroEditor.ITEM_INFOMARTION_FULL[item_name] then
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name] = table.deepcopy(HeroEditor.ITEM_INFOMARTION_FULL[item_name])
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["origin_between"] = nil
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["rotate_between"] = nil
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["change_model_from_attachment"] = nil
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["copy_attachment"] = nil
        end
    end

    HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id] = table.deepcopy(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][4])

    if not SPORE_ADMIN_SETTING_OPEN_ALL_OTHER then
        HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][4] = {} -- прочее
    end

    local hidden_items = {}
    for item_name, item_data in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id]) do
        if item_data["hidden"] then
            table.insert(hidden_items, item_name)
        end
    end

    HeroEditor.HIDDEN_ITEMS_LIST[player_id] = hidden_items
    CustomNetTables:SetTableValue("spore_items", "items_hidden_"..tostring(player_id), HeroEditor.HIDDEN_ITEMS_LIST[player_id])
    CustomNetTables:SetTableValue("spore_items", "items_info_"..tostring(player_id), HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id])
    CustomNetTables:SetTableValue("spore_items", "items_list_"..tostring(player_id), HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id])
end

function HeroEditor:GenerateItem(player_id, table_id, counter_start, counter, table_stats, price_numb, price_mult, count_empty)
    for i=counter_start, counter do
        if #HeroEditor.free_table[table_id] == 0 then
            HeroEditor.free_table[table_id] = table.deepcopy(HeroEditor.ITEM_INFOMARTION[table_id])
        end
        local random_item = table.remove(HeroEditor.free_table[table_id], RandomInt(1, #HeroEditor.free_table[table_id]))
        if not HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item] then
            table.insert(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][table_id], random_item)
            if HeroEditor.ITEM_INFOMARTION_FULL[random_item] then
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item] = table.deepcopy(HeroEditor.ITEM_INFOMARTION_FULL[random_item])
                -- Включение значений
                for bonus_name, value in pairs(table_stats[i]) do
                    HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"][bonus_name] = value
                end
                -- Изменение значений дебаффов
                if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["debuffs"] then
                    for stat_name, value in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"]) do
                        if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["debuffs"][stat_name] then
                            value = value * (1 + (HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["debuffs"][stat_name] / 100))
                            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"][stat_name] = value
                        end
                    end
                end
                -- Дополнительные баффы
                if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["buffs"] and HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"]["level"] then
                    for stats_name, value in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["buffs"]) do
                        local current_value = value
                        if type(value) == "table" then
                            current_value = current_value[HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"]["level"]]
                        end
                        HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"][stats_name] = (HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"][stats_name] or 0) + current_value
                    end
                end
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["origin_between"] = nil
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["rotate_between"] = nil
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["change_model_from_attachment"] = nil
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["copy_attachment"] = nil
            end
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["price"] = (HeroEditor.prices_list[price_numb][i] * price_mult)
            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["level_need"] = HeroEditor.levels_list[price_numb][i]
            local modified_hand = nil
            if string.find(random_item, "models/hands/") then
                modified_hand = string.gsub(random_item, "(.+)%.(.+)", "%1_left.%2")
            end
            if modified_hand then
                if HeroEditor.ITEM_INFOMARTION_FULL[modified_hand] then
                    HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand] = table.deepcopy(HeroEditor.ITEM_INFOMARTION_FULL[modified_hand])
                    -- Включение значений
                    for bonus_name, value in pairs(table_stats[i]) do
                        HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["stats"][bonus_name] = value
                    end
                    -- Изменение значений дебаффов
                    if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["debuffs"] and HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"]["level"] then
                        for stat_name, value in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["stats"]) do
                            if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["debuffs"][stat_name] then
                                value = value * (1 - (HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["debuffs"][stat_name] / 100))
                                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["stats"][stat_name] = value
                            end
                        end
                    end
                    -- Дополнительные баффы
                    if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["buffs"] then
                        for stats_name, value in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["buffs"]) do
                            local current_value = value
                            if type(value) == "table" then
                                current_value = current_value[HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["stats"]["level"]]
                            end
                            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["stats"][stats_name] = (HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["stats"][stats_name] or 0) + current_value
                        end
                    end
                end
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["price"] = (HeroEditor.prices_list[price_numb][i] * price_mult)
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["level_need"] = HeroEditor.levels_list[price_numb][i]
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["origin_between"] = nil
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["rotate_between"] = nil
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["change_model_from_attachment"] = nil
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][modified_hand]["copy_attachment"] = nil
            end
            if not SPORE_ADMIN_SETTING_ALLOW_OPEN_ITEMS_START then
                local valid_i_values = 
                {
                    [2] = {2},
                    [3] = {2, 3},
                    [4] = {3, 4}
                }
                local valid_indices = valid_i_values[counter]
                if valid_indices then
                    for _, valid_i in ipairs(valid_indices) do
                        if i == valid_i then
                            HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_item]["hidden"] = true
                            break
                        end
                    end
                end
            end
        end
    end
    if count_empty then
        for i=1, count_empty do
            table.insert(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][table_id], "")
        end
    end
end

function HeroEditor:UpdatePlayerOtherCostItems(player_id)
    local other_items_list_counter = 0
    local other_items_list_duplicate = {}
    local hero_items_list = {}
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    for index, item_handle in pairs(hero.hero_items) do
        if item_handle and not item_handle:IsNull() and not item_handle.IsCopyItem then
            table.insert(hero_items_list, item_handle:GetModelName())
        end
    end
    for _, item_name in pairs(hero_items_list) do
        if string.find(item_name, "models/others/") then
            other_items_list_duplicate[item_name] = (other_items_list_duplicate[item_name] or 0) + 1
            other_items_list_counter = other_items_list_counter + 1
        end
    end
    local price = HeroEditor.DEFAULT_OTHER_PRICE
    price = price + (other_items_list_counter * HeroEditor.DEFAULT_OTHER_DUPLICATE_PRICE)
    for item_name, item_info in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id]) do
        if string.find(item_name, "models/others/") then
            local check_price = price
            if HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["base_price"] then
                check_price = HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["base_price"]
                check_price = check_price + (other_items_list_counter * HeroEditor.DEFAULT_OTHER_DUPLICATE_PRICE)
            end
            local bonus_price = 0
            if other_items_list_duplicate[item_name] then
                bonus_price = other_items_list_duplicate[item_name] * HeroEditor.DEFAULT_OTHER_MULTIPLIER_PRICE
            end
            if not HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["is_fixed_price"] then
                HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["price"] = math.min(check_price + bonus_price, HeroEditor.DEFAULT_OTHER_MAX_PRICE)
                HeroEditor.ITEM_PRICES_UNIQUE[player_id][item_name] = HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][item_name]["price"]
            end
        end
    end
    CustomNetTables:SetTableValue("spore_items", "items_info_price_"..tostring(player_id), HeroEditor.ITEM_PRICES_UNIQUE[player_id])
    CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_update_items_info", {})
end

function HeroEditor:AddSkeletonToPlayer(player_id, origin)
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    local dnk_counter = HeroEditor.SKELETON_DNK_COUNTER_BASE
    local time = math.floor(GameRules:GetDOTATime(false, false) / 60)
    local mult = math.floor(time / HeroEditor.SKELETON_DNK_COUNTER_MINUTES_MULT)
    if mult > 0 then
        dnk_counter = dnk_counter + (mult * HeroEditor.SKELETON_DNK_COUNTER_PER_MINUTE)
    end
    hero:UpdateDNKCounter(dnk_counter, {target = hero, caster = hero})
    local heroes = FindUnitsInRadius(hero:GetTeamNumber(), origin, nil, HeroEditor.SKELETON_DNK_COUNTER_BASE_TEAMMATE_RADIUS, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
    for _, teammate in pairs(heroes) do
        if teammate ~= hero then
            hero:UpdateDNKCounter(HeroEditor.SKELETON_DNK_COUNTER_BASE_TEAMMATE, {target = teammate, caster = teammate})
        end
    end
    HeroEditor:OpenPlayerRandomCategoryItem(player_id, hero, true)
end

function HeroEditor:OpenPlayerRandomCategoryItem(player_id, hero, allow_give_other)
    local hidden_items = {}
    for item_name, item_data in pairs(HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id]) do
        if item_data["hidden"] then
            table.insert(hidden_items, item_name)
        end
    end
    local has_type = nil
    local random_hidden_item = hidden_items[RandomInt(1, #hidden_items)]
    if random_hidden_item then
        HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_hidden_item]["hidden"] = nil
        has_type = HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[player_id][random_hidden_item]["stats"]["mod_type"]
    end
    if allow_give_other then
        for i=1, 3 do
            if #HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id] then
                local new_unique_item = table.remove(HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id], RandomInt(1, #HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id]))
                table.insert(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][4], new_unique_item)
            end
        end
        print("Брат выдал тебе 3 прочих предмета")
    else
        if not random_hidden_item then
            if #HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id] then
                local new_unique_item = table.remove(HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id], RandomInt(1, #HeroEditor.UNIQUE_PLAYER_OTHER_ITEMS[player_id]))
                table.insert(HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id][4], new_unique_item)
            end
            print("Брат ты уже имеешь все предметы, вот тебе одно прочее")
        end
    end
    local pfx = "particles/spore/limb_received.vpcf"
    local pfx_attach = nil
    if has_type then
        if has_type == "heads" then
            pfx_attach = 1
        elseif has_type == "hands" then
            pfx_attach = 2
        elseif has_type == "legs" then
            pfx_attach = 0
        end
    end
    if pfx_attach then
        local particle = ParticleManager:CreateParticle(pfx, PATTACH_OVERHEAD_FOLLOW, hero)
        ParticleManager:SetParticleControl(particle, 1, Vector(pfx_attach,0,0))
        ParticleManager:SetParticleControlEnt(particle, 2, hero, PATTACH_ABSORIGIN_FOLLOW, nil, hero:GetAbsOrigin(), true)
        ParticleManager:ReleaseParticleIndex(particle)
    end
    HeroEditor.HIDDEN_ITEMS_LIST[player_id] = hidden_items
    CustomNetTables:SetTableValue("spore_items", "items_list_"..tostring(player_id), HeroEditor.UNIQUE_PLAYER_ITEMS_LIST[player_id])
    CustomNetTables:SetTableValue("spore_items", "items_hidden_"..tostring(player_id), HeroEditor.HIDDEN_ITEMS_LIST[player_id])
end

function HeroEditor:SpawnRandomBones(team)
    local current_time = math.floor(GameRules:GetDOTATime(false, false) / 60)
    local lines_list = 
    {
        -- top
        {Vector(-6235.14, 4545.8, 128), "top"},
        -- mid
        {Vector(-481.913, -339.56, 16), "mid"},
        -- bot
        {Vector(6078.96, -4873.75, 128), "bot"},
    }
    local jungle_list = 
    {
        -- radiant jungle
        {Vector(497.863, -4411.15, 144), "jungle"},

        -- dire jungle
        {Vector(-920.57, 3898.71, 230.154), "jungle"},
    }
    local positions = {}
    if current_time >= 8 then
        positions = table.join(positions, lines_list)
        positions = table.join(positions, jungle_list)
    else
        positions = table.join(positions, lines_list)
    end
    if team == "radiant" then
        for i=1, 3 do
            local location = Vector(0,0,0)
            if current_time >= 15 then
                location = RandomVector(RandomInt(1, 8000))
                while IsLocationAvailable(location) do
                    location = RandomVector(RandomInt(1, 8000))
                end
            elseif current_time >= 8 then
                local position = table.random(positions)
                location = position[1]
                if position[2] == "jungle" then
                    location = location + RandomVector(RandomInt(300, 2400))
                else
                    location = location + RandomVector(RandomInt(900, 1400))
                end
            else
                local position = positions[i]
                location = position[1]
                if current_time >= 5 then
                    location = location + RandomVector(RandomInt(900, 1400))
                else
                    location = location + RandomVector(700)
                end
            end
            location = GetGroundPosition(location, nil)
            Timers:CreateTimer(RandomInt(5, 10)*i, function()
                CreateModifierThinker(nil, nil, "modifier_spore_skeleton_point", {}, location, DOTA_TEAM_GOODGUYS, false)
            end)
        end
    else
        for i=1, 3 do
            local location = Vector(0,0,0)
            if current_time >= 15 then
                location = RandomVector(RandomInt(1, 8000))
                while IsLocationAvailable(location) do
                    location = RandomVector(RandomInt(1, 8000))
                end
            elseif current_time >= 8 then
                local position = table.random(positions)
                location = position[1]
                if position[2] == "jungle" then
                    location = location + RandomVector(RandomInt(300, 2400))
                else
                    location = location + RandomVector(RandomInt(900, 1400))
                end
            else
                local position = positions[i]
                location = position[1]
                if current_time >= 5 then
                    location = location + RandomVector(RandomInt(900, 1400))
                else
                    location = location + RandomVector(700)
                end
            end
            location = GetGroundPosition(location, nil)
            Timers:CreateTimer(RandomInt(5, 10)*i, function()
                CreateModifierThinker(nil, nil, "modifier_spore_skeleton_point", {}, location, DOTA_TEAM_BADGUYS, false)
            end)
        end
    end
end

function HeroEditor:NetworthDefender()
    local time = math.floor(GameRules:GetDOTATime(false, false) / 60)
    if time < HeroEditor.NETWORTH_DIFFERENCE_BONUS_ACTIVATED then return end
    local networth_dire = 0
    local networth_radiant = 0
    for _, player_id in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        if hero then
            if hero:GetTeam() == DOTA_TEAM_BADGUYS then
                networth_dire = networth_dire + PlayerResource:GetNetWorth(player_id)
            else
                networth_radiant = networth_radiant + PlayerResource:GetNetWorth(player_id)
            end
        end
    end
    local networth_diff = math.abs(networth_dire - networth_radiant)
    local networth_stacks = math.min(math.floor(networth_diff / HeroEditor.NETWORTH_DIFFERENCE_COUNTER), HeroEditor.NETWORTH_DIFFERENCE_MAX_MULTIPLIER)
    for _, player_id in pairs(HeroEditor.PLAYERS_IDS_SAVE) do
        local hero = PlayerResource:GetSelectedHeroEntity(player_id)
        if hero then
            if hero:GetTeam() == DOTA_TEAM_BADGUYS then
                if networth_radiant >= networth_dire and networth_stacks > 0 then
                    local modifier_spore_networth_defender = hero:AddNewModifier(hero, nil, "modifier_spore_networth_defender", {})
                    if modifier_spore_networth_defender then
                        modifier_spore_networth_defender:SetStackCount(networth_stacks)
                    end
                else
                    hero:RemoveModifierByName("modifier_spore_networth_defender")
                end
            else
                if networth_dire >= networth_radiant and networth_stacks > 0 then
                    local modifier_spore_networth_defender = hero:AddNewModifier(hero, nil, "modifier_spore_networth_defender", {})
                    if modifier_spore_networth_defender then
                        modifier_spore_networth_defender:SetStackCount(networth_stacks)
                    end
                else
                    hero:RemoveModifierByName("modifier_spore_networth_defender")
                end
            end
        end
    end
end

function HeroEditor:SporeSwapDirectionEvent(params)
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    local angles = hero:GetAngles()
    local angles_y = math.floor(angles.y)
    if params.change_style == 1 then
        angles_y = angles_y - 30
        if (angles_y < 0) then
            angles_y = 330
        end
    elseif params.change_style == 2 then
        angles_y = angles_y + 30
        if (angles_y > 360) then
            angles_y = 30
        end
    end
    hero:SetAngles(angles.x, angles_y, angles.z)
    if angles_y >= 0 and angles_y <= 180 then
        hero.CURRENT_FORWARD_VECTOR = "up"
    else
        hero.CURRENT_FORWARD_VECTOR = "down"
    end
end

function HeroEditor:SporeLockUnlockEvent(params)
    local player_id = params.PlayerID
    local hero = PlayerResource:GetSelectedHeroEntity(player_id)
    if not hero:HasModifier("modifier_player_model_creator") then return end
    if not hero:HasModifier("modifier_editor_active") then return end
    if hero.ALL_ITEMS_LOCKED == 1 then
        hero.ALL_ITEMS_LOCKED = 0
    elseif hero.ALL_ITEMS_LOCKED == 0 then
        hero.ALL_ITEMS_LOCKED = 1
    end
    CustomGameEventManager:Send_ServerToPlayer(hero:GetPlayerOwner(), "meepo_spore_lock_unlock_items_update", {is_item_unlocked = hero.ALL_ITEMS_LOCKED})
end

HeroEditor:InitConst()
HeroEditor:Init()