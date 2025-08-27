modifier_editor_hidden = class({})
function modifier_editor_hidden:IsHidden() return true end
function modifier_editor_hidden:IsPurgable() return false end
function modifier_editor_hidden:CheckState()
    return
    {
        [MODIFIER_STATE_INVISIBLE] = true,
    }
end