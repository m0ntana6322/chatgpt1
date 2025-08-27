// vars
var button_cooldown = false
var save_attach_model = null
var CURRENT_DNK_COUNTER = 0
var ITEMS_INFO_TABLE = CustomNetTables.GetTableValue("spore_items", "items_info_"+ String(Game.GetLocalPlayerID()));
var items_list = CustomNetTables.GetTableValue("spore_items", "items_list")
var PLAYER_ABILITIES_LIST = CustomNetTables.GetTableValue("player_abilities", "player_abilities_list_" + String(Game.GetLocalPlayerID()))
var PLAYER_ABILITIES_LIST_CURRENT = CustomNetTables.GetTableValue("player_abilities", "player_abilities_list_current_" + String(Game.GetLocalPlayerID()))
var camera, scheduleID;
var CURRENT_INDEX_COLLECTION = -1
var ITEM_PRICES_UNIQUE = CustomNetTables.GetTableValue("spore_items", "items_info_price_"+ String(Game.GetLocalPlayerID()));
var ITEM_HIDDEN_LIST = CustomNetTables.GetTableValue("spore_items", "items_hidden_"+ String(Game.GetLocalPlayerID()));
var PLAYER_CURRENT_ITEMS_LIST = CustomNetTables.GetTableValue("player_items", String(Game.GetLocalPlayerID()))
const SMOOTH_FUNCTION = { CONSTANT: 'CONSTANT', LINEAR: 'LINEAR', EXP1_5: 'EXPO: ^1.5', EXP2: 'EXPO: ^2', EXP4: 'EXPO: ^4' };
const cameraDefaults = 
{
    editable: true,
    hideReadonly: true,
    movementEnabled: true,
    distance: 400,
    offset: [0, 0],
    height: 200,
    movementLerpTime: 1,
    rotationEnabled: true,
    pitch: 390,
    yaw: 0,
    rotationMaximumSpeed: 1000,
    rotationAcceleration: 1000,
    rotationDistanceSmoothing: SMOOTH_FUNCTION.EXP1_5,
}

CustomNetTables.SubscribeNetTableListener("player_abilities", UpdateTables);
CustomNetTables.SubscribeNetTableListener("spore_items", UpdateTables);
CustomNetTables.SubscribeNetTableListener("player_items", UpdateTables);

function UpdateTables(table, key, data ) 
{
	if (table == "player_abilities") 
	{
		if (key == "player_abilities_list_" + String(Game.GetLocalPlayerID())) 
		{
            PLAYER_ABILITIES_LIST = data
		}
        else if (key == "player_abilities_list_current_" + String(Game.GetLocalPlayerID())) 
		{
            PLAYER_ABILITIES_LIST_CURRENT = data
            UpdateAbilitiesPanels()
		}
	}
    else if (table == "spore_items") 
	{
		if (key == "items_info_" + String(Game.GetLocalPlayerID())) 
		{
            ITEMS_INFO_TABLE = data
		}
        if (key == "items_info_price_" + String(Game.GetLocalPlayerID())) 
		{
            ITEM_PRICES_UNIQUE = data
		}
        if (key == "items_hidden_" + String(Game.GetLocalPlayerID())) 
		{
            ITEM_HIDDEN_LIST = data
		}
	}
    else if (table == "player_items") 
	{
		if (key == String(Game.GetLocalPlayerID())) 
		{
            PLAYER_CURRENT_ITEMS_LIST = data
            UpdateAbilitiesPanels()
		}
	}
}

function FirstInit()
{
    if (IsSpectator()) { return }
    GameUI.SetRenderBottomInsetOverride(0);
    GameUI.SetRenderTopInsetOverride(0);
    GameUI.SetCameraTerrainAdjustmentEnabled(false)
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_TIMEOFDAY, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_HEROES, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_FLYOUT_SCOREBOARD, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_PREGAME_STRATEGYUI, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_HERO_SELECTION_TEAMS, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_MINIMAP, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_SHOP, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_ITEMS, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_QUICKBUY, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_COURIER, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_PANEL, false );
    ShowTextForPanel($("#InformationPanel"), "#spore_editor_information_description")
    ShowTextForPanel($("#DNKCounterPanel"), "#spore_editor_dnk_counter_description")
    ShowTextForPanel($("#DNKTimerPanel"), "#spore_editor_dnk_timer_description")
}

