

modifier_item_buff_custom = class({})
function modifier_item_buff_custom:IsHidden() return true end
function modifier_item_buff_custom:IsPurgable() return false end
function modifier_item_buff_custom:IsPurgeException() return false end
function modifier_item_buff_custom:RemoveOnDeath() return false end
function modifier_item_buff_custom:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_buff_custom:OnCreated(params)
    if not IsServer() then return end
    self.item_current_name = params.item_name
    self.item_data = HeroEditor.UNIQUE_PLAYER_ITEM_INFOMARTION_FULL[self:GetCaster():GetPlayerOwnerID()][params.item_name]
    if self.item_data == nil then return end
    self.abilities_list = {}
    self.passive_abilities_active = {}
    if self.item_data and self.item_data.stats and self.item_data.stats.abilities and #self.item_data.stats.abilities > 0 then
        for _, ability_name in pairs(self.item_data.stats.abilities) do
            local ability = HeroEditor:AddAbilityToList(self:GetParent():GetPlayerOwnerID(), ability_name)
            if ability then
                table.insert(self.abilities_list, ability)
            end
        end
    end
    if self.item_data and self.item_data.stats and self.item_data.stats.passive_abilities and #self.item_data.stats.passive_abilities > 0 then
        for _, ability_name in pairs(self.item_data.stats.passive_abilities) do
            local ability = self:GetParent():AddAbility(ability_name)
            if ability then
                ability:SetLevel(1)
                table.insert(self.passive_abilities_active, ability)
            end
        end
    end
    self.has_pumpkin = false
    self.stats = {}
    self.stats = self.item_data.stats or {}
    if self.stats and self.stats["attack_type"] and self.stats["attack_type"] >= 2 then
        self:GetParent():SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
    end
    self:SetHasCustomTransmitterData( true )
    self:GetCaster():CalculateStatBonus(true)
    self:StartIntervalThink(0.1)
    for _, mod in pairs(self:GetParent():FindAllModifiersByName("modifier_item_buff_custom")) do
        if mod and mod.UpdateActive then
            mod:UpdateActive()
        end
    end
    self.modifier_aoe_increace_headliner = self:GetParent():FindModifierByName("modifier_aoe_increace_headliner")
    if self.modifier_aoe_increace_headliner then
        self.modifier_aoe_increace_headliner:Update()
    end
end

function modifier_item_buff_custom:UpdateActive()
    if not IsServer() then return end
    local is_mod_level = self.stats["level"]
    local is_mod_type = self.stats["mod_type"]
    local is_active = true
    local has_pumpkin = false
    self.has_pumpkin = false
    if is_mod_type and is_mod_level then
        for _, mod in pairs(self:GetParent():FindAllModifiersByName("modifier_item_buff_custom")) do
            if mod ~= self and mod.stats["mod_type"] == is_mod_type and (mod.stats["level"] > is_mod_level or (mod.stats["level"] == is_mod_level and mod:GetStackCount() == 0)) then
                is_active = false
            end
            if mod ~= self and mod.item_current_name == "models/others/33.vmdl" then
                has_pumpkin = true
            end
        end
    end
    if is_mod_type == nil then
        is_active = true
    end
    if string.find(self.item_current_name, "models/others/") or string.find(self.item_current_name, "wings") then
        has_pumpkin = false
    end
    if has_pumpkin then
        self.has_pumpkin = true
        self:SetStackCount(0)
    else
        if is_active then
            self:SetStackCount(0)
        else
            self:SetStackCount(1)
        end
    end
end

function modifier_item_buff_custom:IsAura()
    if self.stats["gem_vision"] and self.stats["gem_vision"] > 0 and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
        return true
    end
    return false 
end
function modifier_item_buff_custom:GetModifierAura() return "modifier_truesight" end
function modifier_item_buff_custom:GetAuraRadius()
    if self.stats["gem_vision"] and self.stats["gem_vision"] > 0 and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
        return self.stats["gem_vision"]
    end
end
function modifier_item_buff_custom:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_buff_custom:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_item_buff_custom:GetAuraSearchType() return DOTA_UNIT_TARGET_ALL end

