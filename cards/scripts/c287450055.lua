-- Crowd of Fairies
-- Card ID: 287450055
local s,id=GetID()
function s.fairyfilter(c) return c:IsFaceup() and c:IsRace(RACE_FAIRY) end
function s.deckfilter(c,e,tp) return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.leaveop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.fairyfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
    if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local sg=Duel.GetMatchingGroup(s.deckfilter,tp,LOCATION_DECK,0,nil,e,tp)
    if #sg==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local tg=sg:Select(tp,1,1,nil)
    Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP_ATTACK)
end
function s.initial_effect(c)
    -- All face-up Fairy monsters you control gain 500 ATK/DEF.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetRange(LOCATION_MZONE)
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(s.fairyfilter)
    e1:SetValue(500)
    c:RegisterEffect(e1)
    local e2=e1:Clone()
    e2:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e2)
    -- When this card leaves the field, destroy all Fairies on both fields,
    -- then Special Summon a Level 4 or lower monster from your Deck.
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_LEAVE_FIELD)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetOperation(s.leaveop)
    c:RegisterEffect(e3)
end