function UpdateCameraRPG()
{
    scheduleID = undefined;
    camera.update();
    scheduleID = $.Schedule(0, UpdateCameraRPG);
}

function InitCameraRPG()
{
    if (IsSpectator()) { return }
    camera = new Camera();
    if (scheduleID) $.CancelScheduled(scheduleID);
    scheduleID = $.Schedule(0, UpdateCameraRPG);
}

class Camera 
{
    constructor() 
    {
        this.reset();
    }
    reset() 
    {
        this.editable = cameraDefaults.editable;
        this.hideReadonly = cameraDefaults.hideReadonly;
        this.offset = cameraDefaults.offset.slice();
        this.movementLerpTime = cameraDefaults.movementLerpTime;
        this.movementEnabled = cameraDefaults.movementEnabled;
        this.rotationMaximumSpeed = cameraDefaults.rotationMaximumSpeed;
        this.rotationAcceleration = cameraDefaults.rotationAcceleration;
        this.rotationDistanceSmoothing = cameraDefaults.rotationDistanceSmoothing;
        this.rotationEnabled = cameraDefaults.rotationEnabled;
        this.change_default = true
        this.setPitch(cameraDefaults.pitch);
        this.setYaw(cameraDefaults.yaw);
        this.setHeight(cameraDefaults.height);
        this.setDistance(cameraDefaults.distance);
    }
    update() 
    {
        this.updateYaw();
        this.updatePosition();
        this.updateDistance();
    }
    updateDistance() 
    {
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        let targetDistance = cameraDefaults.distance;
        let LerpMovTime = this.movementLerpTime
        const deltaTime = Game.GetGameFrameTime();
        const fps = 1 / (deltaTime > 0 ? deltaTime : 1);
        const sqrtFps = Math.sqrt(fps);
        let lerpTime = Math.sqrt(LerpMovTime / 100) / sqrtFps;
        const currentDistance = this.getDistance();
        const newDistance = lerp(currentDistance, targetDistance, lerpTime); 
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            this.setDistance(newDistance);
        }
    }
    updatePosition() 
    {
        if (this.movementEnabled && this.getSelectedUnits().length > 0) 
        {
            const deltaTime = Game.GetGameFrameTime();
            const fps = 1 / (deltaTime > 0 ? deltaTime : 1);
            const sqrtFps = Math.sqrt(fps);
            const lerpTime = Math.sqrt(this.movementLerpTime / 100) / sqrtFps;
            const targetPosition = this.getTargetPosition();
            this.setPosition(targetPosition, lerpTime);
            this.updateHeight();
        }
    }
    updateYaw() 
    {
        const cameraPos = GameUI.GetCameraPosition();
        const lookAtPos = GameUI.GetCameraLookAtPosition();
        const directions = Game.Normalized( [lookAtPos[0] - cameraPos[0], lookAtPos[1] - cameraPos[1], lookAtPos[2] - cameraPos[2]] )
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        GameEvents.SendCustomGameEventToServer( "GTA_TEST_CAMERA_DIRECTION", {"x":directions[0], "y":directions[1], "z":directions[2]});
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            this.setYaw(190);
            this.setPitch(15);
            this.prevCursorPos = null
            this.setHeight(140);
            this.setDistance(450);
            this.change_default = true
        }
        else
        {
            if (this.change_default)
            {
                this.setHeight(0);
                this.setDistance(1134);
                GameUI.SetCameraPitchMax(60);
                GameUI.SetCameraPitchMin(38);
                GameUI.SetCameraYaw(0);
                this.change_default = false
            }
        }
    }

    getPitch() { return this._pitch; }
    setPitch(value) { this._pitch = normalizeAngle(value, 335, 440); GameUI.SetCameraPitchMin(this._pitch); GameUI.SetCameraPitchMax(this._pitch); }
    getYaw() { return normalizeAngle(GameUI.GetCameraYaw(), -180, 180); }
    setYaw(value) { GameUI.SetCameraYaw(value); }
    getHeight() { return this.height }
    setHeight(value) { this.height = value; }
    updateHeight() 
    {
        let vLookAtPos = GameUI.GetCameraLookAtPosition();
		let flCurOffset = GameUI.GetCameraLookAtPositionHeightOffset();
        let flCameraRawHeight = vLookAtPos[2] - flCurOffset;
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            GameUI.SetCameraLookAtPositionHeightOffset(this.height + this.getTargetPosition()[2] - flCameraRawHeight);
        }
        else
        {
            GameUI.SetCameraLookAtPositionHeightOffset(0);
        }
    }  
    getDistance() { return this._distance; }
    setDistance(value) { this._distance = value; GameUI.SetCameraDistance(value); }
    getPosition() { return GameUI.GetCameraPosition(); }
    setPosition(position, lerp = -1) 
    {
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        if (HasModifier(unit, "modifier_player_model_creator")) 
        {
            GameUI.SetCameraTargetPosition(position, lerp);
        }
    }
    getLookAtPosition() { return GameUI.GetCameraLookAtPosition(); }
    getTargetPosition() 
    {
        const units = this.getSelectedUnits();
        if (units.length == 0) return this.getLookAtPosition();
        const positions = units.map(unit => Entities.GetAbsOrigin(unit));
        let position = addVectors(...positions);
        position = multVector(position, 1 / units.length);
        const angle = this.getYaw() * (Math.PI / 180);
        const cos = Math.cos(angle);
        const sin = Math.sin(angle);
        position = addVectors(position, [
            this.offset[0] * cos - this.offset[1] * sin,
            this.offset[0] * sin + this.offset[1] * cos,
            0
        ]);
        return position;
    }
    getTargetYaw() 
    {
        const units = this.getSelectedUnits();
        if (units.length == 0) return this.getYaw();
        let yaw = 0;
        for (const unit of units) {
            const unitYaw = normalizeAngle(Entities.GetAbsAngles(unit)[1] - 90);
            yaw += unitYaw;
        }
        yaw /= units.length;

        return yaw;
    }
    getYawDistance() 
    {
        return getAngleDistance(normalizeAngle(this.getYaw(), 0, 360), normalizeAngle(this.getTargetYaw(), 0, 360));
    }
    getSelectedUnits() 
    {
        let unit = Players.GetPlayerHeroEntityIndex(Players.GetLocalPlayer());
        const units = Players.GetSelectedEntities(Players.GetLocalPlayer());
        if (units) 
        {
            return units.filter((unit) => Entities.IsAlive(unit));
        }
        return [];
    }
}

