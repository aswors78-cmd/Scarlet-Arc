
-- Incident Destruction
-- Incident SetCode: 0xdb7
-- Effect: Destroy 1 face-up Incident card
-- (except this card), then draw 3 cards.

local s,id = GetID()

s.listed_series = {0xdb7}

function s.filter(c,e)
    return c:IsFaceup()
        and c:IsSetCard(0xdb7)
        and c:IsDestructable()
        and c~=e:GetHandler()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE+LOCATION_SZONE)
            and s.filter(chkc,e)
    end

    if chk == 0 then
        return Duel.IsExistingTarget(
            s.filter,tp,
            LOCATION_MZONE+LOCATION_SZONE,
            LOCATION_MZONE+LOCATION_SZONE,
            1,nil,e
        )
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    Duel.SelectTarget(
        tp,s.filter,tp,
        LOCATION_MZONE+LOCATION_SZONE,
        LOCATION_MZONE+LOCATION_SZONE,
        1,1,nil,e
    )

    Duel.SetOperationInfo(
        0,CATEGORY_DESTROY,nil,1,PLAYER_ALL,0
    )
    Duel.SetOperationInfo(
        0,CATEGORY_DRAW,nil,0,tp,3
    )
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local tc = Duel.GetFirstTarget()

    if tc and tc:IsRelateToEffect(e) then
        if Duel.Destroy(tc,REASON_EFFECT)>0 then
            Duel.Draw(tp,3,REASON_EFFECT)
        end
    end
end

function s.initial_effect(c)
    -- Destroy 1 face-up Incident card,
    -- except this card, then draw 3.
    local e1 = Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
