
-- Touhou: Darkness Fusion
-- Card ID: 287450032
-- Fusion Materials:
-- 287450010 - Youkai of Darkness, Rumia
-- 287450030 - Koakuma / Unnamed Little Devil

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {}
}

-- Revival target filter
function s.revfilter(c,code,pos,e,tp)
    return c:IsCode(code)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false,pos)
end

-- Effect 1: Destroy all other monsters when Fusion Summoned
function s.destroycon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsSummonLocation(LOCATION_EXTRA)
end

function s.destroyop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=Duel.GetMatchingGroup(
        Card.IsMonster,
        tp,
        LOCATION_MZONE,
        LOCATION_MZONE,
        c
    )
    if #g>0 then
        Duel.Destroy(g,REASON_EFFECT)
    end
end

-- Effect 2: Take 2000 damage during your own End Phase
function s.damagecon(e,tp,eg,ep,ev,re,r,rp)
    return tp==Duel.GetTurnPlayer()
end

function s.damageop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Damage(tp,2000,REASON_EFFECT)
end

-- Effect 3: Special Summon Rumia and Koakuma from the GY
function s.revcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsPreviousLocation(LOCATION_ONFIELD)
        and c:IsLocation(LOCATION_GRAVE)
end

function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and (
                Duel.IsExistingMatchingCard(
                    s.revfilter,tp,LOCATION_GRAVE,0,1,nil,
                    287450010,POS_FACEUP_ATTACK,e,tp
                )
                or
                Duel.IsExistingMatchingCard(
                    s.revfilter,tp,LOCATION_GRAVE,0,1,nil,
                    287450030,POS_FACEUP_DEFENSE,e,tp
                )
            )
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE)
end

function s.revop(e,tp,eg,ep,ev,re,r,rp)
    local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
    if ft<=0 then return end

    local c=e:GetHandler()

    -- Summon Rumia in Attack Position
    if ft>0 then
        local g1=Duel.GetMatchingGroup(
            s.revfilter,tp,LOCATION_GRAVE,0,nil,
            287450010,POS_FACEUP_ATTACK,e,tp
        )
        if #g1>0 then
            local tc=g1:GetFirst()
            Duel.SpecialSummonStep(
                tc,0,tp,tp,false,false,POS_FACEUP_ATTACK
            )
            ft=ft-1
        end
    end

    -- Summon Koakuma in Defense Position
    if ft>0 then
        local g2=Duel.GetMatchingGroup(
            s.revfilter,tp,LOCATION_GRAVE,0,nil,
            287450030,POS_FACEUP_DEFENSE,e,tp
        )
        if #g2>0 then
            local tc=g2:GetFirst()
            Duel.SpecialSummonStep(
                tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE
            )
        end
    end

    Duel.SpecialSummonComplete()
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    -- Fusion Summon procedure
    -- Rumia (287450010) + Koakuma (287450030)
    Fusion.AddProcMix(c,true,false,287450010,287450030)
    c:EnableReviveLimit()

    -- Effect 1: Destroy all other monsters when Special Summoned
    -- from the Extra Deck
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCondition(s.destroycon)
    e1:SetOperation(s.destroyop)
    c:RegisterEffect(e1)

    -- Effect 2: Take 2000 damage during your own End Phase
local e2=Effect.CreateEffect(c)
e2:SetDescription(aux.Stringid(id,1))
e2:SetCategory(CATEGORY_DAMAGE)
e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
e2:SetCode(EVENT_PHASE+PHASE_END)
e2:SetRange(LOCATION_MZONE)
e2:SetCountLimit(1,id+1)
e2:SetCondition(s.damagecon)
e2:SetOperation(s.damageop)
c:RegisterEffect(e2)

    -- Effect 3: When sent from the field to the GY,
    -- Special Summon Rumia and Koakuma
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_TO_GRAVE)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCondition(s.revcon)
    e3:SetTarget(s.revtg)
    e3:SetOperation(s.revop)
    c:RegisterEffect(e3)
end