function UpdateMouseActions()
{
    if (IsSpectator()) { return }
    const cursor = GameUI.GetCursorPosition();
    const worldPosition = GameUI.GetScreenWorldPosition(cursor);
    let target = FindTargetInPosition(cursor, true)
    if (save_attach_model)
    {
        target = save_attach_model
    }
    if (target != null && GameUI.IsMouseDown( 0 ))
    {
        save_attach_model = target
        if (worldPosition != null)
        {
            GameEvents.SendCustomGameEventToServer( "SPORE_CHANGE_ITEM_POSIITION", {index: target, x: worldPosition[0], y: worldPosition[1], z: worldPosition[2]});
        }
    }
    if (!GameUI.IsMouseDown( 0 ) && save_attach_model)
    {
        save_attach_model = null
    }
    $.Schedule(0.001, UpdateMouseActions)
}

GameEvents.Subscribe("meepo_spore_set_black_screen", meepo_spore_set_black_screen)
function meepo_spore_set_black_screen(data)
{
    let FullBlackScreen = $("#FullBlackScreen")
    if (FullBlackScreen)
    {
        FullBlackScreen.SetHasClass("Visible", data.turn == 1)
    }
}

GameEvents.Subscribe("meepo_spore_open_hero_editor", meepo_spore_open_hero_editor)
function meepo_spore_open_hero_editor()
{
    if (IsSpectator()) { return }
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_TIMEOFDAY, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_HEROES, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_FLYOUT_SCOREBOARD, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_PREGAME_STRATEGYUI, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_HERO_SELECTION_TEAMS, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_MINIMAP, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_SHOP, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_ITEMS, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_QUICKBUY, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_COURIER, false );
    GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_PANEL, false );
    $("#CloseEditorButton").style.opacity = "1"
    $("#EditorMenu").SetHasClass("EditorOpen", true)
    $("#HeroModelSettings").SetHasClass("EditorOpen", true)
    ChangeColletion(0, true)
    UpdatePlayers()
    if (Game.GameStateIs(DOTA_GameState.DOTA_GAMERULES_STATE_GAME_IN_PROGRESS))
    {
        $("#PlayersList").visible = false
    }
    $("#CloseEditorButtonOff").visible = false
    $("#CloseEditorButton").visible = true
    let KillsCounterLine = FindDotaHudElement("KillsCounterLine")
    if (KillsCounterLine)
    {
        KillsCounterLine.style.opacity = "0"
    }
}

