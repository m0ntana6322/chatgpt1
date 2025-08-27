modifier_spore_skeleton_point = class({})

function modifier_spore_skeleton_point:OnCreated()
    if not IsServer() then return end
    self.radius_inner = 250
    self.radius_outer = 0
    self.team = self:GetParent():GetTeamNumber()
    self:StartIntervalThink(FrameTime())
    self.particle_friendly = nil
    self.particle_enemies = nil

    if self.team == DOTA_TEAM_GOODGUYS then
        self.particle_friendly = ParticleManager:CreateParticleForTeam("particles/spore/limb_collect_ring/limb_collect_ring_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent(), DOTA_TEAM_GOODGUYS)
        ParticleManager:SetParticleControl(self.particle_friendly, 1, Vector(self.radius_inner, 0, 0))
        self:AddParticle(self.particle_friendly, false, false, -1, false, false)

        self.particle_enemies = ParticleManager:CreateParticleForTeam("particles/spore/limb_collect_ring/limb_collect_ring_inactive.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent(), DOTA_TEAM_BADGUYS)
        ParticleManager:SetParticleControl(self.particle_enemies, 1, Vector(self.radius_inner, 0, 0))
        self:AddParticle(self.particle_enemies, false, false, -1, false, false)
    elseif self.team == DOTA_TEAM_BADGUYS then
        self.particle_friendly = ParticleManager:CreateParticleForTeam("particles/spore/limb_collect_ring/limb_collect_ring_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent(), DOTA_TEAM_BADGUYS)
        ParticleManager:SetParticleControl(self.particle_friendly, 1, Vector(self.radius_inner, 0, 0))
        self:AddParticle(self.particle_friendly, false, false, -1, false, false)

        self.particle_enemies = ParticleManager:CreateParticleForTeam("particles/spore/limb_collect_ring/limb_collect_ring_inactive.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent(), DOTA_TEAM_GOODGUYS)
        ParticleManager:SetParticleControl(self.particle_enemies, 1, Vector(self.radius_inner, 0, 0))
        self:AddParticle(self.particle_enemies, false, false, -1, false, false)
    end
    self.active_sound = false
    GameRules:ExecuteTeamPing(self.team, self:GetParent():GetAbsOrigin().x, self:GetParent():GetAbsOrigin().y, nil, 0)
    self.npc_dota_skeleton_unit = CreateUnitByName("npc_dota_skeleton_unit", self:GetParent():GetAbsOrigin(), false, nil, nil, self.team)
    if self.npc_dota_skeleton_unit then
        self.npc_dota_skeleton_unit:SetAbsOrigin(self:GetParent():GetAbsOrigin())
        self.npc_dota_skeleton_unit:AddNewModifier(self.npc_dota_skeleton_unit, nil, "modifier_skeleton_unit_handler", {})
        self.npc_dota_skeleton_unit:SetDayTimeVisionRange(self.radius_inner / 2)
        self.npc_dota_skeleton_unit:SetNightTimeVisionRange(self.radius_inner / 2)
    end
end

function modifier_spore_skeleton_point:OnIntervalThink()
    if not IsServer() then return end
    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius_inner, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, FIND_ANY_ORDER, false)
    local enemies = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, self.radius_inner, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, FIND_ANY_ORDER, false)
    if #enemies > 0 then
        return
    end
    if #units > 0 then
        self.radius_outer = math.min(self.radius_outer + (self.radius_inner / 3 * FrameTime()), self.radius_inner)
        if not self.active_sound then
            self:GetParent():EmitSound("LotusPool.Channel")
            self.active_sound = true
        end
    else
        self.radius_outer = math.max(0, self.radius_outer - (self.radius_inner * FrameTime()))
        if self.active_sound then
            self:GetParent():StopSound("LotusPool.Channel")
            self.active_sound = false
        end
    end
    if self.particle_enemies then
        ParticleManager:SetParticleControl(self.particle_enemies, 1, Vector(self.radius_inner, self.radius_outer, 0))
    end
    if self.particle_friendly then
        ParticleManager:SetParticleControl(self.particle_friendly, 1, Vector(self.radius_inner, self.radius_outer, 0))
    end
    if self.radius_outer >= self.radius_inner and #units > 0 then
        self:StartIntervalThink(-1)
        self:GetParent():StopSound("LotusPool.Channel")
        HeroEditor:AddSkeletonToPlayer(units[1]:GetPlayerOwnerID(), self:GetParent():GetAbsOrigin())
        self:Destroy()
    end
end

function modifier_spore_skeleton_point:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("LotusPool.Channel")
    if self.npc_dota_skeleton_unit then
        UTIL_Remove(self.npc_dota_skeleton_unit)
    end
end