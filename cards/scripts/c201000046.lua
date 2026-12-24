-- Flandre's favorite gems
-- Card ID: 201000046
local s,id=GetID()
function s.eqfilter(c,tp) return c:IsFaceup() and c:IsType(TYPE_MONSTER) end
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    local at=Duel.GetAttacker()
    return ec and at==ec and ec:IsControler(tp)
        and eg:IsExists(s.battlefilter,1,nil,1-tp)
end
function s.battlefilter(c,p)
    return c:IsControler(p) and c:IsReason(REASON_BATTLE)
end
function s.destfilter(c,ec,eg)
    return c~=ec and not eg:IsContains(c) and c:IsFaceup()
        and c:IsType(TYPE_MONSTER) and c:IsDestructable()
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    local ec=e:GetHandler():GetEquipTarget()
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.destfilter(chkc,ec,eg) end
    if chk==0 then
        return Duel.IsExistingTarget(s.destfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,ec,eg)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    Duel.SelectTarget(tp,s.destfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,ec,eg)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,PLAYER_ALL,LOCATION_MZONE)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    local tc=Duel.GetFirstTarget()
    local g=Group.CreateGroup()
    if ec and ec:IsOnField() and ec:IsDestructable() then g:AddCard(ec) end
    if tc and tc:IsRelateToEffect(e) and tc:IsOnField() then g:AddCard(tc) end
    if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
function s.initial_effect(c)
    aux.AddEquipProcedure(c,PLAYER_ALL,s.eqfilter)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_EQUIP)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(500)
    c:RegisterEffect(e1)
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_DESTROY)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_BATTLE_DESTROYED)
    e2:SetRange(LOCATION_SZONE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCondition(s.atkcon)
    e2:SetTarget(s.atktg)
    e2:SetOperation(s.atkop)
    c:RegisterEffect(e2)
end
