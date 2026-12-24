
-- Ice Age
-- Card ID: 201000009
-- Gensokyo Set: 0xfb8
-- Ice Counter: 0x101

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

local COUNTER_ICE = 0x101
local SET_GENSOKYO = 0xfb8

s.rand = {
    slot = "s_spell",
    frame = "",
    effects = {}
}

-- Find Gensokyo card in Deck
function s.thfilter(c)
    return c:IsSetCard(SET_GENSOKYO)
        and c:IsAbleToHand()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return true
    end

    Duel.SetOperationInfo(
        0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK
    )
    Duel.SetOperationInfo(
        0,CATEGORY_COUNTER,nil,0,LOCATION_MZONE,COUNTER_ICE
    )
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    -- Place 1 Ice Counter on every face-up monster
    local g=Duel.GetMatchingGroup(
        Card.IsFaceup,tp,
        LOCATION_MZONE,LOCATION_MZONE,nil
    )

    for tc in aux.Next(g) do
        if IceCounter and IceCounter.Add then
            IceCounter.Add(tc,1)
        end
    end

    -- Add 1 Gensokyo card from Deck to hand
    if Duel.IsExistingMatchingCard(
        s.thfilter,tp,LOCATION_DECK,0,1,nil
    ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

        local sg=Duel.SelectMatchingCard(
            tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil
        )

        if #sg>0 then
            Duel.SendtoHand(sg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,sg)
        end
    end
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_COUNTER)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
