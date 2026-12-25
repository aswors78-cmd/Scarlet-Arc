
-- Touhou: Brand New World
-- Card ID: 287450006
-- Fusion Materials:
-- 287450001 - Reimu Hakurei
-- 287450002 - Marisa Kirisame
-- Incident set code: 0xdb7

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {}
}

-- Incident card filter
function s.incfilter(c)
    return c:IsSetCard(0xdb7)
        and c:IsDestructable()
end

-- Automatically destroy 1 Incident card on summon
function s.incoperation(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        s.incfilter,
        tp,
        LOCATION_ONFIELD,
        LOCATION_ONFIELD,
        nil
    )
    if #g>0 then
        local tc=g:GetFirst()
        Duel.Destroy(tc,REASON_EFFECT)
    end
end

-- Effect 1: Banish opponent's card
function s.banishfilter(c)
    return c:IsAbleToRemove()
end

function s.banishtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsControler(1-tp)
            and chkc:IsLocation(LOCATION_ONFIELD)
            and s.banishfilter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(
            s.banishfilter,
            tp,
            0,
            LOCATION_ONFIELD,
            1,
            nil
        )
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    Duel.SelectTarget(
        tp,
        s.banishfilter,
        tp,
        0,
        LOCATION_ONFIELD,
        1,
        1,
        nil
    )
end

function s.banishop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
    end
end

-- Effect 2: Gain Spell Counters
function s.spellcountercon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if re:IsHasType(EFFECT_TYPE_ACTIVATE)
        and re:IsActiveType(TYPE_SPELL)
        and c:GetCounter(COUNTER_SPELL)<3 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- Effect 3: Spend 3 Spell Counters
function s.blastcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=3
    end
    c:RemoveCounter(tp,COUNTER_SPELL,3,REASON_COST)
end

function s.blastop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup() and c:IsRelateToEffect(e) then
        local atk=c:GetAttack()
        if atk>0 then
            Duel.Damage(1-tp,atk,REASON_EFFECT)
        end
    end
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    -- Fusion Summon procedure:
    -- Reimu (287450001) + Marisa (287450002)
    -- Exact materials; no Fusion substitutes.
    Fusion.AddProcMix(c,true,false,287450001,287450002)
    c:EnableReviveLimit()

    -- Allow Spell Counters, maximum 3
    c:EnableCounterPermit(COUNTER_SPELL)
    c:SetCounterLimit(COUNTER_SPELL,3)

    -- Incident Suppression: Normal Summon
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetOperation(s.incoperation)
    c:RegisterEffect(e1)

    -- Incident Suppression: Special Summon
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e1b)

    -- Effect 1: Once per turn, banish 1 opponent card
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id)
    e2:SetTarget(s.banishtg)
    e2:SetOperation(s.banishop)
    c:RegisterEffect(e2)

    -- Effect 2: Spell Counter generation
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EVENT_CHAINING)
    e3:SetRange(LOCATION_MZONE)
    e3:SetOperation(s.spellcountercon)
    c:RegisterEffect(e3)

    -- Effect 3: Deal damage equal to current ATK
    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetCategory(CATEGORY_DAMAGE)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCost(s.blastcost)
    e4:SetOperation(s.blastop)
    c:RegisterEffect(e4)
end
