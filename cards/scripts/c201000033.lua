
-- Card ID: 201000033
-- Automatic effects
-- Shared End Phase damage and recovery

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

    -- Effect 1: Tribute Summon 3 tokens.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetCondition(s.tokencon)
    e1:SetOperation(s.tokenop)
    c:RegisterEffect(e1)

    -- Effect 2: Shared End Phase effect.
    -- Once per turn across all copies.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_PHASE+PHASE_END)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.epcon)
    e2:SetOperation(s.epop)
    c:RegisterEffect(e2)

    -- Effect 3: Destroy a random opponent monster
    -- after this card destroys a monster by battle.
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_BATTLE_DESTROYING)
    e3:SetCondition(s.descon)
    e3:SetOperation(s.desop)
    c:RegisterEffect(e3)
end

-- Effect 1: Token Summoning

function s.tokencon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_TRIBUTE)
end

function s.tokenop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() then return end

    for i=1,3 do
        if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
            break
        end

        local token=Duel.CreateToken(tp,201000034)

        local summoned=Duel.SpecialSummon(
            token,
            0,
            tp,
            tp,
            false,
            false,
            POS_FACEUP_ATTACK
        )

        if summoned==0 then
            break
        end
    end
end

-- Effect 2: Shared End Phase Effect

function s.mainfilter(c)
    return c:IsFaceup() and c:IsCode(id)
end

function s.tokenfilter(c)
    return c:IsFaceup() and c:IsType(TYPE_TOKEN)
end

function s.epcon(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetTurnPlayer()~=tp then
        return false
    end

    -- Only the oldest face-up main monster handles the effect.
    local g=Duel.GetMatchingGroup(
        s.mainfilter,
        tp,
        LOCATION_MZONE,
        0,
        nil
    )

    if #g==0 then return false end

    local first=nil

    for tc in aux.Next(g) do
        if not first or tc:GetFieldID()<first:GetFieldID() then
            first=tc
        end
    end

    return first==e:GetHandler()
end

function s.epop(e,tp,eg,ep,ev,re,r,rp)
    -- Count all face-up main monsters you control.
    local mg=Duel.GetMatchingGroup(
        s.mainfilter,
        tp,
        LOCATION_MZONE,
        0,
        nil
    )

    -- Count all face-up tokens on both fields.
    local tg=Duel.GetMatchingGroup(
        s.tokenfilter,
        tp,
        LOCATION_MZONE,
        LOCATION_MZONE,
        nil
    )

    local main_count=#mg
    local token_count=#tg

    if main_count==0 then return end

    local damage=(main_count*1000)+(token_count*500)
    local recovery=main_count*1000

    Duel.Damage(1-tp,damage,REASON_EFFECT)
    Duel.Recover(tp,recovery,REASON_EFFECT)
end

-- Effect 3: Random Opponent Monster Destruction

function s.descon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local bt=c:GetBattleTarget()

    return c:IsRelateToBattle()
        and bt
        and bt:IsControler(1-tp)
        and bt:IsReason(REASON_BATTLE)
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(
        Card.IsMonster,
        tp,
        0,
        LOCATION_MZONE,
        nil
    )

    if #g==0 then return end

    local sg=g:RandomSelect(tp,1)
    Duel.Destroy(sg,REASON_EFFECT)
end
