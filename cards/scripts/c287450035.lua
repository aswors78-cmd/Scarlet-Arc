-- Brutal Scarlet Sisters, Remilia & Flandre
-- Card ID: 287450035
-- Note: No Fusion Material recipe is written in cards.json, so none is invented here.
local s,id=GetID()

local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- Fusion Materials:
    -- 287450033 + 287450024
    -- Allows one Fusion Substitute.
    Fusion.AddProcMix(c,true,false,287450033,287450024)

    -- Keep the rest of your existing effects below.

    -- Effect 1: If Special Summoned from the Extra Deck, burn 2000 and recover 2000.
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCondition(s.spsumcon)
    e1:SetTarget(s.damtg)
    e1:SetOperation(s.damop)
    c:RegisterEffect(e1)

    -- Effect 2: Once per turn when this card declares an attack,
    -- it gains one additional attack and summons a temporary Flandre token.
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetCountLimit(1,id)
    e2:SetCondition(s.atkcon)
    e2:SetTarget(s.tokentg)
    e2:SetOperation(s.tokenop)
    c:RegisterEffect(e2)

    -- Effect 3: If this card destroys an opponent's monster by battle,
    -- randomly discard 1 card from their hand.
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_HANDES)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_BATTLE_DESTROYING)
    e3:SetCondition(s.battlecon)
    e3:SetOperation(s.battleop)
    c:RegisterEffect(e3)
end

function s.spsumcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end

function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetTargetPlayer(1-tp)
    Duel.SetTargetParam(2000)
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,2000)
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,2000)
end

function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
    Duel.Damage(p,d,REASON_EFFECT)
    Duel.Recover(tp,2000,REASON_EFFECT)
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetAttacker()==e:GetHandler()
end

function s.tokentg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end

function s.tokenendcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==e:GetLabel()
end

function s.tokenendop(e,tp,eg,ep,ev,re,r,rp)
    local tc=e:GetHandler()
    if tc:IsLocation(LOCATION_MZONE) then
        Duel.Destroy(tc,REASON_EFFECT)
    end
end

function s.tokenop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    -- 287450034 is the existing Flandre token template.
    local token=Duel.CreateToken(tp,287450034)
    if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP_ATTACK)==0 then return end
    -- Match this Fusion Monster's current ATK/DEF.
    local ea=Effect.CreateEffect(c)
    ea:SetType(EFFECT_TYPE_SINGLE)
    ea:SetCode(EFFECT_UPDATE_ATTACK)
    ea:SetValue(c:GetAttack()-token:GetAttack())
    ea:SetReset(RESET_EVENT+RESETS_STANDARD)
    token:RegisterEffect(ea)
    local ed=Effect.CreateEffect(c)
    ed:SetType(EFFECT_TYPE_SINGLE)
    ed:SetCode(EFFECT_UPDATE_DEFENSE)
    ed:SetValue(c:GetDefense()-token:GetDefense())
    ed:SetReset(RESET_EVENT+RESETS_STANDARD)
    token:RegisterEffect(ed)
    -- Destroy the summoned token during this turn's End Phase.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_PHASE+PHASE_END)
    e1:SetCondition(s.tokenendcon)
    e1:SetOperation(s.tokenendop)
    e1:SetLabel(tp)
    e1:SetReset(RESET_EVENT+RESETS_STANDARD)
    token:RegisterEffect(e1,true)
    -- This card can make one additional attack this turn.
    local ex=Effect.CreateEffect(c)
    ex:SetType(EFFECT_TYPE_SINGLE)
    ex:SetCode(EFFECT_EXTRA_ATTACK)
    ex:SetValue(1)
    ex:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
    c:RegisterEffect(ex)
end

function s.battlecon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local bt=c:GetBattleTarget()
    return c==Duel.GetAttacker() and c:IsRelateToBattle()
        and bt and bt:IsControler(1-tp) and bt:IsReason(REASON_BATTLE)
end

function s.battleop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)>0 then
        Duel.DiscardHand(1-tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)
    end
end
