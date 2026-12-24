
-- Scarlet Reinforcement
-- Scarlet SetCode: 0xfd1
-- Normal Spell

local s,id = GetID()

s.listed_series = {0xfd1}

-- Scarlet Search Filter
function s.thfilter(c)
    return c:IsSetCard(0xfd1)
        and c:IsAbleToHand()
        and not c:IsCode(201000012)
end

-- Scarlet Special Summon Filter
function s.spfilter(c,e,tp)
    return c:IsSetCard(0xfd1)
        and c:IsMonster()
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
        and not c:IsCode(201000012)
end

-- Activation Target
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk == 0 then return true end

    Duel.SetOperationInfo(
        0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK
    )
    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND
    )
end

-- Activation Operation
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    -- Search 1 Scarlet card from Deck
    if Duel.IsExistingMatchingCard(
        s.thfilter,tp,LOCATION_DECK,0,1,nil
    ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

        local g1 = Duel.SelectMatchingCard(
            tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil
        )

        if #g1 > 0 then
            Duel.SendtoHand(g1,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g1)
        end
    end

    -- Special Summon 1 Scarlet Monster from hand
    if Duel.IsExistingMatchingCard(
        s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp
    ) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)

        local g2 = Duel.SelectMatchingCard(
            tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp
        )

        if #g2 > 0 then
            Duel.SpecialSummon(
                g2,0,tp,tp,false,false,POS_FACEUP
            )
        end
    end
end

function s.initial_effect(c)
    local e1 = Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