function modifier_item_buff_custom:OnDestroy()
    if not IsServer() then return end
    local rechange_abilities = false
    local rechange_passive_abilities = false
    local is_ranged_active = false
    for _, mod in pairs(self:GetParent():FindAllModifiers()) do
        if mod and mod.stats and mod.stats["attack_type"] and mod.stats["attack_type"] >= 2 and mod ~= self then
            is_ranged_active = true
        end
        if #self.abilities_list > 0 then
            if mod and mod.item_current_name == self.item_current_name and #mod.abilities_list <= 0 then
                mod.abilities_list = self.abilities_list
                rechange_abilities = true
            end
        end
        if #self.passive_abilities_active > 0 then
            if mod and mod.item_current_name == self.item_current_name and #mod.passive_abilities_active <= 0 then
                mod.passive_abilities_active = self.passive_abilities_active
                rechange_passive_abilities = true
            end
        end
    end
    if not rechange_passive_abilities then
        if #self.passive_abilities_active > 0 then
            for _, ability in pairs(self.passive_abilities_active) do
                if ability and not ability:IsNull() then
                    local intrinsic_modifier = ability:GetIntrinsicModifierName()
                    if intrinsic_modifier then
                        local modifier_handle = self:GetParent():FindModifierByName(intrinsic_modifier)
                        if modifier_handle then
                            modifier_handle:Destroy()
                        end
                    end
                    self:GetParent():RemoveAbilityByHandle(ability)
                end
            end
        end
    end
    if not rechange_abilities then
        if #self.abilities_list > 0 then
            for _, ability_name in pairs(self.abilities_list) do
                HeroEditor:RemoveAbilityFromList(self:GetParent():GetPlayerOwnerID(), ability_name)
            end
        end
    end
    if not is_ranged_active then
        self:GetParent():SetAttackCapability( DOTA_UNIT_CAP_MELEE_ATTACK )
    end
    for _, mod in pairs(self:GetParent():FindAllModifiersByName("modifier_item_buff_custom")) do
        if mod and mod.UpdateActive then
            mod:UpdateActive()
        end
    end
    if self.modifier_aoe_increace_headliner then
        self.modifier_aoe_increace_headliner:Update()
    end
end

function modifier_item_buff_custom:AddCustomTransmitterData()
	local data = 
    {
		stats = self.stats,
        item_current_name = self.item_current_name,
        has_pumpkin = self.has_pumpkin
	}
	return data
end

function modifier_item_buff_custom:HandleCustomTransmitterData( data )
	self.stats = data.stats
    self.has_pumpkin = data.has_pumpkin
    self.item_current_name = data.item_current_name
end

function modifier_item_buff_custom:CheckState()
    local state = {}
    if self.stats and self.stats["attack_type"] and self.stats["attack_type"] >= 3 then
        state[MODIFIER_STATE_ATTACKS_ARE_MELEE] = true
    end
    if self.stats and self.stats["is_flying"] and not self:GetParent():HasModifier("modifier_editor_active") and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
        state[MODIFIER_STATE_FLYING] = true
        state[MODIFIER_STATE_NO_UNIT_COLLISION] = true
    end
    if self.stats and self.stats["trees_movement"] and not self:GetParent():HasModifier("modifier_editor_active") and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
        state[MODIFIER_STATE_ALLOW_PATHING_THROUGH_TREES] = true
    end
    if self.stats and self.stats["pierce_evasion"] and not self:GetParent():HasModifier("modifier_editor_active") and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
        state[MODIFIER_STATE_CANNOT_MISS] = true
    end
    return state
end

