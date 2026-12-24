
-- Incident Dimension
-- Card ID: 201000007
-- Incident: 0xdb7
-- Duo: 0xaa7

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "s_spell",
    frame = "",
    effects = {}
}

-- Check for a face-up Incident card
function s.incfilter(c)
    return c:IsFaceup() and c:IsSetCard(0xdb7)
end

-- Check for a Duo monster in the Extra Deck
function s.duofilter(c,e,tp)
    return c:IsSetCard(0xaa7)
        and c:IsType(TYPE_FUSION)
        and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(
            s.incfilter,tp,
            LOCATION_ONFIELD,0,1,nil
        )
        and Duel.GetLocationCountFromEx(tp)>0
        and Duel.IsExistingMatchingCard(
            s.duofilter,tp,
            LOCATION_EXTRA,0,1,nil,e,tp
        )
    end

    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA
    )
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    if not Duel.IsExistingMatchingCard(
        s.incfilter,tp,
        LOCATION_ONFIELD,0,1,nil
    ) then return end

    if Duel.GetLocationCountFromEx(tp)<=0 then return end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)

    local g=Duel.SelectMatchingCard(
        tp,
        s.duofilter,
        tp,
        LOCATION_EXTRA,0,
        1,1,nil,e,tp
    )

    local tc=g:GetFirst()
    if tc then
        Duel.SpecialSummon(
            tc,0,tp,tp,true,true,POS_FACEUP
        )
    end
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)
end
