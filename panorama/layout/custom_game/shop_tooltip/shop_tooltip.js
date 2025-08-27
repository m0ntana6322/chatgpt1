var ITEMS_INFO_TABLE = CustomNetTables.GetTableValue("spore_items", "items_info_" + String(Game.GetLocalPlayerID()));
var LOCALIZE_TABLE =
{
    attack_damage : "Урон",
    attack_speed : "Скорость атаки",
    attack_range : "Дальность атаки",
    strength : "Сила",
    strength_gain : "Прирост силы",
    agility : "Ловкость",
    agility_gain : "Прирост ловкости",
    intellect : "Интеллект",
    intellect_gain : "Прирост интеллекта",
    armor : "Броня",
    health : "Здоровье",
    health_regen : "Регенерация здоровья",
    mana : "Мана",
    mana_regen : "Регенерация маны",
    movement_speed : "Скорость передвижения",
    attack_range : "Дальность атаки",
    evasion : "К уклонению",
    spell_amplify : "Урон от способностей",
    magical_resistance : "Сопротивление магии",
    status_resistance : "Сопротивление эффектам",
    critical_chance : "Шанс критической атаки",
    critical_damage : "Критический урон",
    day_vision : "Дневной обзор",
    night_vision : "Ночной Обзор",
    spell_lifesteal : "Вампиризм заклинаний",
    lifesteal : "Вампиризм",
    cooldown_reduction : "Уменьшение перезарядки способностей и предметов",
    mana_reduction : "Уменьшение траты и потери маны",
    incoming_damage : "Уменьшение входящего урона",
    cast_range : "Дальности способностей и предметов",
    universal_evasion_chance : "Шанс универсального уклонения",
    dnk_chance : "Шанс к выпадению ДНК",
    aoe_radius : "К радиусу способностей",
    damage_creep_increase : "Увеличение урона по крипам",
    bonus_tower_damage : "Увеличение урона по башням",
}

var ImageList =
{
    attack_damage : "s2r://panorama/images/hud/reborn/icon_damage_psd.vtex",
    attack_speed : "s2r://panorama/images/hud/reborn/icon_attack_speed_psd.vtex",
    attack_range : "s2r://panorama/images/hud/reborn/icon_attack_range_psd.vtex",
    strength : "s2r://panorama/images/primary_attribute_icons/primary_attribute_icon_strength_psd.vtex",
    agility : "s2r://panorama/images/primary_attribute_icons/primary_attribute_icon_agility_psd.vtex",
    intellect : "s2r://panorama/images/primary_attribute_icons/primary_attribute_icon_intelligence_psd.vtex",
    armor : "s2r://panorama/images/hud/reborn/icon_armor_psd.vtex",
    evasion : "s2r://panorama/images/hud/reborn/icon_evasion_png.vtex",
    magical_resistance : "s2r://panorama/images/hud/reborn/icon_magic_resist_psd.vtex",
    status_resistance : "s2r://panorama/images/hud/reborn/icon_magic_resist_psd.vtex",
}
var PERCENT_INFO = 
{
    evasion : true,
    spell_amplify : true,
    magical_resistance : true,
    status_resistance : true,
    critical_chance : true,
    critical_damage : true,
    spell_lifesteal : true,
    lifesteal : true,
    cooldown_reduction : true,
    mana_reduction : true,
    universal_evasion_chance: true,
    dnk_chance : true,
    damage_creep_increase : true,
    bonus_tower_damage : true,
    incoming_damage: true,
}

var EFFECTS_LIST = 
{
    trees_movement : "Герой получает возможность проходить сквозь деревья",
    pierce_evasion : "Герой получает возможность не промахиваться атаками",
    night_speed : "Герой ускоряется на 40% во время ночи",
    creep_alchemist_bonus_dnk : "Герой получает 1 днк за каждое убитое существо",
    water_speed : "Герой передвигается на 30% быстрее по воде",
    gem_vision : "Герой раскрывает невидимость всех существ в радиусе 400",
    d_f_slots_activated : "Герой получает возможность выбирать способности для 4 и 5 слота",
    respawn_time : "Герой возрождается на 20% быстрее",
    is_flying : "Герой получает возможность полета",
    attack_type : "",
}

