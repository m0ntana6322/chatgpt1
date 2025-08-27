LinkLuaModifier("modifier_editor_start", "abilities/editor_start", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_editor_start_handler", "abilities/editor_start", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_editor_start_active", "abilities/editor_start", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_editor_start_damage", "abilities/editor_start", LUA_MODIFIER_MOTION_NONE)

editor_start = class({})

function editor_start:GetIntrinsicModifierName()
    return "modifier_editor_start_handler"
end

function editor_start:OnAbilityPhaseStart()
    if self:GetCaster():HasModifier("modifier_editor_start_damage") then
        CustomGameEventManager:Send_ServerToPlayer(self:GetCaster():GetPlayerOwner(), "SendCustomError", {msg="editor_start_damage_error"})
    end
    return true
end

function editor_start:OnChannelThink(flInterval)
    if self:GetCaster():HasModifier("modifier_editor_start_damage") then
        self:GetCaster():Stop()
        self:GetCaster():Interrupt()
    end
end

function editor_start:OnSpellStart()
    if not IsServer() then return end
    if self:GetCaster():HasModifier("modifier_editor_start_damage") then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_editor_start", {})
end

function editor_start:OnChannelFinish(bInterrupted)
    if not IsServer() then return end
    local modifier_editor_start = self:GetCaster():FindModifierByName("modifier_editor_start")
    if bInterrupted then
        modifier_editor_start:Destroy()
        return
    end
    self:GetCaster():CheckSpellAbuse()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_editor_start_active", {})
end

modifier_editor_start = class({})
function modifier_editor_start:IsHidden() return true end
function modifier_editor_start:IsPurgable() return false end
function modifier_editor_start:IsPurgeException() return false end
function modifier_editor_start:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/spore_editor/spore_editor_egg.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    self:AddParticle(particle, false, false, -1, false, false)
end

modifier_editor_start_active = class({})

function modifier_editor_start_active:OnCreated()
    if not IsServer() then return end
    HeroEditor:PlayerStartEditorHero(self:GetParent(), self:GetParent():GetPlayerOwnerID())
end

function modifier_editor_start_active:CheckState()
    return
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_editor_start_active:OnDestroy()
    if not IsServer() then return end
    local modifier_editor_start = self:GetParent():FindModifierByName("modifier_editor_start")
    if modifier_editor_start then
        modifier_editor_start:Destroy()
    end
end

modifier_editor_start_handler = class({})
function modifier_editor_start_handler:IsHidden() return true end
function modifier_editor_start_handler:IsPurgable() return false end
function modifier_editor_start_handler:IsPurgeException() return false end
function modifier_editor_start_handler:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end
function modifier_editor_start_handler:OnTakeDamage(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if not params.attacker:IsRealHero() then return end
    if params.attacker:GetTeamNumber() == self:GetParent():GetTeamNumber() then return end
    if not HeroEditor.IS_INFINITY_EDITOR_TIME then return end
    self:GetParent():AddNewModifier(self:GetParent(), nil, "modifier_editor_start_damage", {duration = 3})
end

modifier_editor_start_damage = class({})
function modifier_editor_start_damage:IsPurgable() return false end
function modifier_editor_start_damage:IsPurgeException() return false end