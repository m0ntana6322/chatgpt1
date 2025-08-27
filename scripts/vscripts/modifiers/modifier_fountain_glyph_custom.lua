modifier_fountain_glyph_custom = class({})
function modifier_fountain_glyph_custom:IsPurgable() return false end
function modifier_fountain_glyph_custom:IsPurgeException() return false end
function modifier_fountain_glyph_custom:IsHidden() return true end

function modifier_fountain_glyph_custom:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle( "particles/items_fx/glyph.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( particle, 1, Vector( self:GetParent():GetModelRadius(), 0, 0 ) )
    self:AddParticle( particle, false, false, -1, false, false )
end

function modifier_fountain_glyph_custom:DeclareFunctions()
	return
	{
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL
	}
end

function modifier_fountain_glyph_custom:GetAbsoluteNoDamagePure()
    return 1
end

function modifier_fountain_glyph_custom:GetAbsoluteNoDamagePhysical()
    return 1
end

function modifier_fountain_glyph_custom:GetAbsoluteNoDamageMagical()
    return 1
end