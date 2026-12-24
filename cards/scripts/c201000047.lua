-- Fate's Arrangements
-- Card ID: 201000047
local s,id=GetID()
s.listed_series={0xdb7}
function s.handfilter(c) return c:IsAbleToDeck() end
function s.incidentfilter(c) return c:IsSetCard(0xdb7) end
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW+CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_HAND,0,1,nil)
            and Duel.IsPlayerCanDraw(tp,1)
    end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.handfilter,tp,LOCATION_HAND,0,nil)
    if #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local sg=g:Select(tp,1,math.min(3,#g),nil)
    local ct=Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
    if ct<=0 then return end
    Duel.ShuffleDeck(tp)
    local old=Duel.GetFieldGroup(tp,LOCATION_HAND,0):Clone()
    local drawn=Duel.Draw(tp,ct,REASON_EFFECT)
    local newg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
    newg:Sub(old)
    local incident_count=newg:FilterCount(s.incidentfilter,nil)
    if incident_count>0 then Duel.Damage(1-tp,incident_count*500,REASON_EFFECT) end
end
