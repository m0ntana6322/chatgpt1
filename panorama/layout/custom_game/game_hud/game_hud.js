var minimap_container = FindDotaHudElement("minimap_container")
var minimap_block = FindDotaHudElement("minimap_block")
var RoshanTimerContainer = FindDotaHudElement("RoshanTimerContainer")
var WeatherBackGround = FindDotaHudElement("WeatherBackGround")
var WeatherBlock = FindDotaHudElement("WeatherBlock") || $.GetContextPanel().FindChildTraverse("WeatherBlock")
var WeatherIcon
var WeatherIcon2
var WeatherIconGradient
var PlayerEditorTimeLabel
var AbilitiesAndStatBranch = FindDotaHudElement("AbilitiesAndStatBranch");
var LeftRightFlow = AbilitiesAndStatBranch.FindChildrenWithClassTraverse("LeftRightFlow")[0]
var GameTimerCustom = FindDotaHudElement("GameTimerCustom") || $.GetContextPanel().FindChildTraverse("GameTimerCustom")
var KillsCounterLine = FindDotaHudElement("KillsCounterLine") || $.GetContextPanel().FindChildTraverse("KillsCounterLine")
var HUDElements = FindDotaHudElement("HUDElements")
var START_GAME_GUIDE = true
var LAST_HINT = null
var kills_skeleton = CustomNetTables.GetTableValue("kills_skeleton", String(Game.GetLocalPlayerID()))
 
CustomNetTables.SubscribeNetTableListener("kills_skeleton", UpdateTables);
function UpdateTables(table, key, data )
{
    if (table == "kills_skeleton") 
	{
		if (key == String(Game.GetLocalPlayerID())) 
		{
            kills_skeleton = data
            UpdateHudSkeletonCounter()
		}
	}
}

function InitHud()
{
    if (minimap_container) 
    {
        WeatherIcon = WeatherBlock.FindChildTraverse("WeatherBackGroundIcon")
        WeatherIcon2 = WeatherBlock.FindChildTraverse("WeatherBackGroundIcon2")
        WeatherIconGradient = WeatherBlock.FindChildTraverse("WeatherIconGradient")
        PlayerEditorTimeLabel = WeatherBlock.FindChildTraverse("PlayerEditorTimeLabel")
        SetShowTooltipTextWithName(WeatherBlock, $.Localize("#dnk_panel_name_label"), $.Localize("#dnk_panel_description_label"))
        WeatherBlock.SetParent(minimap_container)
    }
    if (LeftRightFlow.FindChildTraverse("TalentDNKButton"))
    {
        $("#TalentDNKButton").DeleteAsync( 0 );
    } 
    else 
    {
        SetShowTooltipTextWithName($("#TalentDNKButton"), $.Localize("#dnk_button_name_label"), $.Localize("#dnk_button_description_label"))
        $("#TalentDNKButton").SetPanelEvent("onactivate", DNKButtonActivate);
        $("#TalentDNKButton").SetParent(LeftRightFlow);
    }
    LeftRightFlow.MoveChildBefore(AbilitiesAndStatBranch.FindChildTraverse("TalentDNKButton"), AbilitiesAndStatBranch.FindChildTraverse("StatBranch"))
    let StatBranch = FindDotaHudElement("StatBranch");
    if (StatBranch)
    {
        StatBranch.visible = false
    }
    let StatBranchDrawer = FindDotaHudElement("StatBranchDrawer");
    if (StatBranchDrawer)
    {
        StatBranchDrawer.visible = false
    }
    let level_stats_frame = FindDotaHudElement("level_stats_frame");
    if (level_stats_frame)
    {
        level_stats_frame.visible = false
    }
    let RootInnateDisplay = FindDotaHudElement("ContentsContainer")
    if (RootInnateDisplay)
    {
        RootInnateDisplay.GetParent().visible = false
    }
    if (GameTimerCustom)
    {
        GameTimerCustom.SetParent(HUDElements)
    }
    if (KillsCounterLine)
    {
        ShowTextForPanel($("#ButtonWithInfoKillCounter"), "#spore_info_kills_counter")
        KillsCounterLine.SetParent(HUDElements)
    }

    let minimap = FindDotaHudElement("minimap_block").GetChild(0)
    minimap.style["ui-scale"] = "135%"
    if (Game.IsHUDFlipped())
    {
        minimap.style.transform = "translateY(42px) translateX(7px) ScaleX(-1)"
    }
    else
    {
        minimap.style.transform = "translateY(42px) translateX(7px)"
    }
}

