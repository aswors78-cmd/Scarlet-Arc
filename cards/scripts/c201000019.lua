
-- Incident and Scarlet Search
-- Card ID: 201000019
-- Incident SetCode: 0xdb7
-- Scarlet SetCode: 0xfd1
-- Excludes this card from both searches.

local s,id = GetID()

s.listed_series = {0xdb7,0xfd1}

-- Incident Search Filter
function s.incfilter(c)
    return c:IsSetCard(0xdb7)
        and c:IsAbleToHand()
        and not c:IsCode(201000019)
end

-- Scarlet Search Filter
function s.scafilter(c)
    return c:IsSetCard(0xfd1)
        and c:IsAbleToHand()
        and not c:IsCode(201000019)
end

function s.initial_effect(c)
    local e1 = Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

-- Activation Requirements
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(
            s.incfilter,tp,LOCATION_DECK,0,1,nil
        )
        and Duel.IsExistingMatchingCard(
            s.scafilter,tp,LOCATION_DECK,0,1,nil
        )
    end

    Duel.SetOperationInfo(
        0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK
    )
end

-- Search Operation
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    -- Add 1 Incident card
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g1 = Duel.SelectMatchingCard(
        tp,s.incfilter,tp,LOCATION_DECK,0,1,1,nil
    )

    if #g1 > 0 then
        Duel.SendtoHand(g1,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g1)
    end

    -- Add 1 Scarlet card
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g2 = Duel.SelectMatchingCard(
        tp,s.scafilter,tp,LOCATION_DECK,0,1,1,nil
    )

    if #g2 > 0 then
        Duel.SendtoHand(g2,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g2)
    end
end
