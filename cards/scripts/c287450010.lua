
-- Rumia, Youkai of the Dusk
-- Card ID: 287450010
-- Archetype: Gensokyo (0xfb8)
-- Darkness Token ID: 287450011

local s,id=GetID()

function s.initial_effect(c)
    -- Effect 1: Night Hunter
    -- When Rumia attacks a weaker opponent's monster,
    -- destroy it by effect and allow Rumia to attack again.

    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_ATTACK_ANNOUNCE)
    e1:SetCondition(s.atkcon)
    e1:SetOperation(s.atkop)
    c:RegisterEffect(e1)

    -- Effect 2: Darkness Manifestation
    -- During your End Phase, Special Summon 1 Darkness Token.

    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_PHASE+PHASE_END)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCondition(s.tkcon)
    e2:SetTarget(s.tktg)
    e2:SetOperation(s.tkop)
    c:RegisterEffect(e2)

    -- Effect 3: Eternal Darkness
    -- Rumia gains 200 ATK for each Darkness Token
    -- on both fields.

    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetValue(s.atkval)
    c:RegisterEffect(e3)
end

-- Effect 1: Night Hunter

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=c:GetBattleTarget()

    return tc
        and tc:IsFaceup()
        and tc:IsMonster()
        and tc:IsControler(1-tp)
        and tc:GetAttack()<c:GetAttack()
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=c:GetBattleTarget()

    if not tc or not tc:IsRelateToBattle() then return end

    if Duel.Destroy(tc,REASON_EFFECT)>0 then
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_EXTRA_ATTACK)
        e1:SetValue(1)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        c:RegisterEffect(e1)
    end
end

-- Effect 2: Darkness Manifestation

function s.tkcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==tp
end

function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end

    Duel.SetOperationInfo(
        0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_MZONE
    )
end

function s.tkop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end

    local token=Duel.CreateToken(tp,287450011)

    if Duel.SpecialSummonStep(
        token,0,tp,tp,false,false,POS_FACEUP_DEFENSE
    ) then
        -- Darkness Token cannot be Tributed
        local no_tribute=Effect.CreateEffect(e:GetHandler())
        no_tribute:SetDescription(3304)
        no_tribute:SetType(EFFECT_TYPE_SINGLE)
        no_tribute:SetCode(EFFECT_UNRELEASABLE_SUM)
        no_tribute:SetProperty(
            EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT
        )
        no_tribute:SetValue(1)
        no_tribute:SetReset(RESET_EVENT+RESETS_STANDARD)
        token:RegisterEffect(no_tribute,true)
    end

    Duel.SpecialSummonComplete()
end

-- Effect 3: Eternal Darkness

function s.atkval(e,c)
    local g=Duel.GetMatchingGroup(
        Card.IsCode,
        c:GetControler(),
        LOCATION_MZONE,
        LOCATION_MZONE,
        nil,
        287450011
    )

    return #g*200
end