GameEvents.Subscribe("meepo_spore_close_hero_editor", meepo_spore_close_hero_editor)
function meepo_spore_close_hero_editor()
{
    if (IsSpectator()) { return }
    $.Schedule(1, function()
    {
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_TIMEOFDAY, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_TOP_HEROES, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_FLYOUT_SCOREBOARD, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_PREGAME_STRATEGYUI, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_HERO_SELECTION_TEAMS, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_MINIMAP, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_SHOP, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_ITEMS, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_QUICKBUY, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_INVENTORY_COURIER, true );
        GameUI.SetDefaultUIEnabled( DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ACTION_PANEL, true );
        let KillsCounterLine = FindDotaHudElement("KillsCounterLine")
        if (KillsCounterLine)
        {
            KillsCounterLine.style.opacity = "1"
        }
    })
    $("#EditorMenu").SetHasClass("EditorOpen", false)
    $("#HeroModelSettings").SetHasClass("EditorOpen", false)
}

GameEvents.Subscribe("meepo_spore_update_items_info", meepo_spore_update_items_info)
function meepo_spore_update_items_info()
{
    DNKUpdater()
}

function ChangeColletion(index, ignore)
{
    if (!ignore)
    {
        if (index == CURRENT_INDEX_COLLECTION) { return }   
    }
    CURRENT_INDEX_COLLECTION = index
    items_list = CustomNetTables.GetTableValue("spore_items", "items_list_" + Players.GetLocalPlayer())
    for (child of $("#CollectionsList").Children())
    {
        child.SetHasClass("SelectedCollection", false)
    }
    $("#CollectionsList").GetChild(index).SetHasClass("SelectedCollection", true)
    RegenerateList(items_list[index])
    $("#CategoryInfoLabel").text = $.Localize("#editor_category_description_" + index)
}

function RegenerateList(list)
{
    $("#ItemsList").RemoveAndDeleteChildren()
    for (let value_id in list)
    {
        let item_name = list[value_id]
        CreateItemChoose(item_name)
    }
    DNKUpdater()
}

function CloseEditor()
{
    if (button_cooldown) { return }
    GameEvents.SendCustomGameEventToServer("SPORE_CLOSE_EDITOR", {})
    if (!Game.GameStateIs(DOTA_GameState.DOTA_GAMERULES_STATE_GAME_IN_PROGRESS))
    {
        $("#CloseEditorButtonOff").visible = true
        $("#CloseEditorButton").visible = false
    }
    else
    {
        $("#CloseEditorButton").style.opacity = "0"
    }
    button_cooldown = true
    $.Schedule(1, function()
    {
        button_cooldown = false
    })
}

function CloseEditorOff()
{
    if (button_cooldown) { return }
    GameEvents.SendCustomGameEventToServer("SPORE_CLOSE_EDITOR_OFF", {})
    if (!Game.GameStateIs(DOTA_GameState.DOTA_GAMERULES_STATE_GAME_IN_PROGRESS))
    {
        $("#CloseEditorButtonOff").visible = false
        $("#CloseEditorButton").visible = true
    }
    button_cooldown = true
    $.Schedule(1, function()
    {
        button_cooldown = false
    })
}

