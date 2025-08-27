modifier_npc_dota_donate_item_illusion = class({})
function modifier_npc_dota_donate_item_illusion:IsHidden() return true end
function modifier_npc_dota_donate_item_illusion:IsPurgable() return false end
function modifier_npc_dota_donate_item_illusion:IsPurgeException() return false end
function modifier_npc_dota_donate_item_illusion:RemoveOnDeath() return false end
function modifier_npc_dota_donate_item_illusion:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_npc_dota_donate_item_illusion:OnCreated()
    if not IsServer() then return end
    self.invis_counter = 0
    self:SetHasCustomTransmitterData(true)
    self:StartIntervalThink(FrameTime())
end

function modifier_npc_dota_donate_item_illusion:OnIntervalThink()
    if not IsServer() then return end
    self:GetParent():StopAnimation()
end

function modifier_npc_dota_donate_item_illusion:CheckState()
    return
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVISIBLE] = self:GetCaster():HasModifier("modifier_editor_hidden") or self:GetCaster():IsInvisible(),
        [MODIFIER_STATE_UNSELECTABLE] = not self:GetCaster():HasModifier("modifier_editor_active") or self:GetParent():HasModifier("modifier_unselectable_custom"),
    }
end 

function modifier_npc_dota_donate_item_illusion:UpdateState(state)
    if not IsServer() then return end
    self.invis_counter = state
    self:SendBuffRefreshToClients()
end

function modifier_npc_dota_donate_item_illusion:AddCustomTransmitterData()
    return 
    {
        invis_counter = self.invis_counter,
    }
end

function modifier_npc_dota_donate_item_illusion:HandleCustomTransmitterData( data )
    self.invis_counter = data.invis_counter
end

function modifier_npc_dota_donate_item_illusion:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
    }
end

function modifier_npc_dota_donate_item_illusion:GetModifierInvisibilityLevel()
    if not self:GetCaster():HasModifier("modifier_editor_hidden") and self:GetCaster():IsInvisible() then
        return 1
    end
end
