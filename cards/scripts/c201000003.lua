
-- Cirno, The Ice Fairy
-- Card ID: 201000003
-- Gensokyo: 0xfb8

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s, id = GetID()
local COUNTER_ICE = 0x101

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {}
}

--------------------------------------------------
-- ICE COUNTER SYSTEM
--------------------------------------------------

function s.apply_ice(c, amount)
    if IceCounter and IceCounter.Add then
        return IceCounter.Add(c, amount or 1)
    end
    return false
end

function s.ice_atk(e, c)
    return -100 * c:GetCounter(COUNTER_ICE)
end

function s.ice_poscon(e)
    return e:GetHandler():GetCounter(COUNTER_ICE) > 0
end

--------------------------------------------------
-- EFFECT 1: PERFECT FREEZE
-- On Normal or Special Summon:
-- Target 1 face-up opponent's monster.
-- Place 1 Ice Counter on it.
--------------------------------------------------

function s.freeze_filter(c)
    return c:IsFaceup() and c:IsMonster()
end

function s.freeze_tg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then
        return chkc:IsControler(1 - tp)
            and chkc:IsLocation(LOCATION_MZONE)
            and s.freeze_filter(chkc)
    end

    if chk == 0 then
        return Duel.IsExistingTarget(
            s.freeze_filter,
            tp,
            0,
            LOCATION_MZONE,
            1,
            nil
        )
    end

    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_FACEUP)
    Duel.SelectTarget(
        tp,
        s.freeze_filter,
        tp,
        0,
        LOCATION_MZONE,
        1,
        1,
        nil
    )
end

function s.freeze_op(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()

    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
        s.apply_ice(tc, 1)
    end
end

--------------------------------------------------
-- EFFECT 2: FREEZING COMBAT
-- When Cirno attacks an opponent's monster,
-- or an opponent's monster attacks Cirno:
-- Place 1 Ice Counter on that opponent's monster.
-- Mandatory. No once-per-turn restriction.
--------------------------------------------------

function s.combat_con(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local at = Duel.GetAttacker()
    local tg = Duel.GetAttackTarget()

    if not at or not tg then return false end

    return (at == c and tg:IsControler(1 - tp)
            and tg:IsLocation(LOCATION_MZONE))
        or (tg == c and at:IsControler(1 - tp)
            and at:IsLocation(LOCATION_MZONE))
end

function s.combat_op(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local at = Duel.GetAttacker()
    local tg = Duel.GetAttackTarget()
    local tc = nil

    if not at or not tg then return end

    if at == c then
        tc = tg
    elseif tg == c then
        tc = at
    end

    if tc and tc:IsFaceup() and tc:IsControler(1 - tp) then
        s.apply_ice(tc, 1)
    end
end

--------------------------------------------------
-- EFFECT 3: ABSOLUTE ZERO
-- Once per turn, when the opponent activates
-- a monster effect on the field of a monster
-- with an Ice Counter:
-- Remove 1 Ice Counter and negate that activation.
--------------------------------------------------

function s.neg_con(e, tp, eg, ep, ev, re, r, rp)
    if rp == tp or not re:IsActiveType(TYPE_MONSTER) then
        return false
    end

    local rc = re:GetHandler()

    return rc
        and rc:IsLocation(LOCATION_MZONE)
        and rc:IsFaceup()
        and rc:GetCounter(COUNTER_ICE) > 0
end

function s.neg_cost(e, tp, eg, ep, ev, re, r, rp, chk)
    local rc = re:GetHandler()

    if chk == 0 then
        return rc and rc:GetCounter(COUNTER_ICE) > 0
    end

    rc:RemoveCounter(tp, COUNTER_ICE, 1, REASON_COST)
end

function s.neg_op(e, tp, eg, ep, ev, re, r, rp)
    Duel.NegateActivation(ev)
end

--------------------------------------------------
-- EFFECT 4: ICE BARRIER
-- Once per turn, when Cirno would be destroyed
-- by battle or card effect:
-- Gain 1 Ice Counter instead.
-- If she reaches 3 counters, destroy her.
--------------------------------------------------

function s.barrier_tg(e, tp, eg, ep, ev, re, r, rp, chk)
    local c = e:GetHandler()

    if chk == 0 then
        return c:IsFaceup()
            and c:GetFlagEffect(id + 200) == 0
            and not c:IsReason(REASON_REPLACE)
            and (c:IsReason(REASON_BATTLE)
                or c:IsReason(REASON_EFFECT))
    end

    return true
end

function s.barrier_op(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()

    -- Mark Ice Barrier as used this turn.
    c:RegisterFlagEffect(
        id + 200,
        RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END,
        0,
        1
    )

    -- Gain 1 Ice Counter.
    s.apply_ice(c, 1)

    -- Three or more Ice Counters destroys Cirno.
    if c:GetCounter(COUNTER_ICE) >= 3 then
        Duel.Destroy(c, REASON_EFFECT)
    end
end

--------------------------------------------------
-- INITIAL EFFECT
--------------------------------------------------

function s.initial_effect(c)
    Randomizer.BuildReal(c, s, id)

    -- Cirno can hold Ice Counters.
    c:EnableCounterPermit(COUNTER_ICE)

    -- Perfect Freeze: Normal Summon.
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_COUNTER)
    e1:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY + EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.freeze_tg)
    e1:SetOperation(s.freeze_op)
    c:RegisterEffect(e1)

    -- Perfect Freeze: Special Summon.
    local e2 = e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)

    -- Freezing Combat.
    local e3 = Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_ATTACK_ANNOUNCE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCondition(s.combat_con)
    e3:SetOperation(s.combat_op)
    c:RegisterEffect(e3)

    -- Absolute Zero.
    local e4 = Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id, 1))
    e4:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_QUICK_O)
    e4:SetCode(EVENT_CHAINING)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(1, id)
    e4:SetCondition(s.neg_con)
    e4:SetCost(s.neg_cost)
    e4:SetOperation(s.neg_op)
    c:RegisterEffect(e4)

    -- Ice Barrier.
    local e5 = Effect.CreateEffect(c)
    e5:SetType(EFFECT_TYPE_CONTINUOUS + EFFECT_TYPE_SINGLE)
    e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e5:SetCode(EFFECT_DESTROY_REPLACE)
    e5:SetRange(LOCATION_MZONE)
    e5:SetTarget(s.barrier_tg)
    e5:SetOperation(s.barrier_op)
    c:RegisterEffect(e5)
end
