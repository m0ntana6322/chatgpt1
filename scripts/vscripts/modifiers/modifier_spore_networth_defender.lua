modifier_spore_networth_defender = class({})
function modifier_spore_networth_defender:IsPurgable() return false end
function modifier_spore_networth_defender:IsPurgeException() return false end
function modifier_spore_networth_defender:IsHidden() return false end
function modifier_spore_networth_defender:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end
function modifier_spore_networth_defender:GetModifierIncomingDamage_Percentage()
    return self:GetStackCount() * -10
end