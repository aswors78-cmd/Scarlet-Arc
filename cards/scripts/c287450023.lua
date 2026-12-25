
-- Triple Archetype Search
-- Gensokyo: 0xfb8
-- Culprit: 0xf7c
-- Incident: 0xdb7

local s,id = GetID()

s.listed_series = {0xfb8,0xf7c,0xdb7}

-- Gensokyo Monster Filter
function s.gensokyofilter(c)
    return c:IsSetCard(0xfb8)
        and c:IsMonster()
        and c:IsAbleToHand()
end

-- Culprit Monster Filter
function s.culpritfilter(c)
    return c:IsSetCard(0xf7c)
        and c:IsMonster()
        and c:IsAbleToHand()
end

-- Incident Card Filter
function s.incidentfilter(c)
    return c:IsSetCard(0xdb7)
        and c:IsAbleToHand()
end

-- Discard Cost
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(
            Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil
        )
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
    local g = Duel.SelectMatchingCard(
        tp,Card.IsDiscardable,tp,
        LOCATION_HAND,0,1,1,nil
    )

    Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD)
end

-- Activation Target
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk == 0 then return true end

    Duel.SetOperationInfo(
        0,CATEGORY_TOHAND,nil,3,tp,LOCATION_DECK
    )
end

-- Search Operation
function s.operation(e,tp,eg,ep,ev,re,r,rp)

    -- Search 1 Gensokyo Monster
    if Duel.IsExistingMatchingCard(
        s.gensokyofilter,tp,LOCATION_DECK,0,1,nil
    ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

        local g1 = Duel.SelectMatchingCard(
            tp,s.gensokyofilter,tp,
            LOCATION_DECK,0,1,1,nil
        )

        if #g1 > 0 then
            Duel.SendtoHand(g1,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g1)
        end
    end

    -- Search 1 Culprit Monster
    if Duel.IsExistingMatchingCard(
        s.culpritfilter,tp,LOCATION_DECK,0,1,nil
    ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

        local g2 = Duel.SelectMatchingCard(
            tp,s.culpritfilter,tp,
            LOCATION_DECK,0,1,1,nil
        )

        if #g2 > 0 then
            Duel.SendtoHand(g2,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g2)
        end
    end

    -- Search 1 Incident Card
    if Duel.IsExistingMatchingCard(
        s.incidentfilter,tp,LOCATION_DECK,0,1,nil
    ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

        local g3 = Duel.SelectMatchingCard(
            tp,s.incidentfilter,tp,
            LOCATION_DECK,0,1,1,nil
        )

        if #g3 > 0 then
            Duel.SendtoHand(g3,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g3)
        end
    end
end

function s.initial_effect(c)
    local e1 = Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    e1:SetCountLimit(1,id)
    c:RegisterEffect(e1)
end
