-- Sakuya's Time Phantom
-- Card ID: 287450057
local s,id=GetID()
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    Duel.SkipPhase(tp,PHASE_DRAW,RESET_PHASE+PHASE_DRAW,1)
    Duel.SkipPhase(1-tp,PHASE_DRAW,RESET_PHASE+PHASE_DRAW,1)
end
function s.directcon(e,tp,eg,ep,ev,re,r,rp)
    return ep==1-tp and Duel.GetAttacker()==e:GetHandler() and Duel.GetAttackTarget()==nil
end
function s.directop(e,tp,eg,ep,ev,re,r,rp)
    Duel.SkipPhase(1-tp,PHASE_DRAW,RESET_PHASE+PHASE_DRAW,1)
end
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_BATTLE_DAMAGE)
    e2:SetCondition(s.directcon)
    e2:SetOperation(s.directop)
    c:RegisterEffect(e2)
end
