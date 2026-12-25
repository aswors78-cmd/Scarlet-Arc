
-- Reimu Hakurai, Shrine Maiden of Gensokyo
-- Card ID: 287450001
-- Archetype: Gensokyo (0xfb8)

local s, id = GetID()
local GENOSKYO_CODE = 0xfb8

function s.initial_effect(c)

    -- EFFECT 1:
    -- You can activate this effect when Normal or
    -- Special Summoned.
    -- Banish 1 opponent's card, then banish this card.
    -- Once per turn across all copies.

    local e1 = Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET + EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetCountLimit(1, id)
    e1:SetTarget(s.banish_target)
    e1:SetOperation(s.banish_operation)
    c:RegisterEffect(e1)

    local e2 = e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)

    -- EFFECT 2:
    -- If this card is banished:
    -- Special Summon 1 Gensokyo monster from your hand.

    local e3 = Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_F)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCode(EVENT_REMOVE)
    e3:SetRange(LOCATION_REMOVED)
    e3:SetCondition(s.remove_condition)
    e3:SetTarget(s.summon_target)
    e3:SetOperation(s.summon_operation)
    c:RegisterEffect(e3)

end

-- Opponent card filter
function s.banish_filter(c)
    return c:IsAbleToRemove()
end

-- Select opponent's card
function s.banish_target(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then
        return chkc:IsControler(1-tp)
            and chkc:IsLocation(LOCATION_ONFIELD)
            and s.banish_filter(chkc)
    end

    if chk == 0 then
        return Duel.IsExistingTarget(
            s.banish_filter,
            tp, 0, LOCATION_ONFIELD, 1, nil
        )
    end

    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_REMOVE)

    Duel.SelectTarget(
        tp, s.banish_filter,
        tp, 0, LOCATION_ONFIELD, 1, 1, nil
    )

    Duel.SetOperationInfo(
        0, CATEGORY_REMOVE, nil, 1, 1-tp, LOCATION_ONFIELD
    )
end

-- Banish opponent's card, then Reimu
function s.banish_operation(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()

    if tc and tc:IsRelateToEffect(e)
        and tc:IsAbleToRemove() then
        Duel.Remove(tc, POS_FACEUP, REASON_EFFECT)
    end

    local c = e:GetHandler()

    if c:IsRelateToEffect(e) then
        Duel.Remove(c, POS_FACEUP, REASON_EFFECT)
    end
end

-- Check if Reimu is banished
function s.remove_condition(e, tp, eg, ep, ev, re, r, rp)
    return e:GetHandler():IsLocation(LOCATION_REMOVED)
end

-- Gensokyo monster filter
function s.gensokyo_filter(c, e, tp)
    return c:IsSetCard(GENOSKYO_CODE)
        and c:IsMonster()
        and c:IsCanBeSpecialSummoned(
            e, 0, tp, false, false, POS_FACEUP_ATTACK
        )
end

-- Check for Gensokyo monster in hand
function s.summon_target(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and Duel.IsExistingMatchingCard(
                s.gensokyo_filter,
                tp, LOCATION_HAND, 0, 1, nil, e, tp
            )
    end

    Duel.SetOperationInfo(
        0, CATEGORY_SPECIAL_SUMMON,
        nil, 1, tp, LOCATION_HAND
    )
end

-- Special Summon Gensokyo monster
function s.summon_operation(e, tp, eg, ep, ev, re, r, rp)
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then
        return
    end

    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)

    local g = Duel.SelectMatchingCard(
        tp, s.gensokyo_filter,
        tp, LOCATION_HAND, 0, 1, 1,
        nil, e, tp
    )

    if #g > 0 then
        Duel.SpecialSummon(
            g, 0, tp, tp,
            false, false, POS_FACEUP_ATTACK
        )
    end
end