function CreateItemChoose(item_name)
{
    ITEM_HIDDEN_LIST = Object.values(ITEM_HIDDEN_LIST)

    if (ITEM_HIDDEN_LIST && ITEM_HIDDEN_LIST.includes(item_name))
    {
        let CollectionItem = $.CreatePanel("Panel", $("#ItemsList"), "")
        CollectionItem.AddClass("CollectionItemHidden")
        CollectionItem.item_name = item_name

        let CollectionItemHiddenItem = $.CreatePanel("Label", CollectionItem, "")
        CollectionItemHiddenItem.AddClass("CollectionItemHiddenItem")
        CollectionItemHiddenItem.text = "?"
        return
    }
    
    if (item_name == "")
    {
        let CollectionItem = $.CreatePanel("Panel", $("#ItemsList"), "")
        CollectionItem.AddClass("CollectionItemEmpty")
        CollectionItem.item_name = item_name
        return
    }
 
    let CollectionItem = $.CreatePanel("Panel", $("#ItemsList"), "")
    CollectionItem.AddClass("CollectionItem")
    CollectionItem.item_name = item_name
    SetHoverStats(CollectionItem, item_name)

    let CollectionItemIndex = $.CreatePanel("Panel", CollectionItem, "")
    CollectionItemIndex.AddClass("CollectionItemIndex")

    let CollectionItemImage = $.CreatePanel("DOTAScenePanel", CollectionItem, "CollectionItemImage", {map:"item_map", light:"light", camera:"camera", particleonly:"false", yawmin:"-45", rotateonhover:"true", yawmax:"45"})
    CollectionItemImage.AddClass("CollectionItemImage")
    CollectionItemImage.hittest = true
    CollectionItemImage.SetUnit(item_name, "", true)
    CollectionItemImage.SetPanelEvent("onactivate", function()
    {
        GameEvents.SendCustomGameEventToServer("SPORE_CHOOSE_ITEM", {item_name : item_name})
    })

    if (ITEMS_INFO_TABLE[item_name] && ITEMS_INFO_TABLE[item_name].rare)
    {
        let bg_rare = $.CreatePanel("DOTAParticleScenePanel", CollectionItem, "", {particleName : "particles/units/unit_greevil/loot_greevil_ambient_rare.vpcf", particleonly : "true", startActive : "true", cameraOrigin : "0 0 265", lookAt : "0 0 0", fov : "65", squarePixels : "true"})
        bg_rare.AddClass("bg_rare")
        if (ITEMS_INFO_TABLE[item_name].rare == "purple")
        {
            bg_rare.AddClass("IsPurple")
        }
    }

    if (ITEMS_INFO_TABLE[item_name] && ITEMS_INFO_TABLE[item_name].price)
    {
        let new_price = ITEMS_INFO_TABLE[item_name].price
        if (ITEM_PRICES_UNIQUE && ITEM_PRICES_UNIQUE[item_name])
        {
            new_price = ITEM_PRICES_UNIQUE[item_name]
        }

        let item_price_panel = $.CreatePanel("Panel", CollectionItem, "")
        item_price_panel.AddClass("item_price_panel")

        let item_price_background = $.CreatePanel("Panel", item_price_panel, "")
        item_price_background.AddClass("item_price_background")

        let item_price_icon = $.CreatePanel("Panel", item_price_background, "")
        item_price_icon.AddClass("item_price_icon")

        let item_price = $.CreatePanel("Label", item_price_background, "item_price")
        item_price.AddClass("item_price")
        item_price.text = new_price
    }

    if (Game.IsInToolsMode())
    {
        let CollectionItemLabel = $.CreatePanel("Label", CollectionItem, "")
        CollectionItemLabel.AddClass("CollectionItemLabel")
        CollectionItemLabel.text = item_name
    }

    CollectionItem.SetPanelEvent("onactivate", function()
    {
        GameEvents.SendCustomGameEventToServer("SPORE_CHOOSE_ITEM", {item_name : item_name})
    })
}

GameEvents.Subscribe("meepo_spore_update_players", UpdatePlayers)
function UpdatePlayers(data)
{
    $("#PlayersList").RemoveAndDeleteChildren()
    let players_list = null
    if (data)
    {
        players_list = data
    }
    for ( let teamId of Game.GetAllTeamIDs() )
	{
        let teamPlayers = Game.GetPlayerIDsOnTeam( teamId );
        for ( let playerId of teamPlayers )
        {
            CreatePlayerReadyOrNot(playerId, players_list)
        }
    }
}

function CreatePlayerReadyOrNot(playerId, players_list)
{
    let playerInfo = Game.GetPlayerInfo(playerId);
    if (playerInfo) 
    {
        let player_panel_avatar = $.CreatePanel("Panel", $("#PlayersList"), "")
        player_panel_avatar.AddClass("player_panel_avatar")
        $.CreatePanel("DOTAAvatarImage", player_panel_avatar, "TopMmrAvatar", { style: "width:100%;height:100%;", class: "AvatarTopMmr", accountid: playerInfo.player_steamid });
        if (players_list && players_list[playerId])
        {
            player_panel_avatar.SetHasClass("IsReady", true)
        }
    }
}

