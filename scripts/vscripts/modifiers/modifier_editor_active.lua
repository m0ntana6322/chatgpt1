modifier_editor_active = class({})
function modifier_editor_active:IsHidden() return true end
function modifier_editor_active:IsPurgable() return false end

function modifier_editor_active:OnCreated()
    if not IsServer() then return end
    self.teleport_origin = HeroEditor.REGISTER_POINTS[self:GetParent():GetPlayerOwnerID()]
    self:StartIntervalThink(0.1)
end

function modifier_editor_active:OnIntervalThink()
    if not IsServer() then return end
    if self.teleport_origin then
        local distance = (self.teleport_origin - self:GetParent():GetAbsOrigin()):Length2D()
        if distance > 300 then
            self:GetParent():SetAbsOrigin(self.teleport_origin)
        end
    end
end