function UpdateTooltip()
{
    $("#StatsList").RemoveAndDeleteChildren()
    $("#AbilitiesList").RemoveAndDeleteChildren()
    $("#EffectsList").RemoveAndDeleteChildren()
    $("#AbilitiesChild").visible = false
    $("#BonusesChild").visible = false
    $("#EffectsChild").visible = false
    $("#ReachLevelNeed").visible = false
    $("#StatsPanel").SetHasClass("IsImmortal", false)
    $("#StatsPanel").SetHasClass("IsPurple", false)

    let item_name = $.GetContextPanel().GetAttributeString("item_name", "")
    let info_table = ITEMS_INFO_TABLE[item_name]

    if (info_table && info_table["rare"] == "immortal")
    {
        $("#StatsPanel").SetHasClass("IsImmortal", true)
    }

    if (info_table && info_table["rare"] == "purple")
    {
        $("#StatsPanel").SetHasClass("IsPurple", true)
    }
    
    if (info_table && info_table.stats)
    {
        for (let stat_name in LOCALIZE_TABLE)
        {
            let has_value = info_table.stats[stat_name]
            let is_buff = false
            if (info_table.buffs && info_table.buffs[stat_name])
            {
                is_buff = true
            }
            if (has_value != null && !is_buff)
            {
                let StatsLine = $.CreatePanel("Panel", $("#StatsList"), "")
                StatsLine.AddClass("StatsLine")
                
                let StatsIcon = $.CreatePanel("Panel", StatsLine, "")
                StatsIcon.AddClass("StatsIcon")

                let StatsNumber = $.CreatePanel("Label", StatsLine, "")
                StatsNumber.AddClass("StatsNumber")
                has_value = Number(has_value)
                if (has_value > 0)
                {
                    StatsNumber.text = "+"
                }
                if (has_value && has_value < 1)
                {
                    has_value = has_value.toFixed(2)
                } 
                StatsNumber.text = StatsNumber.text + has_value
                if (PERCENT_INFO[stat_name])
                {
                    StatsNumber.text = StatsNumber.text + "%"
                }
                if (has_value == 0)
                {
                    StatsLine.visible = false
                }
                let StatsName = $.CreatePanel("Label", StatsLine, "")
                StatsName.AddClass("StatsName")
                StatsName.text = LOCALIZE_TABLE[stat_name]

                $("#BonusesChild").visible = true
            }
        }

        for (let effect_name in EFFECTS_LIST)
        {
            if (info_table.stats[effect_name])
            {
                if (effect_name != "attack_type") { continue }

                let effect_description = EFFECTS_LIST[effect_name]

                let EffectLabel = $.CreatePanel("Label", $("#StatsList"), "")
                EffectLabel.AddClass("EffectLabel")
                EffectLabel.style.paddingLeft = "0px"

                if (effect_name == "attack_type" && info_table.stats[effect_name] == 1)
                {
                    effect_description = "Герой имеет ближний тип атаки"
                }
                if (effect_name == "attack_type" && info_table.stats[effect_name] == 2)
                {
                    effect_description = "Герой имеет дальний тип атаки"
                }
                if (effect_name == "attack_type" && info_table.stats[effect_name] == 3)
                {
                    effect_description = "Герой имеет ближний и дальний тип атаки"
                }

                EffectLabel.text = effect_description
                
                $("#BonusesChild").visible = true
            }
        }

        if (info_table.stats && info_table.stats["abilities"])
        {
            for (let id in info_table.stats["abilities"])
            {
                let ability_name = info_table.stats["abilities"][id]
                
                let NewAbilityPanel = $.CreatePanel("Panel", $("#AbilitiesList"), "")
                NewAbilityPanel.AddClass("NewAbilityPanel")

                let DOTAAbilityImageCustom = $.CreatePanel("DOTAAbilityImage", NewAbilityPanel, ability_name)
                DOTAAbilityImageCustom.AddClass("DOTAAbilityImageCustom")
                DOTAAbilityImageCustom.abilityname = ability_name;

                $("#AbilitiesChild").visible = true
            }
        }

        for (let stat_name in LOCALIZE_TABLE)
        {
            let has_value = info_table.stats[stat_name]
            let is_buff = false
            if (info_table.buffs && info_table.buffs[stat_name])
            {
                is_buff = true
            }
            if (is_buff)
            {
                let StatsLine = $.CreatePanel("Panel", $("#EffectsList"), "")
                StatsLine.AddClass("StatsLine")
                StatsLine.AddClass("StatsLineEffects")
                let StatsIcon = $.CreatePanel("Panel", StatsLine, "")
                StatsIcon.AddClass("StatsIcon")
                let StatsNumber = $.CreatePanel("Label", StatsLine, "")
                StatsNumber.AddClass("StatsNumber")
                has_value = Number(has_value)
                if (has_value > 0)
                {
                    StatsNumber.text = "+"
                }
                if (has_value && has_value < 1)
                {
                    has_value = has_value.toFixed(2)
                } 
                StatsNumber.text = StatsNumber.text + has_value
                if (PERCENT_INFO[stat_name])
                {
                    StatsNumber.text = StatsNumber.text + "%"
                }
                if (has_value == 0)
                {
                    StatsLine.visible = false
                }
                let StatsName = $.CreatePanel("Label", StatsLine, "")
                StatsName.AddClass("StatsName")
                StatsName.text = LOCALIZE_TABLE[stat_name]

                $("#EffectsChild").visible = true
            }
        }

        for (let effect_name in EFFECTS_LIST)
        {
            if (info_table.stats[effect_name])
            {
                if (effect_name == "attack_type") { continue }

                let effect_description = EFFECTS_LIST[effect_name]

                let NewEffectPanel = $.CreatePanel("Panel", $("#EffectsList"), "")
                NewEffectPanel.AddClass("NewEffectPanel")

                let EffectLabel = $.CreatePanel("Label", NewEffectPanel, "")
                EffectLabel.AddClass("EffectLabel")

                if (effect_name == "attack_type" && info_table.stats[effect_name] == 1)
                {
                    effect_description = "Герой имеет ближний тип атаки"
                }
                if (effect_name == "attack_type" && info_table.stats[effect_name] == 2)
                {
                    effect_description = "Герой имеет дальний тип атаки"
                }
                if (effect_name == "attack_type" && info_table.stats[effect_name] == 3)
                {
                    effect_description = "Герой имеет ближний и дальний тип атаки"
                }

                EffectLabel.text = effect_description

                $("#EffectsChild").visible = true
            }
        }
        if (info_table.stats && info_table.stats["passive_abilities"])
        {
            for (let id in info_table.stats["passive_abilities"])
            {
                let ability_name = info_table.stats["passive_abilities"][id]
                if (ability_name == "life_stealer_consume") { continue }
                if (ability_name == "primal_beast_onslaught_release") { continue }
                
                let NewEffectPanel = $.CreatePanel("Panel", $("#EffectsList"), "")
                NewEffectPanel.AddClass("NewEffectPanel")

                let EffectLabel = $.CreatePanel("Label", NewEffectPanel, "")
                EffectLabel.AddClass("EffectLabel")
                EffectLabel.html = true
                let localize = $.Localize("#DOTA_TOOLTIP_ABILITY_"+ability_name+"_Description")
                localize = GameUI.ReplaceDOTAAbilitySpecialValues(ability_name, localize)
                EffectLabel.text = localize

                $("#EffectsChild").visible = true
            }
        }

        let player_level = Players.GetLevel( Players.GetLocalPlayer() )
        let reach_level = ITEMS_INFO_TABLE[item_name]["level_need"]
        if (reach_level > player_level) 
        { 
            $("#ReachLevelNeed").visible = true
            $("#ReachLevelNeedText").text = $.Localize("#SporeEditor_reach_level_need") + reach_level
        }
    }
}