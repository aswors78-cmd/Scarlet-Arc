-- Sakuya's pocket watch
-- Card ID: 287450040
local s,id=GetID()
function s.eqfilter(c,tp) return c:IsFaceup() and c:IsType(TYPE_MONSTER) end
function s.initial_effect(c)
    aux.AddEquipProcedure(c,PLAYER_ALL,s.eqfilter)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_EQUIP)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(500)
    c:RegisterEffect(e1)
    local e2=e1:Clone()
    e2:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e2)
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_REMOVE)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_BATTLE_DAMAGE)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCondition(s.damcon)
    e3:SetOperation(s.damop)
    c:RegisterEffect(e3)
end
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    return ec and Duel.GetAttacker()==ec and Duel.GetAttackTarget()==nil and ep==1-tp
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_SZONE) then
        if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)>0 then
            Duel.SkipPhase(1-tp,PHASE_DRAW,RESET_PHASE+PHASE_DRAW,1)
        end
    end
end
