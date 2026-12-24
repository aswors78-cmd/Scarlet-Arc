
-- Scarlet Devil's Head maid, Sakuya Izayoi
-- Mod Maker blocks + native Lua effects.

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s, id = GetID()

s.rand = {
    slot = "m_main",
    frame = "",
    effects = {
        {
            conds = {
                {k = "self_attacks"}
            },
            costs = {},
            acts = {
                {
                    k = "token_ss",
                    position = "attack",
                    tcode = 201000015,
                    n = 500,
                    def_n = 500,
                    level = 1,
                    race = 4,
                    attr = 32,
                    filter = "\"Fairy Maid\" (Fairy/DARK/Level 1/ATK 500/DEF 500)"
                }
            },
            limits = {},
            others = {}
        }
    }
}

function s.initial_effect(c)
    Randomizer.BuildReal(c, s, id)

    -- Automatically skip the opponent's next turn phases
    -- when a monster is Special Summoned.
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCondition(s.skipcon)
    e1:SetOperation(s.skipop)
    c:RegisterEffect(e1)
end

function s.skipcon(e,tp,eg,ep,ev,re,r,rp)
    return eg:GetCount()>0
        and Duel.GetFlagEffect(tp,id)==0
end

function s.skipop(e,tp,eg,ep,ev,re,r,rp)
    -- Once per Duel across all copies of Sakuya
    Duel.RegisterFlagEffect(tp,id,0,0,1)

    local p=1-tp

    -- Skip Main Phase 1
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SKIP_M1)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1,0)
    e1:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,2)
    Duel.RegisterEffect(e1,p)

    -- Skip Battle Phase
    local e2=Effect.CreateEffect(e:GetHandler())
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_SKIP_BP)
    e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e2:SetTargetRange(1,0)
    e2:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,2)
    Duel.RegisterEffect(e2,p)

    -- Skip Main Phase 2
    local e3=Effect.CreateEffect(e:GetHandler())
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetCode(EFFECT_SKIP_M2)
    e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e3:SetTargetRange(1,0)
    e3:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,2)
    Duel.RegisterEffect(e3,p)

    -- Skip End Phase
    local e4=Effect.CreateEffect(e:GetHandler())
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetCode(EFFECT_SKIP_EP)
    e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e4:SetTargetRange(1,0)
    e4:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,2)
    Duel.RegisterEffect(e4,p)
end
