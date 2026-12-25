
-- Magical Bonds, Marisa & Patchouli
-- Card ID: 287450029
-- Fusion Materials: Marisa Kirisame (287450002)
--                  + Patchouli Knowledge (287450027)
-- Gensokyo: 0xfb8
-- Maximum Spell Counters: 7

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

local COUNTER_SPELL=COUNTER_SPELL
local SET_GENSOKYO=0xfb8

s.rand = {
    slot = "m_fusion",
    frame = "",
    effects = {}
}

function s.initial_effect(card)
    Randomizer.BuildReal(card,s,id)

    -- Fusion Summon: Marisa + Patchouli
    -- Fusion Substitute can replace either material.
    Fusion.AddProcMix(card,true,false,287450002,287450027)

    -- Spell Counter permission and limit
    card:EnableCounterPermit(COUNTER_SPELL)
    card:SetCounterLimit(COUNTER_SPELL,7)

    -- Effect 1: When Normal or Special Summoned,
-- gain 1 Spell Counter and draw 2 cards.
-- Once per Duel.
local e1=Effect.CreateEffect(card)
e1:SetDescription(aux.Stringid(id,0))
e1:SetCategory(CATEGORY_DRAW)
e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
e1:SetCode(EVENT_SUMMON_SUCCESS)
e1:SetProperty(EFFECT_FLAG_DELAY)
e1:SetCountLimit(1,id+4,EFFECT_COUNT_CODE_DUEL)
e1:SetTarget(s.drawtg)
e1:SetOperation(s.drawop)
card:RegisterEffect(e1)

local e1b=e1:Clone()
e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
card:RegisterEffect(e1b)

    -- Effect 2: Whenever either player activates
    -- a Spell or Trap Card, gain 1 Spell Counter.
    local e2=Effect.CreateEffect(card)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCondition(s.countercon)
    e2:SetOperation(s.counterop)
    card:RegisterEffect(e2)

    -- Effect 3: Gain 100 ATK for each Spell Counter.
    local e3=Effect.CreateEffect(card)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetValue(s.atkval)
    card:RegisterEffect(e3)

    -- Effect 4: Remove 3 Spell Counters;
    -- draw 5 cards. Once per Duel.
    local e4=Effect.CreateEffect(card)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetCategory(CATEGORY_DRAW)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(1,id+1,EFFECT_COUNT_CODE_DUEL)
    e4:SetCost(s.draw5cost)
    e4:SetTarget(s.draw5tg)
    e4:SetOperation(s.draw5op)
    card:RegisterEffect(e4)

    -- Effect 5: Remove 5 Spell Counters;
    -- inflict 2500 damage and recover 2500 LP.
    -- Once per Duel.
    local e5=Effect.CreateEffect(card)
    e5:SetDescription(aux.Stringid(id,2))
    e5:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
    e5:SetType(EFFECT_TYPE_IGNITION)
    e5:SetRange(LOCATION_MZONE)
    e5:SetCountLimit(1,id+2,EFFECT_COUNT_CODE_DUEL)
    e5:SetCost(s.damagecost)
    e5:SetTarget(s.damagetg)
    e5:SetOperation(s.damageop)
    card:RegisterEffect(e5)

    -- Effect 6: Remove 7 Spell Counters;
    -- send the top 10 cards of your Deck to the GY,
    -- count both players' GYs, and inflict 100 damage
    -- per card. Then return only Gensokyo monsters
    -- sent to the GY by this effect to the Deck.
    local e6=Effect.CreateEffect(card)
    e6:SetDescription(aux.Stringid(id,3))
    e6:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE+CATEGORY_TODECK)
    e6:SetType(EFFECT_TYPE_IGNITION)
    e6:SetRange(LOCATION_MZONE)
    e6:SetCountLimit(1,id+3,EFFECT_COUNT_CODE_DUEL)
    e6:SetCost(s.finalcost)
    e6:SetTarget(s.finaltg)
    e6:SetOperation(s.finalop)
    card:RegisterEffect(e6)
end

-- Effect 1 functions

function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanDraw(tp,2)
    end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end

function s.drawop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup() and c:GetCounter(COUNTER_SPELL)<7 then
        c:AddCounter(COUNTER_SPELL,1)
    end
    if Duel.IsPlayerCanDraw(tp,2) then
        Duel.Draw(tp,2,REASON_EFFECT)
    end
end

-- Effect 2 functions

function s.countercon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsFaceup()
        and c:IsLocation(LOCATION_MZONE)
        and c:GetCounter(COUNTER_SPELL)<7
        and re
        and re:IsHasType(EFFECT_TYPE_ACTIVATE)
        and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end

function s.counterop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsFaceup()
        and c:IsLocation(LOCATION_MZONE)
        and c:GetCounter(COUNTER_SPELL)<7 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- Effect 3 function

function s.atkval(e,c)
    return c:GetCounter(COUNTER_SPELL)*100
end

-- Effect 4 functions

function s.draw5cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsCanRemoveCounter(tp,COUNTER_SPELL,3,REASON_COST)
    end
    c:RemoveCounter(tp,COUNTER_SPELL,3,REASON_COST)
end

function s.draw5tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanDraw(tp,5)
    end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,5)
end

function s.draw5op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.IsPlayerCanDraw(tp,5) then
        Duel.Draw(tp,5,REASON_EFFECT)
    end
end

-- Effect 5 functions

function s.damagecost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsCanRemoveCounter(tp,COUNTER_SPELL,5,REASON_COST)
    end
    c:RemoveCounter(tp,COUNTER_SPELL,5,REASON_COST)
end

function s.damagetg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return true
    end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,2500)
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,2500)
end

function s.damageop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLP(1-tp)>0 then
        Duel.Damage(1-tp,2500,REASON_EFFECT)
    end
    if Duel.GetLP(tp)>0 then
        Duel.Recover(tp,2500,REASON_EFFECT)
    end
end

-- Effect 6 functions

function s.finalcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsCanRemoveCounter(tp,COUNTER_SPELL,7,REASON_COST)
    end
    c:RemoveCounter(tp,COUNTER_SPELL,7,REASON_COST)
end

function s.finaltg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return true
    end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,10,tp,LOCATION_DECK)
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

function s.finalop(e,tp,eg,ep,ev,re,r,rp)
    -- Step 1: Send the top 10 cards of your Deck to the GY.
    local decktop=Duel.GetDecktopGroup(tp,10)
    if #decktop==0 then return end

    Duel.SendtoGrave(decktop,REASON_EFFECT)

    -- Record exactly which cards were sent by this effect.
    local sent=Duel.GetOperatedGroup()

    -- Step 2: Count all cards in both players' GYs.
    local gycount=Duel.GetFieldGroupCount(
        0,
        LOCATION_GRAVE,
        LOCATION_GRAVE
    )

    -- Step 3: Inflict 100 damage for each card in both GYs.
    local damage=gycount*100
    if damage>0 and Duel.GetLP(1-tp)>0 then
        Duel.Damage(1-tp,damage,REASON_EFFECT)
    end

    -- Step 4: Return only Gensokyo monsters sent
    -- to the GY by this effect to your Deck.
    local returngroup=sent:Filter(
        function(c)
            return c:IsLocation(LOCATION_GRAVE)
                and c:IsType(TYPE_MONSTER)
                and c:IsSetCard(SET_GENSOKYO)
        end,
        nil
    )

    if #returngroup>0 then
        Duel.SendtoDeck(
            returngroup,
            tp,
            SEQ_DECKSHUFFLE,
            REASON_EFFECT
        )
    end
end
