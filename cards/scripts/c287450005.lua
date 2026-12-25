
-- Gensokyo Fusion Gate
-- Card ID: 287450005
-- Gensokyo: 0xfb8
-- Excluded card: 287450006

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "s_field",
    frame = "",
    effects = {
        {
            conds = {},
            costs = {},
            acts = {
                {k = "fusion_gate"}
            },
            limits = {},
            others = {}
        }
    }
}

-- Gensokyo destruction filter
function s.destroyfilter(c)
    return c:IsFaceup()
        and c:IsSetCard(0xfb8)
        and not c:IsCode(287450006)
        and c:IsDestructable()
end

-- Destroy eligible Gensokyo monsters on both fields
function s.destroyop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        s.destroyfilter,
        tp,
        LOCATION_MZONE,
        LOCATION_MZONE,
        nil
    )
    if #g>0 then
        Duel.Destroy(g,REASON_EFFECT)
    end
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    -- Mandatory destruction trigger
    -- This is NOT a manually activated effect.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_DESTROYED)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetOperation(s.destroyop)
    c:RegisterEffect(e1)
end
