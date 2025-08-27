modifier_spore_player_logic = class({})
function modifier_spore_player_logic:IsHidden() return true end
function modifier_spore_player_logic:IsPurgable() return false end
function modifier_spore_player_logic:RemoveOnDeath() return false end
function modifier_spore_player_logic:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.model_changed = false
end

function modifier_spore_player_logic:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_MODEL_CHANGED,
        MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_spore_player_logic:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker == self.parent and self:GetParent():IsRangedAttacker() then
        params.target:EmitSound("Hero_Nevermore.ProjectileImpact")
    end
end

function modifier_spore_player_logic:GetAttackSound()
    if self:GetParent():IsRangedAttacker() then
        return "Hero_Nevermore.Attack"
    else
        return "Hero_Marci.Attack"
    end
end

function modifier_spore_player_logic:OnModelChanged(params)
    if not IsServer() then return end
    if self.parent:GetModelName() == "models/body_empty.vmdl" then
        if self.model_changed then
            self:UnHideItems()
            self.model_changed = false
        end
    else
        if not self.model_changed then
            self.model_changed = true
            self:HideItems()
        end
    end
end

function modifier_spore_player_logic:HideItems(no_hide)
    if not IsServer() then return end
    for _, item in pairs(self.parent.hero_items) do
        if item and not item:IsNull() then
            if not no_hide then
                item:AddEffects(EF_NODRAW)
                item:AddNoDraw()
            end
            item:SetParent(nil, "")
        end
    end
end

function modifier_spore_player_logic:UnHideItems(no_hide)
    if not IsServer() then return end
    for _, item in pairs(self.parent.hero_items) do
        if item and not item:IsNull() then
            local hero = self.parent
            local parent = item.merge_parent
            local attachment = self.parent:ScriptLookupAttachment(parent)
            local origin = self.parent:GetAttachmentOrigin(attachment)
            local forward = self.parent:GetAttachmentForward(attachment)
            local angles = self.parent:GetAttachmentAngles(attachment)
            local offset = Vector(0, 0, 0) * 1 * hero:GetModelScale()
            local current_model = item:GetModelName()
            angles = QAngle(angles.x, angles.y, angles.z)
            local item_full_info = HeroEditor.ITEM_INFOMARTION_FULL[current_model]
            -- Изменение расположения Custom
            if item_full_info then
                if item_full_info["origin_between"] and item_full_info["origin_between"][parent] then
                    offset = Vector(tonumber(item_full_info["origin_between"][parent].x), tonumber(item_full_info["origin_between"][parent].y), tonumber(item_full_info["origin_between"][parent].z)) * 1 * hero:GetModelScale()
                end
                if item_full_info["rotate_between"] and item_full_info["rotate_between"][parent] then
                    local custom_rotate_data = item_full_info["rotate_between"][parent]
                    angles = RotateOrientation(angles, RotationDelta(QAngle(custom_rotate_data.x, custom_rotate_data.y, custom_rotate_data.z), QAngle(0,0,0)))
                end
            end
            origin = origin + RotatePosition(Vector(0,0,0), angles, offset)
            --item:SetForwardVector(forward)
            item:SetAbsOrigin(origin)
            item:SetAngles(angles.x, angles.y, angles.z)
            item:SetParent(hero, parent)
            if not no_hide then
                item:RemoveEffects(EF_NODRAW)
                item:RemoveNoDraw()
            end
        end
    end
end