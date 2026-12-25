
-- Field Spell: Monster Balance
-- Automatic Standby Phase Effect

local s,id=GetID()

function s.initial_effect(c)
    -- Activate
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e1)

    -- Standby Phase: Monster Balance
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
    e2:SetRange(LOCATION_FZONE)
    e2:SetOperation(s.standbyop)
    e2:SetCountLimit(1)
    c:RegisterEffect(e2)
end

function s.standbyop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()

    if not c:IsFaceup() or not c:IsRelateToEffect(e) then
        return
    end

    -- Count monsters on both sides
    local mycount=Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)
    local oppcount=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)

    -- You control fewer monsters:
    -- Randomly banish 1 opponent's monster
    if mycount<oppcount then
        local g=Duel.GetMatchingGroup(
            Card.IsMonster,tp,0,LOCATION_MZONE,nil
        )
        if #g>0 then
            local sg=g:RandomSelect(tp,1)
            Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
        end

    -- Opponent controls fewer monsters:
    -- Randomly banish 1 of your monsters
    elseif mycount>oppcount then
        local g=Duel.GetMatchingGroup(
            Card.IsMonster,tp,LOCATION_MZONE,0,nil
        )
        if #g>0 then
            local sg=g:RandomSelect(tp,1)
            Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
        end

    -- Equal monster counts:
    -- Banish this Field Spell and draw 2 cards
    else
        if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)>0 then
            Duel.Draw(tp,2,REASON_EFFECT)
        end
    end
end