GameEvents.Subscribe("meepo_spore_update_dnk_timer", meepo_spore_update_dnk_timer)
function meepo_spore_update_dnk_timer(data)
{
    $("#DNKTimer").text = ConvertTimeMinutes(data.time)
}

GameEvents.Subscribe("meepo_spore_update_dnk_counter", meepo_spore_update_dnk_counter)
function meepo_spore_update_dnk_counter(data)
{
    CURRENT_DNK_COUNTER = data.dnk
    $("#DNKCounter").text = data.dnk
    DNKUpdater()
}

function DNKUpdater()
{
    let player_has_wings = PlayerHasItemByName("wings")
    let player_level = Players.GetLevel( Players.GetLocalPlayer() )
    for (let child of $("#ItemsList").Children())
    {
        let item_name = child.item_name
        if (!item_name) { continue; }
        let item_price = 0
        if (ITEMS_INFO_TABLE[item_name] && ITEMS_INFO_TABLE[item_name].price)
        {
            item_price = ITEMS_INFO_TABLE[item_name].price
        }
        if (ITEM_PRICES_UNIQUE && ITEM_PRICES_UNIQUE[item_name])
        {
            item_price = ITEM_PRICES_UNIQUE[item_name]
        }
        let item_no_dnk = false
        if (player_has_wings && item_name.includes("wings"))
        {
            item_no_dnk = true
        }
        if (CURRENT_DNK_COUNTER < item_price)
        {
            item_no_dnk = true
        }
        if (ITEMS_INFO_TABLE[item_name] && ITEMS_INFO_TABLE[item_name].level_need && player_level < ITEMS_INFO_TABLE[item_name].level_need)
        {
            item_no_dnk = true
        }
        let item_price_panel = child.FindChildTraverse("item_price")
        if (item_price_panel)
        {
            item_price_panel.text = item_price
        }
        child.SetHasClass("NODNK", item_no_dnk)
    }
}

function PlayerHasItemByName(item_name)
{
    for (let value_id in PLAYER_CURRENT_ITEMS_LIST)
    {
        let item_data = PLAYER_CURRENT_ITEMS_LIST[value_id]
        if (item_data.item_name.includes(item_name))
        {
            return true
        }
    }
    return false
}

function GetItemInfo(item_name, index)
{
    for (let value_id in PLAYER_CURRENT_ITEMS_LIST)
    {
        let item_data = PLAYER_CURRENT_ITEMS_LIST[value_id]
        if (item_data.item_name.includes(item_name) && item_data.index == index)
        {
            return item_data
        }
    }
    return null
}

GameEvents.Subscribe("meepo_spore_update_trash_can", UpdateTrashCan)
function UpdateTrashCan(data)
{
    let trashCan = $("#TrashCan");
    let currentChildren = trashCan.Children();
    //Собираем актуальные индексы из data.list
    let availableIndices = {};
    for (let value_id in data.list) 
    {
        let item_data = data.list[value_id];
        availableIndices[item_data.index] = true;
    }
    //Удаляем устаревшие панели
    for (let child of currentChildren) 
    {
        let index = child.id.replace("trash_can_item_", "");
        if (!availableIndices[index])
        {
            child.DeleteAsync(0);
        }
    }
    //Создаем недостающие панели
    for (let value_id in data.list) 
    {
        let item_data = data.list[value_id];
        TrashCanItem(item_data.index, item_data.item_name, item_data.has_attach);
    }
}

