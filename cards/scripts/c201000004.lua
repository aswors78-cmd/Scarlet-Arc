
-- Daiyousei, Gentle Fairy
-- Card ID: 201000004
-- Gensokyo: 0xfb8

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s, id = GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {}
}

--------------------------------------------------
-- EFFECT 1: FAIRY ARRIVAL
-- Special Summon herself when you Normal Summon
-- a Gensokyo monster.
-- Once per turn across all copies.
--------------------------------------------------

function s.spfilter(c)
    return c:IsSetCard(0xfb8)
end

function s.spcon(e, tp, eg, ep, ev, re, r, rp)
    return ep == tp and eg:IsExists(s.spfilter, 1, nil)
end

function s.spop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    if not c:IsRelateToEffect(e) then return end

    if Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false) then
        Duel.SpecialSummon(c, 0, tp, tp, false, false, POS_FACEUP)
    end
end

--------------------------------------------------
-- EFFECT 2: FAIRY BLESSING
-- All Gensokyo monsters on both fields gain
-- 700 ATK and DEF while Daiyousei is face-up.
--------------------------------------------------

function s.bufffilter(e, c)
    return c:IsSetCard(0xfb8)
end

--------------------------------------------------
-- EFFECT 3: GENTLE FAREWELL
-- If sent to the GY by battle, her previous
-- controller gains 500 LP.
--------------------------------------------------

function s.lpcon(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    return c:IsReason(REASON_BATTLE)
end

function s.lpop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local p = c:GetPreviousControler()
    Duel.Recover(p, 500, REASON_EFFECT)
end

--------------------------------------------------
-- INITIAL EFFECT
--------------------------------------------------

function s.initial_effect(c)
    Randomizer.BuildReal(c, s, id)

    -- Fairy Arrival
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.spcon)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- Fairy Blessing: +700 ATK
    local e2 = Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(LOCATION_MZONE, LOCATION_MZONE)
    e2:SetTarget(s.bufffilter)
    e2:SetValue(700)
    c:RegisterEffect(e2)

    -- Fairy Blessing: +700 DEF
    local e3 = Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetCode(EFFECT_UPDATE_DEFENSE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetTargetRange(LOCATION_MZONE, LOCATION_MZONE)
    e3:SetTarget(s.bufffilter)
    e3:SetValue(700)
    c:RegisterEffect(e3)

    -- Gentle Farewell
    local e4 = Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id, 1))
    e4:SetCategory(CATEGORY_RECOVER)
    e4:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_F)
    e4:SetCode(EVENT_TO_GRAVE)
    e4:SetCondition(s.lpcon)
    e4:SetOperation(s.lpop)
    c:RegisterEffect(e4)
end
