-- Touhou Mod: Standardized Ice Counter System (MANUAL APPLICATION)
-- Loaded by run.json at duel_start.
-- No automatic counter distribution on Normal, Special, or Flip Summon.
-- Card effects must explicitly call IceCounter.Apply(card, amount).
-- Counter ID 0x101 is shared with Cirno's existing card script.

if _G.__TOUHOU_ICE_COUNTER_SYSTEM_LOADED then return end
_G.__TOUHOU_ICE_COUNTER_SYSTEM_LOADED = true

IceCounter = IceCounter or {}
IceCounter.COUNTER_ID = 0x101
IceCounter.VERSION = "manual-application-test-1"

local COUNTER_ID = IceCounter.COUNTER_ID
local APPLY_FLAG = 201099901

function IceCounter.AtkValue(e, c)
    return -100 * c:GetCounter(COUNTER_ID)
end

function IceCounter.PositionCondition(e)
    local c = e:GetHandler()
    return c:IsFaceup() and c:GetCounter(COUNTER_ID) > 0
end

-- Call this from a card effect to place Ice Counters and install the
-- standardized ATK reduction / battle-position lock on that monster.
function IceCounter.Apply(c, amount)
    amount = amount or 1
    if not c or not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or amount <= 0 then
        return false
    end

    c:EnableCounterPermit(COUNTER_ID)
    if not c:AddCounter(COUNTER_ID, amount) then
        return false
    end

    -- Register the two continuous effects only once per monster instance.
    if c:GetFlagEffect(APPLY_FLAG) == 0 then
        c:RegisterFlagEffect(APPLY_FLAG, 0, 0, 1)

        local e1 = Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(IceCounter.AtkValue)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD)
        c:RegisterEffect(e1)

        local e2 = Effect.CreateEffect(c)
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
        e2:SetCondition(IceCounter.PositionCondition)
        e2:SetReset(RESET_EVENT + RESETS_STANDARD)
        c:RegisterEffect(e2)
    end
    return true
end

-- Public helper for card scripts.
function IceCounter.Add(c, amount)
    return IceCounter.Apply(c, amount or 1)
end
