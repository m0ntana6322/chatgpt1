modifier_unselectable_custom = class({})

function modifier_unselectable_custom:CheckState()
    return
    {
        [MODIFIER_STATE_UNSELECTABLE] = true,
    }
end