function TrashCanItem(index, item_name, is_attach)
{
    item_name = item_name.replace("_left", "");
    let trash_panel = $("#TrashCan").FindChildTraverse("trash_can_item_" + index)
    if (!trash_panel)
    {
        trash_panel = $.CreatePanel("Panel", $("#TrashCan"), "trash_can_item_" + index)
        trash_panel.AddClass("TrashCanItem")
        SetHoverStats(trash_panel, item_name)

        let CollectionItemImage = $.CreatePanel("DOTAScenePanel", trash_panel, "CollectionItemImage", {map:"item_map", light:"light", camera:"camera", particleonly:"false"})
        CollectionItemImage.AddClass("CollectionItemImage")
        CollectionItemImage.hittest = true
        CollectionItemImage.SetUnit(item_name, "", true)

        let CrossItemCancel = $.CreatePanel("Panel", trash_panel, "CrossItemCancel")
        CrossItemCancel.AddClass("CrossItemCancel")
        CrossItemCancel.SetPanelEvent("onactivate", function()
        {
            GameEvents.SendCustomGameEventToServer("SPORE_CANCEL_ITEM", {index : index})
        })

        let ItemDuplicateIcon = $.CreatePanel("Panel", trash_panel, "ItemDuplicateIcon")
        ItemDuplicateIcon.AddClass("ItemDuplicateIcon")
        ShowTextForPanel(ItemDuplicateIcon, "#spore_editor_trash_can_duplicate_description")

        // let ItemLockedIcon = $.CreatePanel("Panel", trash_panel, "ItemLockedIcon")
        // ItemLockedIcon.AddClass("ItemLockedIcon")
        // ShowTextForPanel(ItemLockedIcon, "#spore_editor_locked_description")
        // ItemLockedIcon.SetPanelEvent("onactivate", function()
        // {
        //     GameEvents.SendCustomGameEventToServer("SPORE_LOCKED_ITEM", {index : index})
        // })
    }
    let IsDuplicate = false
    let IsLocked = false
    let item_information = GetItemInfo(item_name, index)
    if (item_information)
    {
        IsDuplicate = item_information.item_enable === 1
        IsLocked = item_information.item_locked === 1
    }
    trash_panel.SetHasClass("IsAttached", is_attach == 1)
    trash_panel.SetHasClass("IsDuplicate", IsDuplicate)
    trash_panel.SetHasClass("IsLocked", IsLocked)
}

function UpdateAbilitiesPanels()
{
    if (IsSpectator()) { return }
    $("#AbilitiesList").RemoveAndDeleteChildren()

    for (let i = 1; i <= 6; i++) 
    {
        let ability_panel = $.CreatePanel("Panel", $("#AbilitiesList"), "")
        ability_panel.AddClass("AbilityPanel")

        let AbilityButton = $.CreatePanel("Panel", ability_panel, "AbilityButton_Editor_" + i)
        AbilityButton.AddClass("AbilityButton")

        let AbilityImage = $.CreatePanel("DOTAAbilityImage", AbilityButton, "")
        AbilityImage.AddClass("AbilityImage")
        if (PLAYER_ABILITIES_LIST_CURRENT && PLAYER_ABILITIES_LIST_CURRENT[i])
        {
            AbilityImage.abilityname = PLAYER_ABILITIES_LIST_CURRENT[i]
        }

        let LockedAbility = $.CreatePanel("Panel", AbilityButton, "")
        LockedAbility.AddClass("LockedAbility")
        LockedAbility.hittest = false

        let player_has_wings = PlayerHasItemByName("models/wings/1.vmdl")
        let is_activated_button = true
        if (i == 4 || i == 5)
        {
            if (!player_has_wings)
            {
                is_activated_button = false
            }
        }

        if (is_activated_button)
        {
            ability_panel.SetPanelEvent("onactivate", function()
            {
                $.DispatchEvent( "DOTAHideAbilityTooltip", ability_panel );
                let contextMenu = $.CreatePanel( "ContextMenuScript", ability_panel, "" , {});
                contextMenu.GetContentsPanel().ability_index = i
                contextMenu.SetHasClass("ShowLeftArrowImage", true)
                contextMenu.GetContentsPanel().BLoadLayout( "file://{resources}/layout/custom_game/ability_selection_tooltp/ability_selection_tooltp.xml", false, false );
            })
            LockedAbility.SetHasClass("LockedAbilityVisible", false)
        }
        else
        {
            LockedAbility.SetHasClass("LockedAbilityVisible", true)
        }
    }
}

function ButtonSwapDirection(change_style)
{
    GameEvents.SendCustomGameEventToServer("SPORE_SWAP_DIRECTION", {change_style : change_style})
}

function LockUnlockItems()
{
    GameEvents.SendCustomGameEventToServer("SPORE_LOCK_UNLOCK_ITEMS", {})
}

GameEvents.Subscribe("meepo_spore_lock_unlock_items_update", meepo_spore_lock_unlock_items_update)
function meepo_spore_lock_unlock_items_update(params)
{
    $("#ButtonLockedItems").SetHasClass("IsUnlockItems", params.is_item_unlocked == 0)
}

$.Schedule(0, InitCameraRPG);
$.Schedule(0, UpdateMouseActions)
UpdateAbilitiesPanels()
FirstInit()
if (Game.IsInToolsMode() || (IsSpectator()))
{
    meepo_spore_set_black_screen({})
}