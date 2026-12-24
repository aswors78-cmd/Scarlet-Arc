-- Flandre's Vengeance
-- Card ID: 201000060
local s,id=GetID()

function s.endcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==e:GetLabel()
end

function s.endop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsLocation(LOCATION_MZONE) then
        Duel.Destroy(c,REASON_EFFECT)
    end
end

function s.registerend(tc,tp)
    local e1=Effect.CreateEffect(tc)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e1:SetCode(EVENT_PHASE+PHASE_END)
    e1:SetRange(LOCATION_MZONE)
    e1:SetLabel(tp)
    e1:SetCondition(s.endcon)
    e1:SetOperation(s.endop)
    e1:SetReset(RESET_EVENT+RESETS_STANDARD)
    tc:RegisterEffect(e1,true)
end

-- When Normal Summoned: Special Summon a Token and inflict 500 damage.
function s.normalop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        local token=Duel.CreateToken(tp,201000062)
        if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP_ATTACK)>0 then
            s.registerend(token,tp)
        end
    end
    Duel.Damage(1-tp,500,REASON_EFFECT)
end

-- When this card declares an attack:
-- Send the opponent's top Deck card to the GY.
-- If it is a monster, the opponent may Special Summon it.
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetDecktopGroup(1-tp,1)
    if #g==0 then return end

    Duel.SendtoGrave(g,REASON_EFFECT)

    local tc=g:GetFirst()
    if not tc or not tc:IsLocation(LOCATION_GRAVE) or not tc:IsType(TYPE_MONSTER) then
        return
    end

    if Duel.GetLocationCount(1-tp,LOCATION_MZONE)<=0
        or not tc:IsCanBeSpecialSummoned(e,0,1-tp,false,false) then
        return
    end

    if Duel.SelectYesNo(1-tp,aux.Stringid(id,0)) then
        if Duel.SpecialSummon(tc,0,1-tp,1-tp,false,false,POS_FACEUP)>0 then
            Duel.Damage(1-tp,500,REASON_EFFECT)
            s.registerend(tc,tp)
        end
    end
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetAttacker()==e:GetHandler()
end

function s.initial_effect(c)
    -- Effect 1: Normal Summon
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetOperation(s.normalop)
    c:RegisterEffect(e1)

    -- Effect 2: Attack declaration
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetCondition(s.atkcon)
    e2:SetOperation(s.atkop)
    c:RegisterEffect(e2)
end