
-- Sakuya and Meiling, Perfect Servants
-- Card ID: 287450017
-- Fusion Materials: 287450014 + 287450016
-- Fairy Maid Token: 287450015

local s,id=GetID()

function s.initial_effect(c)
    -- Fusion Summon procedure
    -- Allows Fusion Substitute
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,true,false,287450014,287450016)

    -- Effect 1: When Special Summoned
    -- Return 1 opponent's card to the hand,
    -- then Special Summon 1 Fairy Maid Token.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    -- Effect 2: Cannot be destroyed by battle
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e2:SetValue(1)
    c:RegisterEffect(e2)

    -- Effect 3: When this card declares an attack,
    -- Special Summon 1 Fairy Maid Token.
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_ATTACK_ANNOUNCE)
    e3:SetTarget(s.tktg)
    e3:SetOperation(s.tkop)
    c:RegisterEffect(e3)

    -- Effect 5: When this card inflicts direct battle damage,
    -- skip the opponent's next Main Phase 1.
    -- Once per Duel across all copies.
    local e5=Effect.CreateEffect(c)
    e5:SetDescription(aux.Stringid(id,2))
    e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e5:SetCode(EVENT_BATTLE_DAMAGE)
    e5:SetCondition(s.skipcon)
    e5:SetOperation(s.skipop)
    c:RegisterEffect(e5)
end

-- Opponent's card selection
function s.thfilter(c)
    return c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsControler(1-tp)
            and chkc:IsLocation(LOCATION_ONFIELD)
            and s.thfilter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(
            s.thfilter,tp,0,LOCATION_ONFIELD,1,nil
        )
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
    local g=Duel.SelectTarget(
        tp,s.thfilter,tp,0,LOCATION_ONFIELD,1,1,nil
    )
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND
    )
end

-- Fairy Maid Token summon helper
function s.summontoken(tp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
        return
    end
    local token=Duel.CreateToken(tp,287450015)
    Duel.SpecialSummon(
        token,0,tp,tp,false,false,POS_FACEUP
    )
end

-- Special Summon effect operation
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsAbleToHand() then
        Duel.SendtoHand(tc,nil,REASON_EFFECT)
    end
    Duel.BreakEffect()
    s.summontoken(tp)
end

-- Attack declaration token effect
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end
    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND
    )
end

function s.tkop(e,tp,eg,ep,ev,re,r,rp)
    s.summontoken(tp)
end

-- Effect 5: Direct battle damage
-- Skip opponent's next Battle Phase.
-- Once per Duel across all copies.

function s.skipcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return ep==1-tp
        and Duel.GetAttacker()==c
        and Duel.GetAttackTarget()==nil
        and Duel.GetFlagEffect(tp,id)==0
end

function s.skipop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local p=1-tp

    Duel.RegisterFlagEffect(tp,id,0,0,1)

    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SKIP_BP)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1,0)
    e1:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,2)
    Duel.RegisterEffect(e1,p)
end