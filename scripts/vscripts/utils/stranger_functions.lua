function CDOTA_BaseNPC:SetBlackScreen(on_off)
    if on_off then
        CustomGameEventManager:Send_ServerToPlayer(self:GetPlayerOwner(), "meepo_spore_set_black_screen", {turn = 1})
    else
        CustomGameEventManager:Send_ServerToPlayer(self:GetPlayerOwner(), "meepo_spore_set_black_screen", {})
    end
end

function CDOTA_BaseNPC:UpdateDNKCounter(cost, effect_data)
    HeroEditor.HERO_DNK_COUNTER[self:GetPlayerOwnerID()] = (HeroEditor.HERO_DNK_COUNTER[self:GetPlayerOwnerID()] or 0) + cost
    local modifier_current_player_dnk = self:AddNewModifier(self, nil, "modifier_current_player_dnk", {})
    if modifier_current_player_dnk then
        modifier_current_player_dnk:SetStackCount(HeroEditor.HERO_DNK_COUNTER[self:GetPlayerOwnerID()])
    end
    Timers:CreateTimer(0.1, function()
        CustomGameEventManager:Send_ServerToPlayer(self:GetPlayerOwner(), "meepo_spore_update_dnk_counter", {dnk = HeroEditor.HERO_DNK_COUNTER[self:GetPlayerOwnerID()]})
    end)
    if effect_data then
        local digit = string.len(tostring(math.floor(cost))) + 1
        local effect_cast_2 = ParticleManager:CreateParticleForPlayer( "particles/spore/dna_msg/dna_msg.vpcf", PATTACH_ABSORIGIN_FOLLOW, effect_data.target, effect_data.caster:GetPlayerOwner() )
        ParticleManager:SetParticleControl( effect_cast_2, 1, Vector( 0, cost, 0 ) )
        ParticleManager:SetParticleControl( effect_cast_2, 2, Vector( 3, digit, 0 ) )
        ParticleManager:ReleaseParticleIndex( effect_cast_2 )
    end
end

function CDOTA_BaseNPC:ChangeAnimation(animation, loop)
    if not loop then
        self.current_animation = animation
        self:StartGesture(animation)
        return
    end
    if self.current_animation and self.current_animation == animation then 
        return
    end
    if self.current_animation then
        self:RemoveGesture(self.current_animation)
    end
    self.current_animation = animation
    self:StartGestureFadeWithSequenceSettings(animation)
end

function CDOTA_BaseNPC:DeleteModifiersList(modifiers_list)
    for _, modifier_name in pairs(modifiers_list) do
        local modifier = self:FindModifierByName(modifier_name)
        if modifier then
            modifier:Destroy()
        end
    end
end

function IsLocationAvailable(location)
	if GridNav:IsBlocked(location) then
		return true
	end
	if not GridNav:CanFindPath( Vector(0,0,0), location ) then
		return true
	end
    local units = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, location, nil, 900, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
	if #units > 0 then
		return true
	end
	return false
end

function CDOTA_BaseNPC:CheckSpellAbuse()
    for _, mod in pairs(self:FindAllModifiers()) do
        if mod:GetName() == "modifier_life_stealer_infest_effect" then
            local life_stealer_consume = mod:GetCaster():FindAbilityByName("life_stealer_consume")
            if life_stealer_consume then
                life_stealer_consume:OnSpellStart()
            end
        end
    end
end