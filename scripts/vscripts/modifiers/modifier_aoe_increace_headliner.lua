modifier_aoe_increace_headliner = class({})
modifier_aoe_increace_headliner.abi_special_value_aoe_increase = modifier_aoe_increace_headliner.abi_special_value_aoe_increase or {}

function modifier_aoe_increace_headliner:IsHidden() return true end
function modifier_aoe_increace_headliner:IsDebuff() return false end
function modifier_aoe_increace_headliner:IsPurgable() return false end
function modifier_aoe_increace_headliner:IsPurgeException() return false end
function modifier_aoe_increace_headliner:IsStunDebuff() return false end
function modifier_aoe_increace_headliner:RemoveOnDeath() return false end
function modifier_aoe_increace_headliner:DestroyOnExpire() return false end

function modifier_aoe_increace_headliner:IsAOEIncrease(ability, ability_special_value)
    local ability_name = ability:GetAbilityName()
    if not self.abi_special_value_aoe_increase[ability_name] then
        self.abi_special_value_aoe_increase[ability_name] = {}
        ability_key_values = GetAbilityKeyValuesByName(ability_name)
        local ability_values = ability_key_values.AbilityValues or {}
        for name, value in pairs(ability_values) do
            if value.affected_by_aoe_increase then
                self.abi_special_value_aoe_increase[ability_name][name] = true
            else 
                self.abi_special_value_aoe_increase[ability_name][name] = false
            end
        end
    end
    if value ~= 0 then
        return self.abi_special_value_aoe_increase[ability_name][ability_special_value]
    end
    return false
end

function modifier_aoe_increace_headliner:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
    }
end

function modifier_aoe_increace_headliner:GetModifierOverrideAbilitySpecial(data)
	if data.ability and data.ability_special_value and self:IsAOEIncrease(data.ability, data.ability_special_value) then
		return 1
	end
end

function modifier_aoe_increace_headliner:Update()
    if not IsServer() then return end
    local bonus_value = 0
    for _, mod in pairs(self:GetParent():FindAllModifiersByName("modifier_item_buff_custom")) do
        if mod and mod.GetModifierAoEBonusConstantCustom then
            bonus_value = bonus_value + mod:GetModifierAoEBonusConstantCustom()
        end
    end
    self:SetStackCount(bonus_value)
end

function modifier_aoe_increace_headliner:GetModifierOverrideAbilitySpecialValue(data)
    if not data.ability:GetCaster() == self:GetParent() then return end
    if data.ability_special_value == "AbilityBehavior" then
        return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
    end
    if data.ability and data.ability:GetCaster() == self:GetParent() then
        local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
        value = value + self:GetStackCount()
        return value
    end
end