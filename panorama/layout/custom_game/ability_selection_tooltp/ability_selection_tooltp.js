function Init()
{
    let ability_index = $.GetContextPanel().ability_index
    $("#AbilitySelectionList").RemoveAndDeleteChildren()
    let PLAYER_ABILITIES_LIST = CustomNetTables.GetTableValue("player_abilities", "player_abilities_list_" + String(Game.GetLocalPlayerID()))
    var editor_abilities_type = CustomNetTables.GetTableValue("editor_data", "editor_abilities_type")
    PLAYER_ABILITIES_LIST = Object.keys(PLAYER_ABILITIES_LIST)
    PLAYER_ABILITIES_LIST.unshift("empty_"+(ability_index-1)+"_custom")

    for (let ability_name of PLAYER_ABILITIES_LIST)
    {
        let next = true
        if (ability_index == 6)
        {
            if (editor_abilities_type[ability_name] != "ABILITY_TYPE_ULTIMATE")
            {
                next = false
            }
        }
        if (ability_index != 6)
        {
            if (editor_abilities_type[ability_name] != "ABILITY_TYPE_BASIC")
            {
                next = false
            }
        }
        if (!next)
        {
            continue
        }
        
        let AbilityButton = $.CreatePanel("Panel", $("#AbilitySelectionList"), "")
        AbilityButton.AddClass("AbilityButton")

        let AbilityImage = $.CreatePanel("DOTAAbilityImage", AbilityButton, "")
        AbilityImage.AddClass("AbilityImage")
        AbilityImage.abilityname = ability_name

        AbilityButton.SetPanelEvent("onactivate", () => 
        {
            GameEvents.SendCustomGameEventToServer("SPORE_SELECT_ABILITY_FROM_LIST", {ability_name : ability_name, ability_slot : ability_index})
            $.DispatchEvent("DismissAllContextMenus");
        })
    }
    $.GetContextPanel().SetFocus()
}

Init()