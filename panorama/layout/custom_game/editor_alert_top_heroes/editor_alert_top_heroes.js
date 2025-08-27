var players_panels = {}
var locked_panels_dire = {}
var locked_panels_radiant = {}
var PlayersOnEditor = CustomNetTables.GetTableValue("editor_data", "PlayersOnEditor")
var HUDElements = FindDotaHudElement("HUDElements")
CustomNetTables.SubscribeNetTableListener( "editor_data", UpdateEditorData );

function UpdateEditorData(table, key, data ) 
{
	if (table == "editor_data") 
	{
		if (key == "PlayersOnEditor") 
        {
            PlayersOnEditor = data
            UpdatePlayerEditorStage()
		}
	}
}
 
function UpdatePlayersPanel()
{
    for (id = 0; id <= 24; id++)
    {
        let player_info = Game.GetPlayerInfo( id )
        if (player_info)
        {
            AddPlayerPanel(id, player_info.player_selected_hero.replace("npc_dota_hero_", ''), player_info.player_team_id)
        }
    }
    $.Schedule(1, UpdatePlayersPanel)
}

function AddPlayerPanel(id, hero_name, team)
{
    let TopBarDirePlayersContainer = FindDotaHudElement("TopBarDirePlayersContainer")
    if (TopBarDirePlayersContainer)
    {
        for (var d = 0; d < TopBarDirePlayersContainer.GetChildCount(); d++) 
        {
            let HeroImage = TopBarDirePlayersContainer.GetChild(d).FindChildTraverse("HeroImage")
            if (HeroImage && HeroImage.heroname == hero_name && team == 3)
            {
                if (players_panels[id] == null && locked_panels_dire[d] == null)
                {
                    players_panels[id] = TopBarDirePlayersContainer.GetChild(d)
                    locked_panels_dire[d] = true
                }
            }
        }
    }
    let TopBarRadiantPlayersContainer = FindDotaHudElement("TopBarRadiantPlayersContainer")
    if (TopBarRadiantPlayersContainer)
    {
        for (var d = 0; d < TopBarRadiantPlayersContainer.GetChildCount(); d++) 
        {
            let HeroImage = TopBarRadiantPlayersContainer.GetChild(d).FindChildTraverse("HeroImage")
            if (HeroImage && HeroImage.heroname == hero_name && team == 2)
            {
                if (players_panels[id] == null && locked_panels_radiant[d] == null)
                {
                    players_panels[id] = TopBarRadiantPlayersContainer.GetChild(d)
                    locked_panels_radiant[d] = true
                }
            }
        }
    } 
}

function UpdatePlayerEditorStage()
{
    for (player_id in players_panels)
    {
        let player_panel = players_panels[player_id]
        if (player_panel)
        {
            UpdateEditorStagePanelPlayer(player_panel, player_id)
        }
    }
    $.Schedule(0.1, UpdatePlayerEditorStage)
} 

function UpdateEditorStagePanelPlayer(player_panel, player_id)
{
    if (player_panel == null || !player_panel.IsValid())
    {
        return
    }
    let EditorStagePanelActive = player_panel.FindChildTraverse("EditorStagePanelActive")
    if (EditorStagePanelActive == null)
    {
        EditorStagePanelActive = $.CreatePanel("Panel", $.GetContextPanel(), "EditorStagePanelActive")
        EditorStagePanelActive.AddClass("EditorStagePanelActive")
        EditorStagePanelActive.player_id = player_id
        ShowTextForPanel(EditorStagePanelActive, "#editor_alert_top_heroes")
        EditorStagePanelActive.SetParent(player_panel)
    }
    else
    {
        if (PlayersOnEditor && PlayersOnEditor[player_id])
        {
            EditorStagePanelActive.SetHasClass("IsActive", true)
        }
        else
        {
            EditorStagePanelActive.SetHasClass("IsActive", false)
        }
    }
}

$.Schedule(3, UpdatePlayersPanel)
UpdatePlayerEditorStage()