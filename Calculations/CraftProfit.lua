local LG = LazyGold

-- Recipes excluded from Mixology (transmutes)
local MIXOLOGY_EXCLUDED = {
    [17560] = true, -- Transmute: Fire to Earth
    [17565] = true, -- Transmute: Life to Earth
    [17561] = true, -- Transmute: Earth to Water
    [17563] = true, -- Transmute: Undeath to Water
    [17562] = true, -- Transmute: Water to Air
    [17564] = true, -- Transmute: Water to Undeath
    [17566] = true, -- Transmute: Earth to Life
    [17559] = true, -- Transmute: Air to Fire
    [17187] = true, -- Transmute: Arcanite
    [11479] = true, -- Transmute: Iron to Gold
    [11480] = true, -- Transmute: Mithril to Truesilver
    [25146] = true, -- Transmute: Elemental Fire
}

function LG:CalculateCraftProfit(recipe, spellID)
    local cost = 0
    local missing = false

    for i, reagentID in ipairs(recipe.reagents) do
        local count = recipe.reagentsCount[i]
        local price = LG:GetItemCost(reagentID)
        if not price then
            price = 0
            missing = true
        end
        cost = cost + price * count
    end

    local sellPrice = LG:GetItemCost(recipe.createdItemID)
    if not sellPrice then
        return nil, true
    end

    local AH_CUT = 0.05

    local mixologyMultiplier = 1
    if LG.mixologyEnabled and LG.CLIENT == "VANILLA" and spellID then
        local isAlchemy = (recipe.profession == LG.PROFESSIONS.ALCHEMY.id)
        if isAlchemy then
            local spellName = (GetSpellInfo(spellID) or ""):lower()
            local isPotion = spellName:find("potion") ~= nil
            local isElixir = spellName:find("elixir") ~= nil
            if isPotion or isElixir then
                mixologyMultiplier = 2
            end
        end
    end

    local profit = sellPrice * recipe.numCreatedItems * mixologyMultiplier * (1 - AH_CUT) - cost

    return profit, missing
end