let heroes_portrait = 
{
    "pudge" : "npc_dota_neutral_froglet",
}

let topbar
let TopBarRadiantPlayersContainer
let TopBarDirePlayersContainer

TopHeroesFix()
LeftHeroesFix()

function TopHeroesFix()
{
    if (!topbar) 
    {
        topbar = FindDotaHudElement("topbar");
    }
    if (!TopBarRadiantPlayersContainer) 
    {
        TopBarRadiantPlayersContainer = topbar.FindChildTraverse("TopBarRadiantPlayersContainer")
    }
    if (TopBarRadiantPlayersContainer)
    {
        for (let d = 0; d < TopBarRadiantPlayersContainer.GetChildCount(); d++) 
        {
            let HeroImage = TopBarRadiantPlayersContainer.GetChild(d).FindChildTraverse("HeroImage")
            if (HeroImage && heroes_portrait[HeroImage.heroname])
            {
                let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                if (fix_hero_portrait == null)
                {
                    fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                    fix_hero_portrait.style.width = "100%"
                    fix_hero_portrait.style.height = "100%"
                    fix_hero_portrait.style.backgroundImage = 'url( "file://{images}/heroes/' + heroes_portrait[HeroImage.heroname] + '.png" )';
                    fix_hero_portrait.style.backgroundSize = "100% 100%"
                } 
            }
        }
    }
    if (!TopBarDirePlayersContainer) 
    {
        TopBarDirePlayersContainer = topbar.FindChildTraverse("TopBarDirePlayersContainer")
    }
    if (TopBarDirePlayersContainer)
    {
        for (let d = 0; d < TopBarDirePlayersContainer.GetChildCount(); d++) 
        {
            let HeroImage = TopBarDirePlayersContainer.GetChild(d).FindChildTraverse("HeroImage")
            if (HeroImage && heroes_portrait[HeroImage.heroname])
            {
                let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                if (fix_hero_portrait == null)
                {
                    fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                    fix_hero_portrait.style.width = "100%"
                    fix_hero_portrait.style.height = "100%"
                    fix_hero_portrait.style.backgroundImage = 'url( "file://{images}/heroes/' + heroes_portrait[HeroImage.heroname] + '.png" )';
                    fix_hero_portrait.style.backgroundSize = "100% 100%"
                } 
            }
        }
    }
    $.Schedule(0.5 , TopHeroesFix);
}

function LeftHeroesFix()
{
    const scoreboard = FindDotaHudElement("scoreboard");
    let RadiantTeamContainer = scoreboard.FindChildTraverse("RadiantTeamContainer")
    if (RadiantTeamContainer)
    {
        for (let d = 0; d < RadiantTeamContainer.GetChildCount(); d++) 
        {
            let HeroImage = RadiantTeamContainer.GetChild(d).FindChildTraverse("HeroImage")
            if (HeroImage && heroes_portrait[HeroImage.heroname])
            {
                let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                if (fix_hero_portrait == null)
                {
                    fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                    fix_hero_portrait.style.width = "100%"
                    fix_hero_portrait.style.height = "100%"
                    fix_hero_portrait.style.backgroundImage = 'url( "file://{images}/heroes/' + heroes_portrait[HeroImage.heroname] + '.png" )';
                    fix_hero_portrait.style.backgroundSize = "100% 100%"
                } 
            }
        }
    }
    let DireTeamContainer = scoreboard.FindChildTraverse("DireTeamContainer")
    if (DireTeamContainer)
    {
        for (let d = 0; d < DireTeamContainer.GetChildCount(); d++) 
        {
            let HeroImage = DireTeamContainer.GetChild(d).FindChildTraverse("HeroImage")
            if (HeroImage && heroes_portrait[HeroImage.heroname])
            {
                let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                if (fix_hero_portrait == null)
                {
                    fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                    fix_hero_portrait.style.width = "100%"
                    fix_hero_portrait.style.height = "100%"
                    fix_hero_portrait.style.backgroundImage = 'url( "file://{images}/heroes/' + heroes_portrait[HeroImage.heroname] + '.png" )';
                    fix_hero_portrait.style.backgroundSize = "100% 100%"
                } 
            }
        }
    }
 
    $.Schedule(0.5, LeftHeroesFix);
}

GameEvents.Subscribe("hero_icons_update", UpdateHeroIcon)
function UpdateHeroIcon(data)
{
    Entities.SetMinimapIcon(data.hero, "minimap_fymryn")
}