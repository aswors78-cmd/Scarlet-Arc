-- Grimorie Study
-- Card ID: 201000028
-- Normal Spell

local s,id=GetID()

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCondition(s.condition)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsTurnPlayer(tp)
        and Duel.GetCurrentPhase()==PHASE_MAIN1
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanDraw(tp,3)
    end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    -- Draw 3 cards
    Duel.Draw(tp,3,REASON_EFFECT)

    -- Skip the current Main Phase 1
    Duel.SkipPhase(
        tp,
        Duel.GetCurrentPhase(),
        RESET_PHASE+PHASE_END,
        1
    )

    -- Skip Battle Phase
    Duel.SkipPhase(
        tp,
        PHASE_BATTLE,
        RESET_PHASE+PHASE_BATTLE,
        1
    )

    -- Skip Main Phase 2
    Duel.SkipPhase(
        tp,
        PHASE_MAIN2,
        RESET_PHASE+PHASE_MAIN2,
        1
    )
end