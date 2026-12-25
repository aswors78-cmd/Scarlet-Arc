-- Magical Bonds, Marisa & Patchouli
-- Card ID: 287450029
-- Fusion Materials: Marisa Kirisame (287450002)
--                  + Patchouli Knowledge (287450027)
-- One Fusion Substitute monster allowed.
-- Gensokyo: 0xfb8

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id=GetID()

local SET_GENSOKYO=0xfb8

s.rand = {
    slot = "m_fusion",
    frame = "",
    effects = {}
}

-- Gensokyo monsters sent to GY by Effect 3
function s.gensokyofilter(c)
    return c:IsMonster()
        and c:IsSetCard(SET_GENSOKYO)
        and c:IsLocation(LOCATION_GRAVE)
        and c:IsAbleToDeck()
end

-- Effect 1: Draw 2 and gain 1 Spell Counter
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanDraw(tp,2)
    end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end

function s.drawop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()

    if not c:IsFaceup() then return end

    if c:GetCounter(COUNTER_SPELL)<7 then
        c:AddCounter(COUNTER_SPELL,1)
    end

    Duel.Draw(tp,2,REASON_EFFECT)
end

-- Effect 2: Gain 1 Spell Counter when either player
-- activates a Spell or Trap Card.
function s.countercon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()

    return c:IsFaceup()
        and c:GetCounter(COUNTER_SPELL)<7
        and re
        and re:IsHasType(EFFECT_TYPE_ACTIVATE)
        and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end

function s.counterop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()

    if c:IsFaceup() and c:GetCounter(COUNTER_SPELL)<7 then
        c:AddCounter(COUNTER_SPELL,1)
    end
end

-- ATK +100 per Spell Counter
function s.atkval(e,c)
    return c:GetCounter(COUNTER_SPELL)*100
end

-- Counter costs
function s.cost3(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()

    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=3
    end

    c:RemoveCounter(tp,COUNTER_SPELL,3,REASON_COST)
end

function s.cost5(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()

    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=5
    end

    c:RemoveCounter(tp,COUNTER_SPELL,5,REASON_COST)
end

function s.cost7(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()

    if chk==0 then
        return c:GetCounter(COUNTER_SPELL)>=7
    end

    c:RemoveCounter(tp,COUNTER_SPELL,7,REASON_COST)
end

-- Effect 4: Spend 3 counters to draw 5
function s.draw5tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanDraw(tp,5)
    end

    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,5)
end

function s.draw5op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Draw(tp,5,REASON_EFFECT)
end

-- Effect 5: Spend 5 counters
-- Inflict 2500 damage and recover 2500 LP
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end

    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,2500)
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,2500)
end

function s.drop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Damage(1-tp,2500,REASON_EFFECT)
    Duel.Recover(tp,2500,REASON_EFFECT)
end

-- Effect 6: Send top 10 cards of your Deck to GY
function s.milltg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0
    end

    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,10)
end

function s.millop(e,tp,eg,ep,ev,re,r,rp)
    local ct=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)

    if ct<=0 then return end
    if ct>10 then ct=10 end

    -- Send top cards to GY
    local g=Duel.GetDecktopGroup(tp,ct)
    Duel.SendtoGrave(g,REASON_EFFECT)

    -- Record cards actually sent by this effect
    local sent=Duel.GetOperatedGroup()
    local rtg=sent:Filter(s.gensokyofilter,nil)

    -- Count all cards in both GYs
    local gycount=Duel.GetFieldGroupCount(
        tp,LOCATION_GRAVE,LOCATION_GRAVE
    )

    -- Inflict damage BEFORE returning Gensokyo monsters
    if gycount>0 then
        Duel.Damage(1-tp,gycount*100,REASON_EFFECT)
    end

    -- Return only Gensokyo monsters sent by this effect
    if #rtg>0 then
        Duel.SendtoDeck(
            rtg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT
        )
    end

    -- Shuffle your Deck
    Duel.ShuffleDeck(tp)
end

function s.initial_effect(card)
    Randomizer.BuildReal(card,s,id)

    -- Allow Spell Counters, maximum 7
    card:EnableCounterPermit(COUNTER_SPELL)
    card:SetCounterLimit(COUNTER_SPELL,7)

    -- Fusion Summon: Marisa + Patchouli
    -- One Fusion Substitute monster allowed
    card:EnableReviveLimit()
    Fusion.AddProcMix(card,true,false,287450002,287450027)

    -- Effect 1: On Normal or Special Summon
    local e1=Effect.CreateEffect(card)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetTarget(s.drawtg)
    e1:SetOperation(s.drawop)
    card:RegisterEffect(e1)

    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    card:RegisterEffect(e1b)

    -- Effect 2: Spell/Trap activation counter gain
    local e2=Effect.CreateEffect(card)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCondition(s.countercon)
    e2:SetOperation(s.counterop)
    card:RegisterEffect(e2)

    -- Effect 3: ATK +100 per Spell Counter
    local e3=Effect.CreateEffect(card)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetValue(s.atkval)
    card:RegisterEffect(e3)

    -- Effect 4: Spend 3 counters; draw 5
    -- Once per Duel
    local e4=Effect.CreateEffect(card)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetCategory(CATEGORY_DRAW)
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
    e4:SetCost(s.cost3)
    e4:SetTarget(s.draw5tg)
    e4:SetOperation(s.draw5op)
    card:RegisterEffect(e4)

    -- Effect 5: Spend 5 counters; damage and recovery
    -- Once per Duel
    local e5=Effect.CreateEffect(card)
    e5:SetDescription(aux.Stringid(id,2))
    e5:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
    e5:SetType(EFFECT_TYPE_IGNITION)
    e5:SetRange(LOCATION_MZONE)
    e5:SetCountLimit(1,id+1,EFFECT_COUNT_CODE_DUEL)
    e5:SetCost(s.cost5)
    e5:SetTarget(s.drtg)
    e5:SetOperation(s.drop)
    card:RegisterEffect(e5)

    -- Effect 6: Spend 7 counters; mill 10 and inflict damage
    local e6=Effect.CreateEffect(card)
    e6:SetDescription(aux.Stringid(id,3))
    e6:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)
    e6:SetType(EFFECT_TYPE_IGNITION)
    e6:SetRange(LOCATION_MZONE)
    e6:SetCost(s.cost7)
    e6:SetTarget(s.milltg)
    e6:SetOperation(s.millop)
    card:RegisterEffect(e6)
end