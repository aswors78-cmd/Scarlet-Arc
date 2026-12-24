
-- Daiyousei's favorite sunflower
-- Card ID: 201000039
local s,id=GetID()

function s.initial_effect(c)
    -- Equip to any face-up monster on either field
    aux.AddEquipProcedure(c)

    -- Equipped monster gains 200 ATK
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_EQUIP)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(200)
    c:RegisterEffect(e1)

    -- Equipped monster gains 200 DEF
    local e2=e1:Clone()
    e2:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e2)

    -- All monsters you control gain 200 ATK
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD
        +EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EVENT_ADJUST)
    e3:SetRange(LOCATION_SZONE)
    e3:SetOperation(s.boostop)
    c:RegisterEffect(e3)

    -- All monsters you control gain 200 DEF
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetCode(EFFECT_UPDATE_DEFENSE)
    e4:SetRange(LOCATION_SZONE)
    e4:SetTargetRange(LOCATION_MZONE,0)
    e4:SetValue(200)
    c:RegisterEffect(e4)

    local e5=Effect.CreateEffect(c)
    e5:SetType(EFFECT_TYPE_FIELD)
    e5:SetCode(EFFECT_UPDATE_ATTACK)
    e5:SetRange(LOCATION_SZONE)
    e5:SetTargetRange(LOCATION_MZONE,0)
    e5:SetValue(200)
    c:RegisterEffect(e5)
end

function s.boostop(e,tp,eg,ep,ev,re,r,rp)
    -- No additional operation required.
end
