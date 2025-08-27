modifier_editor_save_buff = class({})
function modifier_editor_save_buff:IsPurgable() return false end
function modifier_editor_save_buff:RemoveOnDeath() return false end
function modifier_editor_save_buff:GetTexture() return "item_aeon_disk" end
function modifier_editor_save_buff:DeclareFunctions()
	return 
    {
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
	}
end

function modifier_editor_save_buff:GetAbsoluteNoDamagePhysical()
	return 1
end

function modifier_editor_save_buff:GetAbsoluteNoDamageMagical()
	return 1
end

function modifier_editor_save_buff:GetAbsoluteNoDamagePure()
	return 1
end

function modifier_editor_save_buff:GetModifierStatusResistanceStacking()
	return 100
end

function modifier_editor_save_buff:GetModifierTotalDamageOutgoing_Percentage()
	return -100
end

function modifier_editor_save_buff:GetStatusEffectName()
	return "particles/status_fx/status_effect_combo_breaker.vpcf"
end

function modifier_editor_save_buff:StatusEffectPriority()
	return 10
end

function modifier_editor_save_buff:OnCreated(keys)
	if IsClient() then return end
	self.buff_pfx = ParticleManager:CreateParticle("particles/items4_fx/combo_breaker_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(self.buff_pfx, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	self:AddParticle(self.buff_pfx, false, false, 255, true, false)
end

function modifier_editor_save_buff:OnDestroy()
	if self.buff_pfx then 
        ParticleManager:ReleaseParticleIndex(self.buff_pfx) 
    end
end