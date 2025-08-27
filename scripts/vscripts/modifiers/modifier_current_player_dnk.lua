require("configs/settings_other")

modifier_current_player_dnk = class({})
function modifier_current_player_dnk:IsHidden() return true end
function modifier_current_player_dnk:IsPurgable() return false end
function modifier_current_player_dnk:IsPurgeException() return false end
function modifier_current_player_dnk:RemoveOnDeath() return false end
function modifier_current_player_dnk:GetTexture() return "dnk" end
function modifier_current_player_dnk:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_DEATH,
    }
end
function modifier_current_player_dnk:OnDeath(params)
    if params.attacker ~= self:GetParent() then return end
    if params.unit == self:GetParent() then return end
    if params.unit:IsIllusion() then return end
    if params.unit:IsTempestDouble() then return end
    if params.unit:IsBuilding() then return end
    if params.unit:IsReincarnating() then return end
    local bonus_hero = DNK_HERO_BONUS
    local bonus_creep = DNK_CREEP_BONUS
    local time = math.floor(GameRules:GetDOTATime(false, false) / 60)
    local mult = math.floor(time / HOW_MUCH_TIME_TO_BONUS_DNK_MINUTES)
    if mult > 0 then
        bonus_hero = bonus_hero + (mult * HOW_MUCH_BONUS_DNK_HERO)
        bonus_creep = bonus_creep + (mult * HOW_MUCH_BONUS_DNK_CREEP)
    end
    local current_chance = 0
    local current_bonus = 0
    local passive_dnk = 0
    if params.unit:IsRealHero() then
        current_chance = DNK_DROP_HERO_CHANCE
        current_bonus = bonus_hero
    else
        current_chance = DNK_DROP_CREEP_CHANCE
        current_bonus = bonus_creep
    end
    for _, mod in pairs(self:GetParent():FindAllModifiersByName("modifier_item_buff_custom")) do
        if mod and mod.GetModifierDNKChanceIncrease then
            current_chance = current_chance + mod:GetModifierDNKChanceIncrease()
        end
        if mod and mod.GetModifierBonusDNKPassive then
            passive_dnk = passive_dnk + mod:GetModifierBonusDNKPassive()
        end
    end
    local full_bonus = 0
    if string.find(params.unit:GetUnitName(), "npc_dota_observer_wards") then
        current_chance = 100
        current_bonus = DNK_DROP_WARD
    end
    if RollPercentage(current_chance) then
        self:GetParent():UpdateDNKCounter(current_bonus)
        full_bonus = full_bonus + current_bonus
    end
    if passive_dnk > 0 then
        self:GetParent():UpdateDNKCounter(passive_dnk)
        full_bonus = full_bonus + passive_dnk
    end
    if full_bonus > 0 then
        local digit = string.len(tostring(math.floor(full_bonus))) + 1
        local effect_cast_2 = ParticleManager:CreateParticleForPlayer( "particles/spore/dna_msg/dna_msg.vpcf", PATTACH_ABSORIGIN_FOLLOW, params.unit, self:GetParent():GetPlayerOwner() )
        ParticleManager:SetParticleControl( effect_cast_2, 1, Vector( 0, full_bonus, 0 ) )
        ParticleManager:SetParticleControl( effect_cast_2, 2, Vector( 3, digit, 0 ) )
        ParticleManager:ReleaseParticleIndex( effect_cast_2 )
    end
end