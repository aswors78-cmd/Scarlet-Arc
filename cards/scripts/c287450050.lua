-- After the incident
-- Card ID: 287450050
local s,id=GetID()
s.listed_series={0xdb7}
function s.incidentfilter(c) return c:IsSetCard(0xdb7) end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsExistingMatchingCard(s.incidentfilter,tp,LOCATION_GRAVE,0,1,nil)
        and not Duel.IsExistingMatchingCard(s.incidentfilter,tp,LOCATION_MZONE+LOCATION_SZONE,LOCATION_MZONE+LOCATION_SZONE,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return s.condition(e,tp,eg,ep,ev,re,r,rp) and Duel.IsPlayerCanDraw(tp,2) end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_GRAVE,0,nil)
    if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
    Duel.ShuffleDeck(tp)
    Duel.Draw(tp,2,REASON_EFFECT)
end
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCondition(s.condition)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
