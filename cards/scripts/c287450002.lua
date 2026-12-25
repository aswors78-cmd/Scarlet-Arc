-- Marisa Kirisame, Some Ordinary Magician
if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {
        {
            conds = {},
            costs = {},
            acts = {
                {k = "royal_magical_library_counters"}
            },
            limits = {},
            others = {}
        }
    }
}

function s.initial_effect(card)
    Randomizer.BuildReal(card,s,id)

    -- Allow up to 3 Spell Counters
    card:EnableCounterPermit(COUNTER_SPELL)
    card:SetCounterLimit(COUNTER_SPELL,3)

    -- Gain 100 ATK for each Spell Counter
    local e1=Effect.CreateEffect(card)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(s.atkval)
    card:RegisterEffect(e1)

    -- Gain 1 Spell Counter when Normal Summoned
    local e2=Effect.CreateEffect(card)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetCondition(s.countercon)
    e2:SetOperation(s.counterop)
    card:RegisterEffect(e2)

    -- Gain 1 Spell Counter when Special Summoned
    local e3=e2:Clone()
    e3:SetCode(EVENT_SPSUMMON_SUCCESS)
    card:RegisterEffect(e3)

    -- Spend 3 Spell Counters to inflict damage
    local e4=Effect.CreateEffect(card)
    e4:SetDescription(aux.Stringid(id,0))
    e4:SetCategory(CATEGORY_DAMAGE)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCost(s.damagecost)
    e4:SetTarget(s.damagetarget)
    e4:SetOperation(s.damageoperation)
    card:RegisterEffect(e4)
end

-- ATK increases by 100 per Spell Counter
function s.atkval(e,c)
    return c:GetCounter(COUNTER_SPELL)*100
end

-- Check whether Marisa can gain another counter
function s.countercon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():GetCounter(COUNTER_SPELL)<3
end

-- Add 1 Spell Counter
function s.counterop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup() and c:GetCounter(COUNTER_SPELL)<3 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- Pay 3 Spell Counters and save current ATK before payment
function s.damagecost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=3
    end

    -- Save ATK before removing Spell Counters
    e:SetLabel(c:GetAttack())

    c:RemoveCounter(tp,COUNTER_SPELL,3,REASON_COST)
end

function s.damagetarget(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

-- Inflict damage equal to the saved ATK
function s.damageoperation(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end

    Duel.Damage(1-tp,e:GetLabel(),REASON_EFFECT)
end