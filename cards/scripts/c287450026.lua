-- Voile, The Magic Library
-- Card ID: 287450026
-- Field Spell

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {}
}

function s.initial_effect(card)
    Randomizer.BuildReal(card,s,id)

    -- Allow normal activation from hand as a Field Spell
    local e0=Effect.CreateEffect(card)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    card:RegisterEffect(e0)

    -- Allow up to 5 Spell Counters
    card:EnableCounterPermit(COUNTER_SPELL)
    card:SetCounterLimit(COUNTER_SPELL,5)

    -- Gain 1 Spell Counter whenever either player activates a Spell Card
    local e1=Effect.CreateEffect(card)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e1:SetCode(EVENT_CHAINING)
    e1:SetRange(LOCATION_FZONE)
    e1:SetCondition(s.countercon)
    e1:SetOperation(s.counterop)
    card:RegisterEffect(e1)

    -- Effect 1: Remove 3 counters to draw 1 card
    -- Once per turn
    local e2=Effect.CreateEffect(card)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_DRAW)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_FZONE)
    e2:SetCountLimit(1)
    e2:SetCost(s.drawcost)
    e2:SetTarget(s.drawtarget)
    e2:SetOperation(s.drawoperation)
    card:RegisterEffect(e2)

    -- Effect 2: Remove 4 counters to recover a Spell Card
    -- Once per turn
    local e3=Effect.CreateEffect(card)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_TOHAND)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_FZONE)
    e3:SetCountLimit(1)
    e3:SetCost(s.recovercost)
    e3:SetTarget(s.recovertarget)
    e3:SetOperation(s.recoveroperation)
    card:RegisterEffect(e3)

    -- Effect 3: Remove 5 counters, banish this card,
    -- then inflict 500 damage per Spell Card in your GY
    local e4=Effect.CreateEffect(card)
    e4:SetDescription(aux.Stringid(id,2))
    e4:SetCategory(CATEGORY_DAMAGE)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_FZONE)
    e4:SetCost(s.finalcost)
    e4:SetTarget(s.finaltarget)
    e4:SetOperation(s.finaloperation)
    card:RegisterEffect(e4)
end

-- Counter generation
function s.countercon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsFaceup()
        and re:IsHasType(EFFECT_TYPE_ACTIVATE)
        and re:IsActiveType(TYPE_SPELL)
        and c:GetCounter(COUNTER_SPELL)<5
end

function s.counterop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup() and c:GetCounter(COUNTER_SPELL)<5 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- Effect 1: Draw 1 card
function s.drawcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=3
    end
    c:RemoveCounter(tp,COUNTER_SPELL,3,REASON_COST)
end

function s.drawtarget(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanDraw(tp,1)
    end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.drawoperation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Draw(tp,1,REASON_EFFECT)
end

-- Effect 2: Recover 1 Spell Card from GY
function s.spellfilter(c)
    return c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end

function s.recovercost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=4
    end
    c:RemoveCounter(tp,COUNTER_SPELL,4,REASON_COST)
end

function s.recovertarget(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingTarget(
            s.spellfilter,tp,LOCATION_GRAVE,0,1,nil
        )
    end

    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectTarget(
        tp,s.spellfilter,tp,LOCATION_GRAVE,0,1,1,nil
    )
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end

function s.recoveroperation(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
            Duel.ConfirmCards(1-tp,tc)
        end
    end
end

-- Effect 3: Banish Voile as cost
function s.finalcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()

    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=5
            and c:IsAbleToRemoveAsCost()
    end

    c:RemoveCounter(tp,COUNTER_SPELL,5,REASON_COST)
    Duel.Remove(c,POS_FACEUP,REASON_COST)
end

function s.finaltarget(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

function s.finaloperation(e,tp,eg,ep,ev,re,r,rp)
    local ct=Duel.GetMatchingGroupCount(
        s.spellfilter,tp,LOCATION_GRAVE,0,nil
    )
    local damage=ct*500

    if damage>0 then
        Duel.Damage(1-tp,damage,REASON_EFFECT)
    end
end