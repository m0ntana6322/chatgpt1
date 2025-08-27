LinkLuaModifier( "modifier_custom_bonus_2", "abilities/custom_bonus_2", LUA_MODIFIER_MOTION_NONE )

custom_bonus_2 = class({})

function custom_bonus_2:GetIntrinsicModifierName()
    return "modifier_custom_bonus_2"
end

modifier_custom_bonus_2 = class({})
function modifier_custom_bonus_2:IsHidden() return true end
function modifier_custom_bonus_2:IsPurgable() return false end
function modifier_custom_bonus_2:RemoveOnDeath() return false end
function modifier_custom_bonus_2:IsPurgeException() return false end
function modifier_custom_bonus_2:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_custom_bonus_2:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.target == self:GetParent() then return end
    local direction = (params.target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized()
    direction.z = 0
    params.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_generic_knockback_lua", { duration = 0.2, height = 30, distance = 50, IsStun = false, direction_x = direction.x, direction_y = direction.y} )
end