
-- Gensokyo's Strongest Fairy
-- Card ID: 287450056

local s,id=GetID()
local COUNTER_ICE = 0x101

function s.handfilter(c,e,tp)
    return c:IsLevelBelow(3)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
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

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        s.handfilter,tp,LOCATION_HAND,0,nil,e,tp
    )

    if #g==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
        return
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)

    local sg=g:Select(tp,1,1,nil)
    local tc=sg:GetFirst()

    if not tc then return end

    -- Special Summon the selected monster first
    local summoned=Duel.SpecialSummon(
        tc,0,tp,tp,false,false,POS_FACEUP_ATTACK
    )

    -- After successful Special Summon, give that monster 1 Ice Counter
    if summoned>0 and tc:IsFaceup()
        and tc:IsLocation(LOCATION_MZONE) then

        tc:EnableCounterPermit(COUNTER_ICE)
        tc:AddCounter(COUNTER_ICE,1)
    end
end

function s.initial_effect(c)
    -- Special Summon effect: Normal Summon
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetRange(LOCATION_MZONE)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- Special Summon effect: Special Summon
    local e2=e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)
end
