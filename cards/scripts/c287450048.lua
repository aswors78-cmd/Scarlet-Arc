-- Flandre's free time
-- Card ID: 287450048
local s,id=GetID()
s.listed_series={0xfd1}
function s.monfilter(c) return c:IsType(TYPE_MONSTER) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE) and s.monfilter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(s.monfilter,tp,0,LOCATION_MZONE,1,nil)
            and Duel.IsExistingTarget(s.monfilter,tp,LOCATION_MZONE,0,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    Duel.SelectTarget(tp,s.monfilter,tp,0,LOCATION_MZONE,1,1,nil)
    Duel.SelectTarget(tp,s.monfilter,tp,LOCATION_MZONE,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,PLAYER_ALL,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
    local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
    if not tg or #tg==0 then return end
    local sg=tg:Filter(Card.IsSetCard,nil,0xfd1)
    local dg=tg:Clone()
    local destroyed=Duel.Destroy(dg,REASON_EFFECT)
    if destroyed>0 and #sg>0 then
        local rg=sg:Filter(function(c) return c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_DESTROY) and c:IsAbleToHand() end,nil)
        if #rg>0 then
            Duel.SendtoHand(rg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,rg)
        end
    end
end
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end