function modifier_item_buff_custom:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK,
        MODIFIER_PROPERTY_RESPAWNTIME_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_item_buff_custom:OnTakeDamage(params)
    if not IsServer() then return end
    if self:GetParent() ~= params.attacker then return end
    if self:GetParent() == params.unit then return end
    if params.unit:IsBuilding() then return end
    if params.damage <= 0 then return end
    if params.unit:IsIllusion() then return end
    if params.damage_type == DAMAGE_TYPE_PURE then return end
    if params.inflictor ~= nil and not self:GetParent():IsIllusion() and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then 
    	local bonus_percentage = 0
        for _, mod in pairs(self:GetParent():FindAllModifiers()) do
            if mod.GetModifierSpellLifestealRegenAmplify_Percentage and mod:GetModifierSpellLifestealRegenAmplify_Percentage() then
                bonus_percentage = bonus_percentage + mod:GetModifierSpellLifestealRegenAmplify_Percentage()
            end
        end    
        if self.stats["spell_lifesteal"] and self.stats["spell_lifesteal"] > 0 and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
            local heal = self.stats["spell_lifesteal"] / 100 * params.damage
            if self.has_pumpkin == 1 then
                heal = heal / 2
            end
            heal = heal * (bonus_percentage / 100 + 1)
            self:GetParent():Heal(heal, params.inflictor)
            local octarine = ParticleManager:CreateParticle( "particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, params.attacker )
            ParticleManager:ReleaseParticleIndex( octarine )
        end
    end
    if params.damage_category == DOTA_DAMAGE_CATEGORY_ATTACK and not self:GetParent():IsIllusion() and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then
        if self.stats["lifesteal"] and self.stats["lifesteal"] > 0 and (self:GetStackCount() == 0 or self.has_pumpkin == 1) then
            local heal = self.stats["lifesteal"] / 100 * params.damage
            if self.has_pumpkin == 1 then
                heal = heal / 2
            end
            self:GetParent():Heal(heal, nil)
            local effect_cast = ParticleManager:CreateParticle( "particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, params.attacker )
            ParticleManager:ReleaseParticleIndex( effect_cast )
        end
    end
end

function modifier_item_buff_custom:GetModifierMoveSpeedBonus_Percentage()
    if not IsServer() then return end
    local speed_bonus = 0
    if self.stats and self.stats["night_speed"] then
        if not GameRules:IsDaytime() then
            speed_bonus = speed_bonus + (self.stats["night_speed"] * (1- self:GetStackCount()))
        end
    end
    if self.stats and self.stats["water_speed"] then
        local origin = self:GetParent():GetAbsOrigin()
        local input = {startpos = origin+Vector(0,0,32),endpos = origin,mask = 32768}
        TraceLine(input)
        if input.hit then
            speed_bonus = speed_bonus + (self.stats["water_speed"] * (1- self:GetStackCount()))
        end
    end
    return speed_bonus
end

function modifier_item_buff_custom:GetModifierPercentageManacostStacking()
    local bonus = 0
    if not self.stats then return end
    if self.stats["mana_reduction"] and self.stats["mana_reduction"] > 0 then
        bonus = bonus + self.stats["mana_reduction"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierPercentageCooldown()
    local bonus = 0
    if not self.stats then return end
    if self.stats["cooldown_reduction"] and self.stats["cooldown_reduction"] > 0 then
        bonus = bonus + self.stats["cooldown_reduction"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetBonusDayVision()
    local bonus = 0
    if not self.stats then return end
    if self.stats["day_vision"] and self.stats["day_vision"] > 0 then
        bonus = bonus + self.stats["day_vision"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetBonusNightVision()
    local bonus = 0
    if not self.stats then return end
    if self.stats["night_vision"] and self.stats["night_vision"] > 0 then
        bonus = bonus + self.stats["night_vision"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierPreAttack_BonusDamage()
    local bonus = 0
    if not self.stats then return end
    if self.stats["attack_damage"] and self.stats["attack_damage"] > 0 then
        bonus = bonus + self.stats["attack_damage"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierAttackSpeedBonus_Constant()
    local bonus = 0
    if not self.stats then return end
    if self.stats["attack_speed"] and self.stats["attack_speed"] > 0 then
        bonus = bonus + self.stats["attack_speed"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierAttackRangeBonus()
    local bonus = 0
    if not self.stats then return end
    if self.stats["attack_range"] and self.stats["attack_range"] > 0 then
        bonus = bonus + self.stats["attack_range"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierBonusStats_Strength()
    local bonus = 0
    if not self.stats then return end
    if self.stats["strength"] and self.stats["strength"] > 0 then
        bonus = bonus + self.stats["strength"]
    end
    if self.stats["strength_gain"] and self.stats["strength_gain"] > 0 then
        bonus = bonus + (self.stats["strength_gain"] * self:GetParent():GetLevel())
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierBonusStats_Agility()
    local bonus = 0
    if not self.stats then return end
    if self.stats["agility"] and self.stats["agility"] > 0 then
        bonus = bonus + self.stats["agility"]
    end
    if self.stats["agility_gain"] and self.stats["agility_gain"] > 0 then
        bonus = bonus + (self.stats["agility_gain"] * self:GetParent():GetLevel())
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierBonusStats_Intellect()
    local bonus = 0
    if not self.stats then return end
    if self.stats["intellect"] and self.stats["intellect"] > 0 then
        bonus = bonus + self.stats["intellect"]
    end
    if self.stats["intellect_gain"] and self.stats["intellect_gain"] > 0 then
        bonus = bonus + (self.stats["intellect_gain"] * self:GetParent():GetLevel())
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierPhysicalArmorBonus()
    local bonus = 0
    if not self.stats then return end
    if self.stats["armor"] and self.stats["armor"] > 0 then
        bonus = bonus + self.stats["armor"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierHealthBonus()
    local bonus = 0
    if not self.stats then return end
    if self.stats["health"] and self.stats["health"] > 0 then
        bonus = bonus + self.stats["health"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierHealthRegen()
    local bonus = 0
    if not self.stats then return end
    if self.stats["health_regen"] and self.stats["health_regen"] > 0 then
        bonus = bonus + self.stats["health_regen"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierManaBonus()
    local bonus = 0
    if not self.stats then return end
    if self.stats["mana"] and self.stats["mana"] > 0 then
        bonus = bonus + self.stats["mana"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierConstantManaRegen()
    local bonus = 0
    if not self.stats then return end
    if self.stats["mana_regen"] and self.stats["mana_regen"] > 0 then
        bonus = bonus + self.stats["mana_regen"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierMoveSpeedBonus_Constant()
    local bonus = 0
    if not self.stats then return end
    if self.stats["movement_speed"] and self.stats["movement_speed"] > 0 then
        bonus = bonus + self.stats["movement_speed"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierPreAttack_CriticalStrike()
    local bonus = 0
    if not self.stats then return end
    local chance = 0
    if self.stats["critical_damage"] and self.stats["critical_damage"] > 0 then
        bonus = bonus + self.stats["critical_damage"]
    end
    if self.stats["critical_chance"] and self.stats["critical_chance"] > 0 then
        chance = chance + self.stats["critical_chance"]
    end
    if RollPercentage(chance) then
        return bonus * (1- self:GetStackCount())
    end
end

function modifier_item_buff_custom:GetModifierEvasion_Constant()
    local bonus = 0
    if not self.stats then return end
    if self.stats["evasion"] and self.stats["evasion"] > 0 then
        bonus = bonus + self.stats["evasion"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierMagicalResistanceBonus()
    local bonus = 0
    if not self.stats then return end
    if self.stats["magical_resistance"] and self.stats["magical_resistance"] > 0 then
        bonus = bonus + self.stats["magical_resistance"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierStatusResistanceStacking()
    local bonus = 0
    if not self.stats then return end
    if self.stats["status_resistance"] and self.stats["status_resistance"] > 0 then
        bonus = bonus + self.stats["status_resistance"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierSpellAmplify_Percentage()
    local bonus = 0
    if not self.stats then return end
    if self.stats["spell_amplify"] and self.stats["spell_amplify"] > 0 then
        bonus = bonus + self.stats["spell_amplify"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierIncomingDamage_Percentage()
    local bonus = 0
    if not self.stats then return end
    if self.stats["incoming_damage"] and self.stats["incoming_damage"] > 0 then
        bonus = bonus + self.stats["incoming_damage"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierCastRangeBonusStacking()
    local bonus = 0
    if not self.stats then return end
    if self.stats["cast_range"] and self.stats["cast_range"] > 0 then
        bonus = bonus + self.stats["cast_range"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierTotal_ConstantBlock(params)
    if not IsServer() then return end
    local bonus = 0
    if not self.stats then return end
    if self.stats["universal_evasion_chance"] and self.stats["universal_evasion_chance"] > 0 then
        bonus = bonus + self.stats["universal_evasion_chance"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    if RollPercentage(bonus) then
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:ReleaseParticleIndex(particle)
        return params.damage
    end
end

function modifier_item_buff_custom:GetModifierDNKChanceIncrease()
    local bonus = 0
    if not self.stats then return end
    if self.stats["dnk_chance"] and self.stats["dnk_chance"] > 0 then
        bonus = bonus + self.stats["dnk_chance"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierBonusDNKPassive()
    local bonus = 0
    if not self.stats then return end
    if self.stats["creep_alchemist_bonus_dnk"] and self.stats["creep_alchemist_bonus_dnk"] > 0 then
        bonus = bonus + self.stats["creep_alchemist_bonus_dnk"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierPercentageRespawnTime()
    local bonus = 0
    if not self.stats then return end
    if self.stats["respawn_time"] and self.stats["respawn_time"] > 0 then
        bonus = bonus + (self.stats["respawn_time"] / 100)
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierAoEBonusConstantCustom()
    local bonus = 0
    if not self.stats then return end
    if self.stats["aoe_radius"] and self.stats["aoe_radius"] > 0 then
        bonus = bonus + self.stats["aoe_radius"]
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end

function modifier_item_buff_custom:GetModifierTotalDamageOutgoing_Percentage(params)
    if not IsServer() then return end
    local bonus = 0
    if not self.stats then return end
    if params.target and (params.target:IsCreep() or params.target:IsNeutralUnitType()) then
        if self.stats["damage_creep_increase"] and self.stats["damage_creep_increase"] > 0 then
            bonus = bonus + self.stats["damage_creep_increase"]
        end
    end
    if params.target and params.target:IsBuilding() then
        if self.stats["bonus_tower_damage"] and self.stats["bonus_tower_damage"] > 0 then
            bonus = bonus + self.stats["bonus_tower_damage"]
        end
    end
    if self.has_pumpkin == 1 then
        bonus = bonus / 2
    end
    return bonus * (1- self:GetStackCount())
end