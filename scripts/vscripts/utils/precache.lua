local particles =
{
    "particles/ui_mouseactions/ping_custom.vpcf",
    "particles/shade_smooth.vpcf",
    "particles/units/heroes/hero_nevermore/nevermore_base_attack.vpcf",
    "particles/spore_editor/spore_editor_egg.vpcf",
    "particles/spore_hint/hint_ui.vpcf",
    "particles/status_fx/status_effect_combo_breaker.vpcf",
    "particles/items4_fx/combo_breaker_buff.vpcf",
    "particles/generic_gameplay/launchpad_progress_ring.vpcf",
    "particles/generic_gameplay/launchpad_progress_ring_team_2.vpcf",
    "particles/generic_gameplay/launchpad_progress_ring_team_3.vpcf",
    "particles/bone_reach_hands.vpcf",
    "particles/bone_reach_head.vpcf",
    "particles/bone_reach_legs.vpcf",
    "particles/bone_reach_dnk.vpcf",
    "particles/items_fx/glyph.vpcf",
    "particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf",
    "particles/spore/dna_msg/dna_msg.vpcf",
    "particles/spore/limb_received.vpcf",
    "particles/spore/limb_collect_ring/limb_collect_ring_active.vpcf",
    "particles/spore/limb_collect_ring/limb_collect_ring_inactive.vpcf",
}

local sounds =
{
    "soundevents/game_sounds_ui_imported.vsndevts",
    "soundevents/game_sounds_heroes/game_sounds_marci.vsndevts",
    "soundevents/game_sounds_heroes/game_sounds_nevermore.vsndevts",
}

local models =
{
    "models/body_empty.vmdl",
    "models/skeleton_aoe.vmdl",
}

return function(context)
    for _, p in pairs(particles) do
        PrecacheResource("particle", p, context)
    end
    for _, p in pairs(sounds) do
        PrecacheResource("soundfile", p, context)
    end
    for _, p in pairs(models) do
        PrecacheResource("model", p, context)
    end
    local npc_units = LoadKeyValues("scripts/npc/npc_units.txt")
    for unit_name, _ in pairs(npc_units) do
        PrecacheUnitByNameSync(unit_name, context, -1)
    end
    for item_group, item_list in pairs(HeroEditor.ITEM_INFOMARTION) do
        for __, item_name in pairs(item_list) do
            PrecacheResource("model", item_name, context)
            if item_group == 1 then
                PrecacheResource("model", string.gsub(item_name, "(.+)%.(.+)", "%1_left.%2"), context)
            end
            PrecacheUnitByNameSync(unit_name, context, -1)
        end
    end
    if not IsInToolsMode() then
        local heroes = LoadKeyValues("scripts/npc/activelist.txt")
        for k,v in pairs(heroes) do
            PrecacheUnitByNameSync(k, context, nil)
        end
    end
end