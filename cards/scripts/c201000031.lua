
-- Scarlet Field Spell
-- Card ID: 201000031
-- Scarlet SetCode: 0xfd1

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {}
}

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    -- Field Spell activation
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- Effect 1: Grant piercing to your Scarlet monsters.
    local pierce=Effect.CreateEffect(c)
    pierce:SetType(EFFECT_TYPE_SINGLE)
    pierce:SetCode(EFFECT_PIERCE)

    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
    e1:SetRange(LOCATION_FZONE)
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(s.piercetg)
    e1:SetLabelObject(pierce)
    c:RegisterEffect(e1)

    -- Effect 2: When you Normal Summon a Scarlet monster,
    -- Special Summon 1 Scarlet monster from your GY.
    -- Also works on Special Summon.
    -- Mandatory automatic trigger, once per turn.
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetRange(LOCATION_FZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id)
    e2:SetCondition(s.sscon)
    e2:SetTarget(s.sstg)
    e2:SetOperation(s.ssop)
    c:RegisterEffect(e2)

    local e2b=e2:Clone()
    e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2b)

    -- Effect 3: When your Scarlet monster is destroyed
    -- by battle and sent to the GY, revive that monster
    -- in Attack Position.
    -- Mandatory automatic trigger, once per turn.
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_BATTLE_DESTROYED)
    e3:SetRange(LOCATION_FZONE)
    e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
    e3:SetCountLimit(1,id+1)
    e3:SetCondition(s.revcon)
    e3:SetTarget(s.revtg)
    e3:SetOperation(s.revop)
    c:RegisterEffect(e3)
end

-- Effect 1: Piercing

function s.piercetg(e,c)
    return c:IsFaceup() and c:IsSetCard(0xfd1)
end

-- Effect 2: GY Special Summon

function s.scarletfilter(c)
    return c:IsFaceup() and c:IsSetCard(0xfd1)
end

function s.ssfilter(c,e,tp)
    return c:IsSetCard(0xfd1)
        and c:IsCanBeSpecialSummoned(
            e,0,tp,false,false,POS_FACEUP_ATTACK
        )
end

function s.sscon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(s.scarletfilter,1,nil)
end

function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(
                s.ssfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp
            )
    end

    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE
    )
end

function s.ssop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
        return
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)

    local g=Duel.SelectMatchingCard(
        tp,s.ssfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp
    )

    if #g>0 then
        Duel.SpecialSummon(
            g,0,tp,tp,false,false,POS_FACEUP_ATTACK
        )
    end
end

-- Effect 3: Battle Revival

function s.revfilter(c,e,tp)
    return c:IsSetCard(0xfd1)
        and c:IsPreviousControler(tp)
        and c:IsLocation(LOCATION_GRAVE)
        and c:IsCanBeSpecialSummoned(
            e,0,tp,false,false,POS_FACEUP_ATTACK
        )
end

function s.revcon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(s.revfilter,1,nil,e,tp)
end

function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and eg:IsExists(s.revfilter,1,nil,e,tp)
    end

    local g=eg:Filter(s.revfilter,nil,e,tp)

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local tc=g:Select(tp,1,1,nil):GetFirst()

    Duel.SetTargetCard(tc)

    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,tc,1,tp,LOCATION_GRAVE
    )
end

function s.revop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()

    if not tc then return end

    if tc:IsRelateToEffect(e)
        and tc:IsLocation(LOCATION_GRAVE)
        and tc:IsSetCard(0xfd1)
        and tc:IsPreviousControler(tp)
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then

        Duel.SpecialSummon(
            tc,0,tp,tp,false,false,POS_FACEUP_ATTACK
        )
    end
end
