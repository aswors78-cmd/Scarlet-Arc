
-- New Card
-- Card ID: 287450030
-- Incident SetCode: 0xdb7

local s,id=GetID()

function s.initial_effect(c)
    -- Effect 1: On Normal Summon, add 1 Incident
    -- card and 1 Spell Card from Deck to hand.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.searchtg)
    e1:SetOperation(s.searchop)
    c:RegisterEffect(e1)

    -- Also activates when Special Summoned.
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e1b)

    -- Effect 2: If destroyed by battle and sent to GY,
    -- send top 3 cards of Deck to GY, then add 1 Spell
    -- Card from GY to hand.
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_BATTLE_DESTROYED)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.battlecon)
    e2:SetTarget(s.battletg)
    e2:SetOperation(s.battleop)
    c:RegisterEffect(e2)
end

-- Effect 1 filters

function s.incidentfilter(c)
    return c:IsSetCard(0xdb7) and c:IsAbleToHand()
end

function s.spellfilter(c)
    return c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end


function s.searchtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(
            s.incidentfilter,tp,LOCATION_DECK,0,1,nil
        )
        or Duel.IsExistingMatchingCard(
            s.spellfilter,tp,LOCATION_DECK,0,1,nil
        )
    end
end

function s.searchop(e,tp,eg,ep,ev,re,r,rp)
    -- Search 1 Incident card if available.
    local g=Duel.GetMatchingGroup(
        s.incidentfilter,tp,LOCATION_DECK,0,nil
    )
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=g:Select(tp,1,1,nil)
        Duel.SendtoHand(sg,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,sg)
    end

    -- Search 1 Spell Card if available.
    local sg2=Duel.GetMatchingGroup(
        s.spellfilter,tp,LOCATION_DECK,0,nil
    )
    if #sg2>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg3=sg2:Select(tp,1,1,nil)
        Duel.SendtoHand(sg3,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,sg3)
    end
end

-- Effect 2 filters

function s.battlecon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsLocation(LOCATION_GRAVE)
end

function s.battletg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,3,tp,LOCATION_DECK)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end

function s.battleop(e,tp,eg,ep,ev,re,r,rp)
    -- Send up to 3 cards from the top of your Deck to GY.
    local decktop=Duel.GetDecktopGroup(tp,3)
    if #decktop>0 then
        Duel.SendtoGrave(decktop,REASON_EFFECT)
    end

    -- After milling, add 1 Spell Card from your GY to hand.
    local g=Duel.GetMatchingGroup(
        s.spellfilter,tp,LOCATION_GRAVE,0,nil
    )
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=g:Select(tp,1,1,nil)
        Duel.SendtoHand(sg,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,sg)
    end
end
