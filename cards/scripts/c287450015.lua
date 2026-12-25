-- Gain 200 ATK for each face-up copy of this card on the field
local s,id=GetID()

function s.initial_effect(c)
    -- ATK Gain
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(s.atkval)
    c:RegisterEffect(e1)
end

function s.atkval(e,c)
    local tp=c:GetControler()
    return Duel.GetMatchingGroupCount(
        function(tc)
            return tc:IsFaceup() and tc:GetCode()==c:GetCode()
        end,
        tp+0,LOCATION_MZONE,LOCATION_MZONE,nil
    )*200
end