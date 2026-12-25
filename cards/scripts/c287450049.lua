-- Welcome to gensokyo
-- Card ID: 287450049
local s,id=GetID()
s.listed_series={0xfb8}
function s.filter(c,e,tp)
    return c:IsSetCard(0xfb8) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.returncon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==e:GetLabel()
end
function s.returnop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsLocation(LOCATION_MZONE) then Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
function s.registerreturn(tc,tp)
    local e1=Effect.CreateEffect(tc)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_PHASE+PHASE_END)
    e1:SetRange(LOCATION_MZONE)
    e1:SetLabel(tp)
    e1:SetCondition(s.returncon)
    e1:SetOperation(s.returnop)
    e1:SetReset(RESET_EVENT+RESETS_STANDARD)
    tc:RegisterEffect(e1,true)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
            and Duel.GetMatchingGroupCount(s.filter,tp,LOCATION_DECK,0,nil,e,tp)>=2
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil,e,tp)
    if #g<2 or Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sg=g:Select(tp,2,2,nil)
    local ct=Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
    if ct>0 then
        local rg=Duel.GetOperatedGroup()
        for tc in aux.Next(rg) do s.registerreturn(tc,tp) end
    end
end
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
