
-- Marisa's old wand
-- Card ID: 201000053
local s,id=GetID()

function s.scfilter(c)
    return c:IsRace(RACE_SPELLCASTER)
end

function s.deckfilter(c)
    return c:IsRace(RACE_SPELLCASTER) and c:IsAbleToHand()
end

function s.handfilter(c,e,tp)
    return c:IsRace(RACE_SPELLCASTER)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Effect 1: Search 1 Spellcaster from Deck
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(
            s.deckfilter,tp,LOCATION_DECK,0,1,nil
        )
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        s.deckfilter,tp,LOCATION_DECK,0,nil
    )
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=g:Select(tp,1,1,nil)
        Duel.SendtoHand(sg,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,sg)
    end
end

-- Effect 2: Main Phase condition
function s.maincon(e,tp,eg,ep,ev,re,r,rp)
    local ph=Duel.GetCurrentPhase()
    return Duel.GetTurnPlayer()==tp
        and (ph==PHASE_MAIN1 or ph==PHASE_MAIN2)
end

-- Tribute this card as cost
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return e:GetHandler():IsReleasable()
    end
    Duel.Release(e:GetHandler(),REASON_COST)
end

-- Check if a Spellcaster can be summoned
function s.summontg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(
                s.handfilter,tp,LOCATION_HAND,0,1,nil,e,tp
            )
    end
    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND
    )
end

-- Return condition: Only during the summoning player's End Phase
function s.returncon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==e:GetLabel()
end

-- Return summoned monster to hand
function s.returnop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsLocation(LOCATION_MZONE) and c:IsAbleToHand() then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end

-- Special Summon and register return effect
function s.summonop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        s.handfilter,tp,LOCATION_HAND,0,nil,e,tp
    )
    if #g==0 then return end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sg=g:Select(tp,1,1,nil)
    local tc=sg:GetFirst()

    if Duel.SpecialSummon(
        tc,0,tp,tp,false,false,POS_FACEUP
    )>0 then
        -- Return the summoned monster during the summoning player's End Phase.
        local e1=Effect.CreateEffect(tc)
        e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
        e1:SetCode(EVENT_PHASE+PHASE_END)
        e1:SetRange(LOCATION_MZONE)
        e1:SetCondition(s.returncon)
        e1:SetOperation(s.returnop)
        e1:SetLabel(tp)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e1,true)
    end
end

function s.initial_effect(c)

    -- Effect 1: On Normal Summon, add 1 Spellcaster from Deck to hand
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- Effect 2: Tribute this card to Special Summon a Spellcaster
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCondition(s.maincon)
    e2:SetCost(s.cost)
    e2:SetTarget(s.summontg)
    e2:SetOperation(s.summonop)
    c:RegisterEffect(e2)

end
