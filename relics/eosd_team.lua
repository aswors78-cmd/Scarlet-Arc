-- Junk Relic: add 1 random card from the pool to your hand.
local e=Effect.GlobalEffect()
e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
e:SetCode(EVENT_STARTUP)

e:SetOperation(function(e)
    e:Reset()

    local pool = {
        287450001,
        287450002,
        287450003,
        287450004,
        287450010,
        287450014,
        287450016,
        287450024,
        287450027,
        287450030,
        287450033
    }

    local id = pool[math.random(#pool)]
    local tc = Duel.CreateToken(0,id)
    if not tc then return end

    Relic.Show()
    Duel.SendtoHand(tc,nil,REASON_EFFECT)
    Duel.ConfirmCards(1,Group.FromCards(tc))
    Duel.ShuffleHand(0)
end)

Duel.RegisterEffect(e,0)