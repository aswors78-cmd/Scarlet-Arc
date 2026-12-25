-- Remilia's Gungnir
-- Card ID: 287450045
local s,id=GetID()
function s.eqfilter(c,tp) return c:IsFaceup() and c:IsType(TYPE_MONSTER) end
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    return ec and Duel.GetAttacker()==ec and ec:IsControler(tp)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Damage(1-tp,200,REASON_EFFECT)
    Duel.Recover(tp,200,REASON_EFFECT)
end
function s.initial_effect(c)
    aux.AddEquipProcedure(c,PLAYER_ALL,s.eqfilter)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_EQUIP)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(700)
    c:RegisterEffect(e1)
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCondition(s.atkcon)
    e2:SetOperation(s.atkop)
    c:RegisterEffect(e2)
end
