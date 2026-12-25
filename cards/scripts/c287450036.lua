
-- Equip Spell: Scarlet Hunting
local s,id=GetID()

function s.initial_effect(c)
    -- Equip only to a face-up monster you control
    aux.AddEquipProcedure(c)

-- Equipped monster gains 1 ATK
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_EQUIP)
e2:SetCode(EFFECT_UPDATE_ATTACK)
e2:SetValue(1)
c:RegisterEffect(e2)

    -- When equipped monster declares an attack
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_ATTACK_ANNOUNCE)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCondition(s.rmcon)
    e1:SetTarget(s.rmtg)
    e1:SetOperation(s.rmop)
    c:RegisterEffect(e1)
end

-- Equip restriction
function s.eqlimit(e,c)
    return c:IsFaceup() and c:IsControler(e:GetHandlerPlayer())
end

-- Check if the equipped monster declares an attack
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
    local ec=e:GetHandler():GetEquipTarget()
    return ec and eg:IsContains(ec)
end

-- Target another monster on the field
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    local ec=e:GetHandler():GetEquipTarget()
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE)
            and chkc:IsMonster()
            and chkc~=ec
    end
    if chk==0 then
        return ec
            and Duel.IsExistingTarget(
                Card.IsMonster,
                tp,
                LOCATION_MZONE,
                LOCATION_MZONE,
                1,
                ec
            )
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    Duel.SelectTarget(
        tp,
        Card.IsMonster,
        tp,
        LOCATION_MZONE,
        LOCATION_MZONE,
        1,1,
        ec
    )
end

-- Banish both monsters
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local ec=c:GetEquipTarget()
    local tc=Duel.GetFirstTarget()

    if not ec or not c:IsFaceup()
        or not c:IsLocation(LOCATION_SZONE)
        or not tc or not tc:IsRelateToEffect(e)
        or not tc:IsLocation(LOCATION_MZONE) then
        return
    end

    if ec:IsLocation(LOCATION_MZONE) then
        local g=Group.FromCards(ec,tc)
        Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
    end
end
