LinkLuaModifier( "modifier_custom_bonus_1", "abilities/custom_bonus_1", LUA_MODIFIER_MOTION_NONE )

custom_bonus_1 = class({})

function custom_bonus_1:GetIntrinsicModifierName()
    return "modifier_custom_bonus_1"
end

modifier_custom_bonus_1 = class({})
function modifier_custom_bonus_1:IsHidden() return true end
function modifier_custom_bonus_1:IsPurgable() return false end
function modifier_custom_bonus_1:RemoveOnDeath() return false end
function modifier_custom_bonus_1:IsPurgeException() return false end
function modifier_custom_bonus_1:CheckState()
    return
    {
        [MODIFIER_STATE_CAN_USE_BACKPACK_ITEMS] = true,
    }
end