GameEvents.Subscribe( "event_timer_spore_editor_start", event_timer_spore_editor_start);
function event_timer_spore_editor_start(data)
{
    if (data.infinity)
    {
        SetShowTooltipTextWithName(WeatherBlock, $.Localize("#dnk_panel_name_label_infinity"), $.Localize("#dnk_panel_description_label_infinity"))
        PlayerEditorTimeLabel.text = "∞"
        WeatherBlock.SetHasClass("IsActive", true)
        return
    }
    data.time = Math.floor(data.time)
    PlayerEditorTimeLabel.text = ConvertTimeMinutes(data.time)
    if (data.is_active_editor)
    {
        SetShowTooltipTextWithName(WeatherBlock, $.Localize("#dnk_panel_name_label_active"), $.Localize("#dnk_panel_description_label_active"))
        WeatherBlock.SetHasClass("IsActive", true)
    }
    else
    {
        SetShowTooltipTextWithName(WeatherBlock, $.Localize("#dnk_panel_name_label"), $.Localize("#dnk_panel_description_label"))
        WeatherBlock.SetHasClass("IsActive", false)
    }
}

GameEvents.Subscribe("meepo_spore_update_dnk_counter", meepo_spore_update_dnk_counter)
function meepo_spore_update_dnk_counter(data)
{
    UpdateSelectionUnit()
}

function DNKButtonActivate()
{
    let hero = Players.GetPlayerHeroEntityIndex( Game.GetLocalPlayerID() );
    let editor_start = Entities.GetAbilityByName( hero, "editor_start" )
    Abilities.ExecuteAbility( editor_start, hero, true )
    if (LAST_HINT && LAST_HINT != null && LAST_HINT.IsValid())
    {
        LAST_HINT.DeleteAsync(0.1)
    }
}

GameEvents.Subscribe("meepo_spore_update_button_editor_enable", meepo_spore_update_button_editor_enable)
function meepo_spore_update_button_editor_enable()
{
    let TalentDNKButton = FindDotaHudElement("TalentDNKButton")
    if (TalentDNKButton)
    {
        TalentDNKButton.SetHasClass("Active", true)
    }
}

GameEvents.Subscribe("meepo_spore_update_button_editor_disable", meepo_spore_update_button_editor_disable)
function meepo_spore_update_button_editor_disable()
{
    let TalentDNKButton = FindDotaHudElement("TalentDNKButton")
    if (TalentDNKButton)
    {
        TalentDNKButton.SetHasClass("Active", false)
    }
}

GameEvents.Subscribe( "dota_player_update_selected_unit", UpdateSelectionUnit );
GameEvents.Subscribe( "dota_player_update_query_unit", UpdateSelectionUnit );
GameEvents.Subscribe( "m_event_dota_inventory_changed_query_unit", UpdateSelectionUnit );

function UpdateSelectionUnit()
{
    let dnk = 0
    let hero_current = Players.GetLocalPlayerPortraitUnit()
    let DNKCounter = FindDotaHudElement("DNKCounter")
    let modifier_current_player_dnk = FindModifier(hero_current, "modifier_current_player_dnk")
    let has_dnk = false
    let TalentDNKButton = FindDotaHudElement("TalentDNKButton")
    if (TalentDNKButton)
    {
        if (modifier_current_player_dnk != "none")
        {
            has_dnk = true
            dnk = Buffs.GetStackCount( hero_current, modifier_current_player_dnk )
        }
        if (has_dnk)
        {
            TalentDNKButton.visible = true
            DNKCounter.text = dnk
        }
        else
        {
            TalentDNKButton.visible = false
        }
    }
}

