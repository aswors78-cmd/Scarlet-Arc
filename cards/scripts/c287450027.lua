-- The Girl of Knowledge and Shade, Patchouli Knowledge
-- Card ID: 287450027
-- Level 4 / DARK / Spellcaster
-- ATK 1600 / DEF 1000
--
-- Card text:
-- If this card is Normal or Special Summoned: Place 1 Spell Counter on it.
-- Each time a Spell Card is activated: Place 1 Spell Counter on this card (max. 7).
-- Once per turn: You can remove 1 Spell Counter from this card; inflict 500 damage.
-- Once per turn: You can remove 1 Spell Counter from this card; gain 500 LP.
-- You can remove 7 Spell Counters from this card; inflict 2500 damage,
-- and gain 2500 LP.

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

    -- Spell Counter support; maximum of 7 counters.
    c:EnableCounterPermit(COUNTER_SPELL)
    c:SetCounterLimit(COUNTER_SPELL,7)

    -- Gain 1 Spell Counter when Normal Summoned.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetOperation(s.addcounterop)
    c:RegisterEffect(e1)

    -- Gain 1 Spell Counter when Special Summoned.
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e1b)

    -- Gain 1 Spell Counter each time a Spell Card is activated.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCondition(s.spellcountercon)
    e2:SetOperation(s.spellcounterop)
    c:RegisterEffect(e2)

    -- Remove 1 Spell Counter to inflict 500 damage (once per turn).
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,0))
    e3:SetCategory(CATEGORY_DAMAGE)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id)
    e3:SetCost(s.onecountercost)
    e3:SetTarget(s.damagetg)
    e3:SetOperation(s.damageop)
    c:RegisterEffect(e3)

    -- Remove 1 Spell Counter to gain 500 LP (once per turn).
    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetCategory(CATEGORY_RECOVER)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(1,id+1)
    e4:SetCost(s.onecountercost)
    e4:SetTarget(s.recovertg)
    e4:SetOperation(s.recoverop)
    c:RegisterEffect(e4)

    -- Remove 7 Spell Counters to inflict 2500 damage and gain 2500 LP.
    local e5=Effect.CreateEffect(c)
    e5:SetDescription(aux.Stringid(id,2))
    e5:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
    e5:SetType(EFFECT_TYPE_IGNITION)
    e5:SetRange(LOCATION_MZONE)
    e5:SetCost(s.sevencountercost)
    e5:SetTarget(s.finaltg)
    e5:SetOperation(s.finalop)
    c:RegisterEffect(e5)
end

-- Add a Spell Counter after a successful Normal or Special Summon.
function s.addcounterop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup() and c:GetCounter(COUNTER_SPELL)<7 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- Only Spell Card activations count; Trap activations do not.
function s.spellcountercon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsFaceup()
        and c:IsLocation(LOCATION_MZONE)
        and c:GetCounter(COUNTER_SPELL)<7
        and re
        and re:IsHasType(EFFECT_TYPE_ACTIVATE)
        and re:IsActiveType(TYPE_SPELL)
end

function s.spellcounterop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup()
        and c:IsLocation(LOCATION_MZONE)
        and c:GetCounter(COUNTER_SPELL)<7 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- Shared cost for the two effects that spend 1 Spell Counter.
function s.onecountercost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsCanRemoveCounter(tp,COUNTER_SPELL,1,REASON_COST)
    end
    c:RemoveCounter(tp,COUNTER_SPELL,1,REASON_COST)
end

function s.damagetg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end

function s.damageop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Damage(1-tp,500,REASON_EFFECT)
end

function s.recovertg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,500)
end

function s.recoverop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Recover(tp,500,REASON_EFFECT)
end

-- Cost for the final effect: remove exactly 7 Spell Counters.
function s.sevencountercost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsCanRemoveCounter(tp,COUNTER_SPELL,7,REASON_COST)
    end
    c:RemoveCounter(tp,COUNTER_SPELL,7,REASON_COST)
end

function s.finaltg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,2500)
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,2500)
end

function s.finalop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Damage(1-tp,2500,REASON_EFFECT)
    Duel.Recover(tp,2500,REASON_EFFECT)
end
