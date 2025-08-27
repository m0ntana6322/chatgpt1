modifier_invul_duration = class({})
function modifier_invul_duration:IsHidden() return true end
function modifier_invul_duration:IsPurgable() return false end
function modifier_invul_duration:IsPurgeException() return false end
function modifier_invul_duration:RemoveOnDeath() return false end
function modifier_invul_duration:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_invul_duration:CheckState()
    return
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end