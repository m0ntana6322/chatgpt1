modifier_item_illusion_custom = class({})
function modifier_item_illusion_custom:IsHidden() return true end
function modifier_item_illusion_custom:IsPurgable() return false end
function modifier_item_illusion_custom:IsPurgeException() return false end
function modifier_item_illusion_custom:OnDestroy()
    if not IsServer() then return end
    for _, item in pairs(self:GetParent().illusion_items) do
        item.timer_parent = nil
        item:AddNoDraw()
        item:AddEffects(EF_NODRAW)
        UTIL_Remove(item)
    end
end