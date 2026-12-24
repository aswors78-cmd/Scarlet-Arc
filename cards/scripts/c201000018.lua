
-- Darkness Evolved
-- Gensokyo SetCode: 0xfb8
-- Darkness Token: 201000011

if not Randomizer then
    Duel.LoadScript("randomizer.lua")
end

local s,id = GetID()

s.listed_series = {0xfb8}

s.rand = {
    slot = "s_normal",
    frame = "",
    effects = {
        {
            conds = {},
            costs = {
                {k = "stray_lambs_lock"}
            },
            acts = {
                {
                    k = "stray_lambs_tokens",
                    tk = 201000011,
                    tk_atk = 0,
                    tk_def = 0,
                    tk_level = 1,
                    tk_race = 8,
                    tk_attr = 32,
                    tk_name = "Darkness"
                }
            },
            limits = {},
            others = {}
        }
    }
}

-- Gensokyo Monster Filter
function s.thfilter(c)
    return c:IsSetCard(0xfb8)
        and c:IsMonster()
        and c:IsAbleToHand()
end

function s.initial_effect(c)
    Randomizer.BuildReal(c,s,id)

    -- Get the existing activation effect
    local e1 = c:GetActivateEffect()

    if e1 then
        -- Preserve the original token operation
        local oldop = e1:GetOperation()

        -- Combine both operations
        e1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)

            -- Original Darkness Token effect
            if oldop then
                oldop(e,tp,eg,ep,ev,re,r,rp)
            end

            -- Search 1 Gensokyo Monster
            if Duel.IsExistingMatchingCard(
                s.thfilter,tp,LOCATION_DECK,0,1,nil
            ) then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

                local g = Duel.SelectMatchingCard(
                    tp,s.thfilter,tp,
                    LOCATION_DECK,0,1,1,nil
                )

                if #g > 0 then
                    Duel.SendtoHand(g,nil,REASON_EFFECT)
                    Duel.ConfirmCards(1-tp,g)
                end
            end
        end)
    end
end