function DayNightUpater()
{
    let TimerDefaultGame = GameTimerCustom.FindChildTraverse("TimerDefaultGame")

    if (Game.GameStateIs(DOTA_GameState.DOTA_GAMERULES_STATE_GAME_IN_PROGRESS))
    {
        GameTimerCustom.style.opacity = "0"
        return
    }
    if (Game.IsDayTime()) 
    {
        TimerDefaultGame.SetHasClass("night_time", false)
        TimerDefaultGame.SetHasClass("bounty_time", false)
    } 
    else 
    {
        TimerDefaultGame.SetHasClass("night_time", true)
        TimerDefaultGame.SetHasClass("bounty_time", false)
    }
    $.Schedule(0.1, DayNightUpater)
}

GameEvents.Subscribe("change_game_time", UpdateTimerGame);
function UpdateTimerGame(data)
{
    let GameTimerLabel = GameTimerCustom.FindChildTraverse("GameTimerLabel")
    let time = Math.floor(Math.abs(data.time))
    GameTimerLabel.text = ConvertTimeMinutes(time)
    GameTimerCustom.style.opacity = "1"
}

GameEvents.Subscribe("meepo_spore_notification", meepo_spore_notification);

function meepo_spore_notification(data)
{
    Game.EmitSound("NeutralLootDrop.Notification")
    let notification = $.CreatePanel("Panel", $("#Notifications"), "")
    notification.AddClass("notification")
    $.Schedule(0.1, function() 
    {
        notification.AddClass("visible")
    })

    let main_icon = $.CreatePanel("Panel", notification, "")
    main_icon.AddClass("main_icon")

    let notification_text = $.CreatePanel("Label", notification, "")
    notification_text.AddClass("notification_text")
    notification_text.html = true
    notification_text.text = $.Localize("#"+data.text)

    $.Schedule(15, function() 
    {
        notification.RemoveClass("visible")
    })

    if (START_GAME_GUIDE)
    {
        START_GAME_GUIDE = false
        let TalentDNKButton = FindDotaHudElement("TalentDNKButton")
        if (TalentDNKButton)
        {
            CreateHint("meepo_spore_editor_button_guide", TalentDNKButton)
        }
    }

    notification.DeleteAsync(17)   
}

function CreateHint(text, panel_target)
{ 
    let hint = null
    if (panel_target != null)
    {
        var m = Game.GetScreenHeight() / 1080   
        var pos = panel_target.GetPositionWithinWindow()
        hint = $.CreatePanel("DOTAParticleScenePanel", $.GetContextPanel(), "", {particleName : "particles/spore_hint/hint_ui.vpcf", particleonly : "true", startActive : "true", cameraOrigin : "0 0 165", lookAt : "0 0 0", fov : "65", squarePixels : "true"})
        hint.SetPositionInPixels(pos.x / m, pos.y / m, 0)
        hint.hittest = false
        hint.AddClass("HintUIParticle2")
        hint.DeleteAsync(10)
    }

    let HintPanel = $.CreatePanel("Panel", $("#HintInfo"), "")
    HintPanel.AddClass("HintPanel")

    let HintLabel = $.CreatePanel("Label", HintPanel, text)
    HintLabel.AddClass("HintLabel")
    HintLabel.html = true
    HintLabel.text = $.Localize("#"+text)
    HintPanel.DeleteAsync(10)

    LAST_HINT = HintPanel

    Game.EmitSound("ui.npe_objective_given")
}

function UpdateHudSkeletonCounter()
{
    if (!kills_skeleton) { return }
    let KillsCounterLineBack = KillsCounterLine.FindChildTraverse("KillsCounterLineBack")
    let KillsCounterLineBackNumber = KillsCounterLine.FindChildTraverse("KillsCounterLineBackNumber")
    KillsCounterLineBack.style.width = (kills_skeleton.current_kills / kills_skeleton.max_kills * 100) + "%"
    KillsCounterLineBackNumber.text = kills_skeleton.current_kills + " / " + kills_skeleton.max_kills
}

UpdateHudSkeletonCounter()
DayNightUpater()
InitHud()