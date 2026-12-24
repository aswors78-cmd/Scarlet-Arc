-- Marisa's Mini Hakkuro
-- Card ID: 201000037
local s,id=GetID()
s.listed_series={0xfb8}

function s.eqfilter(c,tp)
    return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
function s.genspellfilter(c)
    return c:IsSetCard(0xfb8) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end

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
    e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_REMOVE)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_ATTACK_ANNOUNCE)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCondition(s.atkcon)
    e3:SetTarget(s.atktg)
    e3:SetOperation(s.atkop)
    c:RegisterEffect(e3)
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    return ec and Duel.GetAttacker()==ec and ec:IsControler(tp)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return #Duel.GetDecktopGroup(tp,3)>0 end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,3,tp,LOCATION_DECK)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=Duel.GetDecktopGroup(tp,3)
    if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
    local sg=Duel.GetMatchingGroup(s.genspellfilter,tp,LOCATION_GRAVE,0,nil)
    if #sg==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local ag=sg:Select(tp,1,1,nil)
    if Duel.SendtoHand(ag,nil,REASON_EFFECT)>0 then
        Duel.ConfirmCards(1-tp,ag)
        if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_SZONE) then
            Duel.Remove(c,POS_FACEUP,REASON_EFFECT)
        end
    end
end
