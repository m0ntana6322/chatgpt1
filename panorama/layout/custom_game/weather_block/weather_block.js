var minimap_container = FindDotaHudElement("minimap_container")
var minimap_block = FindDotaHudElement("minimap_block")
var RoshanTimerContainer = FindDotaHudElement("RoshanTimerContainer")
let WeatherIcon
let WeatherIcon2
let WeatherIconGradient
let PlayerEditorTimeLabel
const WeatherBlock = FindDotaHudElement("WeatherBlock") || $.GetContextPanel().FindChildTraverse("WeatherBlock")
const WeatherBackGround = FindDotaHudElement("WeatherBackGround")

if (minimap_container) 
{
    WeatherIcon = WeatherBlock.FindChildTraverse("WeatherBackGroundIcon")
    WeatherIcon2 = WeatherBlock.FindChildTraverse("WeatherBackGroundIcon2")
    WeatherIconGradient = WeatherBlock.FindChildTraverse("WeatherIconGradient")
    PlayerEditorTimeLabel = WeatherBlock.FindChildTraverse("PlayerEditorTimeLabel")
    SetShowTooltipTextWithName(WeatherBlock, $.Localize("#dnk_panel_name_label"), $.Localize("#dnk_panel_description_label"))
    WeatherBlock.SetParent(minimap_container)
}

let AbilitiesAndStatBranch = FindDotaHudElement("AbilitiesAndStatBranch");
let LeftRightFlow = AbilitiesAndStatBranch.FindChildrenWithClassTraverse("LeftRightFlow")[0]
if (LeftRightFlow.FindChildTraverse("TalentDNKButton"))
{
    $("#TalentDNKButton").DeleteAsync( 0 );
} 
else 
{
    $("#TalentDNKButton").SetParent(LeftRightFlow);
}
LeftRightFlow.MoveChildBefore(AbilitiesAndStatBranch.FindChildTraverse("TalentDNKButton"), AbilitiesAndStatBranch.FindChildTraverse("StatBranch"))

GameEvents.Subscribe( "event_timer_spore_editor_start", event_timer_spore_editor_start);

function event_timer_spore_editor_start(data)
{
    data.time = Math.floor(data.time)
    PlayerEditorTimeLabel.text = ConvertTimeMinutes(data.time)
}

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

let RootInnateDisplay = FindDotaHudElement("ContentsContainer")
if (RootInnateDisplay)
{
    RootInnateDisplay.GetParent().visible = false
}


GameEvents.Subscribe("meepo_spore_update_dnk_counter", meepo_spore_update_dnk_counter)
function meepo_spore_update_dnk_counter(data)
{
    let DNKCounter = FindDotaHudElement("DNKCounter")
    DNKCounter.text = data.dnk
}