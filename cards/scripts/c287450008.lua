
-- Ice Fusion Monster
-- Card ID: 287450008
-- Fusion Materials: Cirno (287450003) + Daiyousei (287450004)
-- Gensokyo: 0xfb8
-- Ice Counter: 0x101

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

local COUNTER_ICE = 0x101
local SET_GENSOKYO = 0xfb8
local ICE_LOCK_FLAG = id+100

s.rand = {
    slot = "m_fusion",
    frame = "",
    effects = {}
}

-- Face-up opponent monster filter
function s.icefilter(c)
    return c:IsFaceup() and c:IsLocation(LOCATION_MZONE)
end

-- Face-up Gensokyo monster filter
function s.gensokyofilter(c)
    return c:IsFaceup()
        and c:IsType(TYPE_MONSTER)
        and c:IsSetCard(SET_GENSOKYO)
end

-- All Ice Counter placement uses the shared standardized implementation.
function s.apply_ice(c)
    if IceCounter and IceCounter.Add then
        return IceCounter.Add(c, 1)
    end
    return false
end

-- Effect 1: Frozen Arrival
-- When Special Summoned, target 1 face-up opponent monster
-- and place 1 Ice Counter on it.
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsControler(1-tp)
            and s.icefilter(chkc)
    end

    if chk==0 then
        return Duel.IsExistingTarget(
            s.icefilter,tp,0,LOCATION_MZONE,1,nil
        )
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    Duel.SelectTarget(
        tp,s.icefilter,tp,0,LOCATION_MZONE,1,1,nil
    )

    Duel.SetOperationInfo(
        0,CATEGORY_COUNTER,nil,1,1-tp,COUNTER_ICE
    )
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()

    if tc and tc:IsRelateToEffect(e)
        and tc:IsFaceup()
        and tc:IsLocation(LOCATION_MZONE) then
        s.apply_ice(tc)
    end
end

-- Effect 2: Gensokyo's Winter
-- Gains 100 ATK for each face-up Gensokyo monster
-- on both players' fields.
function s.atkval(e,c)
    local tp=c:GetControler()

    local count=Duel.GetMatchingGroupCount(
        s.gensokyofilter,tp,
        LOCATION_MZONE,LOCATION_MZONE,nil
    )

    return count*100
end

-- Effect 3: Piercing Frost
-- Piercing damage when attacking an opponent monster
-- with at least 1 Ice Counter.
function s.piercon(e)
    local c=e:GetHandler()
    local bc=c:GetBattleTarget()

    return bc
        and bc:IsControler(1-c:GetControler())
        and bc:GetCounter(COUNTER_ICE)>0
end

-- Effect 4: Absolute Freeze
-- Opponent monsters with 2 or more Ice Counters
-- cannot attack.
function s.atktg(e,c)
    return c:IsFaceup()
        and c:GetCounter(COUNTER_ICE)>=2
end

-- Effect 5: Eternal Winter
-- Automatic effect at the start of your Draw Phase.
function s.wintercon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==tp
        and Duel.IsExistingMatchingCard(
            s.icefilter,tp,0,LOCATION_MZONE,1,nil
        )
end

function s.winterop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        s.icefilter,tp,0,LOCATION_MZONE,nil
    )

    if #g==0 then return end

    -- Randomly select one opponent monster.
    local sg=g:RandomSelect(tp,1)
    local tc=sg:GetFirst()

    if tc then
        s.apply_ice(tc)
    end
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    -- Fusion Summon: Cirno + Daiyousei
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,true,false,287450003,287450004)

    -- Effect 1: Frozen Arrival
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_COUNTER)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- Effect 2: Gensokyo's Winter
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetValue(s.atkval)
    c:RegisterEffect(e2)

    -- Effect 3: Piercing Frost
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_PIERCE)
    e3:SetCondition(s.piercon)
    c:RegisterEffect(e3)

    -- Effect 4: Absolute Freeze
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetCode(EFFECT_CANNOT_ATTACK)
    e4:SetRange(LOCATION_MZONE)
    e4:SetTargetRange(0,LOCATION_MZONE)
    e4:SetTarget(s.atktg)
    c:RegisterEffect(e4)

    -- Effect 5: Eternal Winter
-- Automatic, no activation prompt and no chain.

local e5=Effect.CreateEffect(c)
e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
e5:SetCode(EVENT_PHASE+PHASE_DRAW)
e5:SetRange(LOCATION_MZONE)
e5:SetCountLimit(1)
e5:SetCondition(s.wintercon)
e5:SetOperation(s.winterop)
c:RegisterEffect(e5)
end
