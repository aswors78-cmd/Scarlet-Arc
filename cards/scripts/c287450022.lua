
-- Gensokyo Field Spell
-- Gensokyo SetCode: 0xfb8
-- Excluded Card: 287450006

local s,id = GetID()

s.listed_series = {0xfb8}
s.listed_names = {287450006}

-- Gensokyo Monster Filter
function s.gyfilter(c)
    return c:IsSetCard(0xfb8)
        and c:IsMonster()
        and c:IsAbleToHand()
end

-- ATK/DEF Boost Filter
function s.boostfilter(e,c)
    return c:IsFaceup()
        and c:IsSetCard(0xfb8)
end

-- Banish Filter
function s.rmfilter(c)
    return c:IsFaceup()
        and c:IsSetCard(0xfb8)
        and c:IsMonster()
        and not c:IsCode(287450006)
end

-- Recovery Target
function s.recoverytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_GRAVE)
            and chkc:IsControler(tp)
            and s.gyfilter(chkc)
    end

    if chk == 0 then
        return Duel.IsExistingTarget(
            s.gyfilter,tp,LOCATION_GRAVE,0,1,nil
        )
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    Duel.SelectTarget(
        tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil
    )

    Duel.SetOperationInfo(
        0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE
    )
end

-- Recovery Operation
function s.recoveryop(e,tp,eg,ep,ev,re,r,rp)
    local tc = Duel.GetFirstTarget()

    if tc and tc:IsRelateToEffect(e) then
        Duel.SendtoHand(tc,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,Group.FromCards(tc))
    end
end

-- Destruction/Banish Trigger Condition
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsContains(e:GetHandler())
        and e:GetHandler():IsPreviousLocation(LOCATION_FZONE)
end

-- Final Incident Operation
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    local g = Duel.GetMatchingGroup(
        s.rmfilter,tp,
        LOCATION_MZONE,LOCATION_MZONE,nil
    )

    if #g > 0 then
        Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
    end
end

function s.initial_effect(c)

    -- Activate Field Spell
    local e0 = Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- Effect 1: Gensokyo monsters gain 700 ATK/DEF
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetRange(LOCATION_FZONE)
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(s.boostfilter)
    e1:SetValue(700)
    c:RegisterEffect(e1)

    local e1b = Effect.CreateEffect(c)
    e1b:SetType(EFFECT_TYPE_FIELD)
    e1b:SetCode(EFFECT_UPDATE_DEFENSE)
    e1b:SetRange(LOCATION_FZONE)
    e1b:SetTargetRange(LOCATION_MZONE,0)
    e1b:SetTarget(s.boostfilter)
    e1b:SetValue(700)
    c:RegisterEffect(e1b)

    -- Effect 2: Once per turn, recover a Gensokyo Monster
    -- Manually activated during Main Phase 1 or Main Phase 2
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_FZONE)
    e2:SetCountLimit(1,id)
    e2:SetTarget(s.recoverytg)
    e2:SetOperation(s.recoveryop)
    c:RegisterEffect(e2)

    -- Effect 3: When destroyed, banish Gensokyo monsters
    local e3 = Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_REMOVE)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_DESTROYED)
    e3:SetRange(LOCATION_GRAVE)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCondition(s.rmcon)
    e3:SetOperation(s.rmop)
    c:RegisterEffect(e3)

    -- Effect 3: When banished, banish Gensokyo monsters
    local e4 = Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetCategory(CATEGORY_REMOVE)
    e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e4:SetCode(EVENT_REMOVE)
    e4:SetRange(LOCATION_REMOVED)
    e4:SetProperty(EFFECT_FLAG_DELAY)
    e4:SetCondition(s.rmcon)
    e4:SetOperation(s.rmop)
    c:RegisterEffect(e4)

end
