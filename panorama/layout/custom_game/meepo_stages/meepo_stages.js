var parentHUDElements = $.GetContextPanel().GetParent().GetParent().GetParent().FindChild("HUDElements");
if ($.GetContextPanel() && parentHUDElements)
{
    $.GetContextPanel().SetParent(parentHUDElements);
}

var SOUNDS_STEPS =
{
    1 : "",
    2 : "",
    3 : "",
    4 : "",
} 

var level_count = 0

GameEvents.Subscribe( 'change_step', change_step );
function change_step(data)
{ 
    let step = data.step
    Game.EmitSound("Diretide.Postgame.Award")
    Game.EmitSound(SOUNDS_STEPS[step])
    // if (step > 0)
    // {
    //     $("#HeroExclusiveAbility").style.opacity = "1"
    //     $("#HeroExclusiveAbilityIcon").SetHasClass("HeroExclusiveAbilityIcon_"+step, true)
    //     ShowAbilityDescriptionLevel($("#HeroExclusiveAbilityIcon"), "antimage_rage", step)
    // }
    $("#RoundPanel" + step).style.opacity = "1"
    $("#StepBG_" + step).style.width = "564px"
    $.Schedule( 6.503, function()
    {
        $("#RoundPanel" + step).style.opacity = "0"
        $("#StepBG_" + step).style.width = "0px"
    })
    $.Schedule( 7.503, function()
    {
        $("#RoundPanel" + step).style.opacity = "0"
    })
}

GameEvents.Subscribe("info_step", info_step);
function info_step(data)
{
    Game.EmitSound("NeutralLootDrop.Notification")
    let notification = $.CreatePanel("Panel", $("#StagesInformation"), "")
    notification.AddClass("notification")
    $.Schedule(0.1, function() 
    {
        notification.AddClass("visible")
    })

    if (data.ability_name == "rage_rune")
    {
        let skill_icon = $.CreatePanel("Panel", notification, "")
        skill_icon.AddClass("heart_buff")
    }
    else if (data.ability_name == "antimage_rage")
    {
        level_count = level_count + 1
        let skill_icon = $.CreatePanel("Panel", notification, "")
        skill_icon.AddClass("skill_icon_antimage_" + level_count)
    }
    else
    {
        let skill_icon = $.CreatePanel("DOTAAbilityImage", notification, "")
        skill_icon.AddClass("skill_icon")
        skill_icon.abilityname = data.ability_name;
    }

    let skill_desc = $.CreatePanel("Label", notification, "")
    skill_desc.AddClass("skill_desc")
    skill_desc.html = true
    skill_desc.text = $.Localize("#"+data.text)

    $.Schedule(15, function() {
        notification.RemoveClass("visible")
    })

    notification.DeleteAsync(17)   
}

GameEvents.Subscribe( "step_timer", step_timer);
function step_timer(data)
{
    $.Msg(data)
    data.time = Math.floor(data.time)
    if (data.time && data.time > 0)
    {
        $("#TimerStage").style.opacity = "1"
    }
    else
    {
        $("#TimerStage").style.opacity = "0"
        return
    }
    $("#TimerStageLabel").text = ConvertTimeMinutes(data.time)
}

// GameEvents.Subscribe( "add_ability_stage", add_ability_stage);
function add_ability_stage(data)
{
    let ability_name = data.ability_name
    let panel_has = $("#Abilities").FindChildTraverse(ability_name)
    if (panel_has == null)
    {
        let ability = $.CreatePanel("DOTAAbilityImage", $("#Abilities"), ability_name)
        ability.AddClass("AbilityPanel")
        ability.abilityname = ability_name;
        ability.style["margin-left"] = "20px"
        let cooldown = $.CreatePanel("Label", ability, "cooldown")
        cooldown.AddClass("Cooldown")
        cooldown.text = ""
        ShowAbilityDescription(ability, ability_name)
    }
}

// GameEvents.Subscribe( "remove_ability_stage", remove_ability_stage);
function remove_ability_stage(data)
{
    let ability_name = data.ability_name
    let panel_has = $("#Abilities").FindChildTraverse(ability_name)
    if (panel_has)
    {
        panel_has.DeleteAsync(0)
    }
}

GameEvents.Subscribe( "meepo_boss_hint_player", meepo_boss_hint_player );
function meepo_boss_hint_player(info)
{
    let referencedAbilities = null
	if ( info[ "referencedAbilities" ] != null ) 
	{
		referencedAbilities = Object.values( info[ "referencedAbilities" ] );
	}
    GameUI.DisplayCustomContextualTip( { TipText: "#"+info.text, DisplayDuration: info.duration, ReferencedAbilities: referencedAbilities} );
}