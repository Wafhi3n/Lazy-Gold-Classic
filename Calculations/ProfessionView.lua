local LG = LazyGold

LG.professionRows = LG.professionRows or {}
LG.sortMode = LG.sortMode or "profit"
LG.sortAscending = LG.sortAscending or false
LG.filterMyProfessions = LG.filterMyProfessions or false
LG.knownRecipes = LG.knownRecipes or {}
LG.expansionFilter = LG.expansionFilter or "ALL"

-- Specialization-only recipes
local SPEC_ONLY_RECIPES = {
    [31373] = true, -- Primal Mooncloth
    [26751] = true, -- Shadowcloth
    [36686] = true, -- Spellcloth
}

-- Recipes with cooldowns
local COOLDOWN_RECIPES = {
    [31373] = true, -- Primal Mooncloth
    [26751] = true, -- Shadowcloth
    [36686] = true, -- Spellcloth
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
    [29688] = true, -- Mooncloth
}

local function FormatCooldown(seconds)
    if seconds <= 0 then return nil end
    local d = math.floor(seconds / 86400)
    local h = math.floor((seconds % 86400) / 3600)
    local m = math.floor((seconds % 3600) / 60)
    if d > 0 then
        return string.format("%dd %dh", d, h)
    elseif h > 0 then
        return string.format("%dh %dm", h, m)
    else
        return string.format("%dm", m)
    end
end

local PROFESSION_SPELL_NAMES = {
    "Alchemy", "Blacksmithing", "Engineering", "Leatherworking",
    "Tailoring", "Cooking", "First Aid", "Fishing", "Jewelcrafting",
    "Smelting", "Mining", "Herbalism", "Skinning"
}

function LG:CacheKnownRecipes()
    local count = GetNumTradeSkills()
    if not count or count == 0 then return end

    for i = 1, count do
        local _, skillType = GetTradeSkillInfo(i)
        if skillType ~= "header" then
            -- TBC: use recipe link with enchant: format
            if LG.CLIENT == "TBC" then
                local link = GetTradeSkillRecipeLink(i)
                if link then
                    local spellID = tonumber(link:match("enchant:(%d+)"))
                    if spellID then
                        LG.knownRecipes[spellID] = true
                    end
                end
            else
                -- Vanilla/SoD: GetTradeSkillRecipeLink returns nil
                -- use item link instead and match by createdItemID
                local link = GetTradeSkillItemLink(i)
                if link then
                    local itemID = tonumber(link:match("item:(%d+)"))
                    if itemID then
                        for spellID, recipe in pairs(LG.RECIPES) do
                            if recipe.createdItemID == itemID then
                                LG.knownRecipes[spellID] = true
                            end
                        end
                    end
                end
            end
        end
    end
end

function LG:CacheCooldowns()
    local count = GetNumTradeSkills()
    if not count or count == 0 then return end

    for i = 1, count do
        local _, skillType = GetTradeSkillInfo(i)
        if skillType ~= "header" then
            -- Get spellID depending on client
            local spellID
            if LG.CLIENT == "TBC" then
                local link = GetTradeSkillRecipeLink(i)
                if link then
                    spellID = tonumber(link:match("enchant:(%d+)"))
                end
            else
                local link = GetTradeSkillItemLink(i)
                if link then
                    local itemID = tonumber(link:match("item:(%d+)"))
                    if itemID then
                        for sid, recipe in pairs(LG.RECIPES) do
                            if recipe.createdItemID == itemID
                            and COOLDOWN_RECIPES[sid] then
                                spellID = sid
                                break
                            end
                        end
                    end
                end
            end

            if spellID and COOLDOWN_RECIPES[spellID] then
                local start, duration = GetSpellCooldown(spellID)
                if start and duration and duration > 0 then
                    LG.db.cooldowns[spellID] = start + duration
                else
                    LG.db.cooldowns[spellID] = 0
                end
            end
        end
    end
end

function LG:UpdateProfessionHeaderSortState()
    if not self.professionHeader then return end

    local active   = "ffffd100"
    local inactive = "ffb8b8b8"

    self.professionHeader.skillText:SetText(
        "|c" .. (self.sortMode == "skill" and active or inactive) .. "Skill|r"
    )
    self.professionHeader.nameText:SetText(
        "|c" .. (self.sortMode == "alpha" and active or inactive) .. "Name|r"
    )
    self.professionHeader.profitText:SetText(
        "|c" .. (self.sortMode == "profit" and active or inactive) .. "Profit|r"
    )

    local header = self.professionHeader
    header.skillArrow:Hide()
    header.nameArrow:Hide()
    header.profitArrow:Hide()

    local activeArrow
    if self.sortMode == "skill" then
        activeArrow = header.skillArrow
    elseif self.sortMode == "alpha" then
        activeArrow = header.nameArrow
    else
        activeArrow = header.profitArrow
    end

    if activeArrow then
        activeArrow:SetTexture(
            self.sortAscending
            and "Interface\\ChatFrame\\UI-ChatIcon-ScrollUp-Up"
            or  "Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up"
        )
        activeArrow:SetSize(30, 30)
        activeArrow:SetDesaturated(false)
        activeArrow:SetAlpha(0.9)
        activeArrow:Show()
    end

    if header.myProfCheck then
        header.myProfCheck:SetChecked(LG.filterMyProfessions)
    end

    if header.mixologyCheck then
        header.mixologyCheck:SetChecked(LG.mixologyEnabled or false)
        local isAlchemy = (LG.currentTab == LG.PROFESSIONS.ALCHEMY.id)
        local showMixology = isAlchemy and (LG.CLIENT == "VANILLA")

        if showMixology then
            header.mixologyCheck:Show()
            header.mixologyLabel:Show()
            header.myProfCheck:ClearAllPoints()
            header.myProfCheck:SetPoint("RIGHT", header.profitBtn, "LEFT", -16, 0)
            header.myProfLabel:ClearAllPoints()
            header.myProfLabel:SetPoint("LEFT", header.myProfCheck, "RIGHT", 2, 0)
            header.mixologyCheck:ClearAllPoints()
            header.mixologyCheck:SetPoint("RIGHT", header.myProfCheck, "LEFT", -70, 0)
            header.mixologyLabel:ClearAllPoints()
            header.mixologyLabel:SetPoint("LEFT", header.mixologyCheck, "RIGHT", 2, 0)
        else
            header.mixologyCheck:Hide()
            header.mixologyLabel:Hide()
            header.myProfCheck:ClearAllPoints()
            header.myProfCheck:SetPoint("RIGHT", header.profitBtn, "LEFT", -16, 0)
            header.myProfLabel:ClearAllPoints()
            header.myProfLabel:SetPoint("RIGHT", header.myProfCheck, "LEFT", -2, 0)
        end

        if header.expDropdown then header.expDropdown:Show() end
    end
end

function LG:UpdateProfession(professionID)
    if not LG.text or not LG.content or not LG.scroll then return end

    if LG.essenceRows then
        for _, row in pairs(LG.essenceRows) do row:Hide() end
    end
    if LG.elementRows then
        for _, row in pairs(LG.elementRows) do row:Hide() end
    end
    if LG.repturnRows then
        for _, row in pairs(LG.repturnRows) do row:Hide() end
    end

    if LG.GATHERING and LG.GATHERING[professionID] then return end

    LG.text:SetText("")

    if not LG.professionHeader then
        local headerHeight = 28
        local header = CreateFrame("Frame", nil, LG.content)
        header:SetHeight(headerHeight)
        header:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 10, -5)
        header:SetPoint("TOPRIGHT", LG.content, "TOPRIGHT", -10, -5)

        -- SKILL
        header.skillBtn = CreateFrame("Button", nil, header)
        header.skillBtn:SetSize(60, headerHeight)
        header.skillBtn:SetPoint("LEFT", header, "LEFT", 10, 0)

        header.skillText = header.skillBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.skillText:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.skillText:SetPoint("CENTER")
        header.skillBtn:SetScript("OnClick", function() LG.SetSortMode("skill") end)

        header.skillArrow = header.skillBtn:CreateTexture(nil, "OVERLAY")
        header.skillArrow:SetSize(20, 20)
        header.skillArrow:SetPoint("LEFT", header.skillText, "RIGHT", 2, 0)
        header.skillArrow:Hide()

        -- NAME
        header.nameBtn = CreateFrame("Button", nil, header)
        header.nameBtn:SetSize(140, headerHeight)
        header.nameBtn:SetPoint("LEFT", header, "LEFT", 34, 0)

        header.nameText = header.nameBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.nameText:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.nameText:SetPoint("CENTER")
        header.nameBtn:SetScript("OnClick", function() LG.SetSortMode("alpha") end)

        header.nameArrow = header.nameBtn:CreateTexture(nil, "OVERLAY")
        header.nameArrow:SetSize(20, 20)
        header.nameArrow:SetPoint("LEFT", header.nameText, "RIGHT", 2, 0)
        header.nameArrow:Hide()

        -- PROFIT
        header.profitBtn = CreateFrame("Button", nil, header)
        header.profitBtn:SetSize(150, headerHeight)
        header.profitBtn:SetPoint("RIGHT", header, "RIGHT", -20, 0)

        header.profitText = header.profitBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.profitText:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.profitText:SetPoint("CENTER")
        header.profitBtn:SetScript("OnClick", function() LG.SetSortMode("profit") end)

        header.profitArrow = header.profitBtn:CreateTexture(nil, "OVERLAY")
        header.profitArrow:SetSize(20, 20)
        header.profitArrow:SetPoint("LEFT", header.profitText, "RIGHT", 2, 0)
        header.profitArrow:Hide()

        -- KNOWN CHECKBOX
        header.myProfCheck = CreateFrame(
            "CheckButton", "LGMyProfCheck", header, "UICheckButtonTemplate"
        )
        header.myProfCheck:SetSize(22, 22)
        header.myProfCheck:SetPoint("RIGHT", header.profitBtn, "LEFT", -16, 0)
        header.myProfCheck:SetChecked(LG.filterMyProfessions)

        header.myProfLabel = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.myProfLabel:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.myProfLabel:SetPoint("RIGHT", header.myProfCheck, "LEFT", -2, 0)
        header.myProfLabel:SetText("|cffb8b8b8Known|r")

        header.myProfCheck:SetScript("OnClick", function(self)
            LG.filterMyProfessions = self:GetChecked()
            LG:Update()
        end)

        header.myProfCheck:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_NONE")
            GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 4)
            GameTooltip:SetText("Known Recipes Only")
            GameTooltip:AddLine(
                "Show only recipes known by this character.",
                0.8, 0.8, 0.8
            )
            GameTooltip:AddLine(
                "(!) Open your profession window(s) to save your recipes.",
                1, 0.82, 0
            )
            GameTooltip:Show()
        end)
        header.myProfCheck:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        -- MIXOLOGY CHECKBOX (SOD Alchemy only)
        header.mixologyCheck = CreateFrame(
            "CheckButton", "LGMixologyCheck", header, "UICheckButtonTemplate"
        )
        header.mixologyCheck:SetSize(22, 22)
        header.mixologyCheck:SetPoint("RIGHT", header.myProfLabel, "LEFT", -60, 0)
        header.mixologyCheck:SetChecked(LG.mixologyEnabled)

        header.mixologyLabel = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.mixologyLabel:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.mixologyLabel:SetPoint("RIGHT", header.mixologyCheck, "LEFT", -2, 0)
        header.mixologyLabel:SetText("|cffb8b8b8Mixology|r")

        header.mixologyCheck:SetScript("OnClick", function(self)
            LG.mixologyEnabled = self:GetChecked()
            LG:Update()
        end)
        header.mixologyCheck:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_NONE")
            GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 4)
            GameTooltip:SetText("Mixology — Season of Discovery")
            GameTooltip:AddLine(
                "If you have Mixology specialization,",
                0.8, 0.8, 0.8
            )
            GameTooltip:AddLine(
                "every craft yields at least 2x items.",
                0.8, 0.8, 0.8
            )
            GameTooltip:AddLine(
                "Applies to Potions and Elixirs only!",
                1, 0.2, 0.2
            )
            GameTooltip:Show()
        end)
        header.mixologyCheck:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        -- EXPANSION FILTER DROPDOWN (modern taint-safe Menu API)
        local expDropdown = CreateFrame("DropdownButton", "LGExpansionDropdown", header, "WowStyle1DropdownTemplate")
        expDropdown:SetPoint("LEFT", header, "LEFT", 140, 0)
        expDropdown:SetWidth(80)
        expDropdown:SetDefaultText("All")

        expDropdown:SetupMenu(function(dropdown, rootDescription)
            local function isSelected(value) return LG.expansionFilter == value end
            local function setSelected(value)
                LG.expansionFilter = value
                LG:Update()
            end

            rootDescription:CreateRadio("All",     isSelected, setSelected, "ALL")
            rootDescription:CreateRadio("Vanilla", isSelected, setSelected, "VANILLA")
            if LG.CLIENT == "TBC" then
                rootDescription:CreateRadio("TBC", isSelected, setSelected, "TBC")
            else
                rootDescription:CreateRadio("SoD", isSelected, setSelected, "SOD")
            end
        end)

        header.expDropdown = expDropdown

        -- SEPARATOR LINE
        header.line = header:CreateTexture(nil, "BORDER")
        header.line:SetHeight(1)
        header.line:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
        header.line:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
        header.line:SetColorTexture(1, 0.82, 0, 0.25)

        LG.professionHeader = header
    end

    LG.professionHeader:Show()
    LG:UpdateProfessionHeaderSortState()

    local baseRowHeight = 28
    local extraLineHeight = 13
    local list = {}

    for _, row in pairs(LG.professionRows) do row:Hide() end

    for spellID, recipe in pairs(LG.RECIPES) do
        if recipe.profession == professionID then

            local expansion = recipe.expansion
            local validForClient
            if LG.expansionFilter == "ALL" then
                validForClient = (
                    not expansion or
                    (LG.CLIENT == "TBC" and (expansion == "VANILLA" or expansion == "TBC")) or
                    (LG.CLIENT == "VANILLA" and (expansion == "VANILLA" or expansion == "SOD"))
                )
            else
                validForClient = (expansion == LG.expansionFilter)
            end
            if not validForClient then
                -- skip recipes not for this client version

            elseif LG.filterMyProfessions and not LG.knownRecipes[spellID] then
                -- skip unknown recipes

            else
                local profit = LG:CalculateCraftProfit(recipe, spellID)
                if profit ~= nil then
                    profit = math.floor(tonumber(profit) or 0)
                    if not recipe.createdItemID then
                        print(
                            "LazyGoldClassic Error. Missing createdItemID:",
                            spellID,
                            GetSpellInfo(spellID) or "unknown"
                        )
                    end
                    -- Check cooldown
                    local cdText = nil
                    local cdReady = false
                    if COOLDOWN_RECIPES[spellID] and LG.knownRecipes[spellID] then
                        local expiry = LG.db.cooldowns and LG.db.cooldowns[spellID]
                        if expiry == nil then
                            -- never opened profession
                            cdText = "open profession to check"
                        elseif expiry == 0 then
                            -- explicitly marked as ready
                            cdReady = true
                        else
                            local remaining = expiry - GetTime()
                            if remaining > 0 then
                                cdText = FormatCooldown(remaining)
                            else
                                cdReady = true
                                LG.db.cooldowns[spellID] = 0
                            end
                        end
                    end
                    table.insert(list, {
                        spellID  = spellID,
                        recipe   = recipe,
                        profit   = profit,
                        name     = GetSpellInfo(spellID) or ("Spell " .. spellID),
                        skill    = recipe.skill or 0,
                        itemID   = recipe.createdItemID,
                        isSpec   = SPEC_ONLY_RECIPES[spellID] or false,
                        cdText   = cdText,
                        cdReady  = cdReady,
                    })
                end
            end
        end
    end

    local mode = LG.sortMode
    local asc  = LG.sortAscending

    if mode == "profit" then
        table.sort(list, function(a, b)
            if asc then return a.profit < b.profit else return a.profit > b.profit end
        end)
    elseif mode == "alpha" then
        table.sort(list, function(a, b)
            if asc then return a.name < b.name else return a.name > b.name end
        end)
    elseif mode == "skill" then
        table.sort(list, function(a, b)
            if asc then return a.skill < b.skill else return a.skill > b.skill end
        end)
    end

    local index = 0
    local totalHeight = 0

    for _, data in ipairs(list) do
        index = index + 1

        -- Calculate dynamic row height
        local rowHeight = baseRowHeight
        if data.isSpec then rowHeight = rowHeight + extraLineHeight end
        if data.cdText or data.cdReady then rowHeight = rowHeight + extraLineHeight end

        if not LG.professionRows[index] then
            local row = CreateFrame("Frame", nil, LG.content)

            row.itemBtn = LG.ItemButton:Create(row, 20, data.itemID)

            -- Spec label (top)
            row.specText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.specText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
            row.specText:SetJustifyH("LEFT")

            -- Name
            row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.nameText:SetPoint("RIGHT", row, "RIGHT", -170, 0)
            row.nameText:SetJustifyH("LEFT")

            -- Skill
            row.skillText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.skillText:SetWidth(40)
            row.skillText:SetJustifyH("CENTER")

            -- Cooldown label (bottom)
            row.cdText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.cdText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
            row.cdText:SetJustifyH("LEFT")

            -- Money
            row.moneyText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.moneyText:SetPoint("RIGHT", row, "RIGHT", -10, 0)
            row.moneyText:SetWidth(150)
            row.moneyText:SetJustifyH("RIGHT")

            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()

            row.separatorbottom = row:CreateTexture(nil, "BORDER")
            row.separatorbottom:SetHeight(1)
            row.separatorbottom:SetPoint("BOTTOMLEFT")
            row.separatorbottom:SetPoint("BOTTOMRIGHT")
            row.separatorbottom:SetColorTexture(1, 1, 1, 0.10)

            row.separatortop = row:CreateTexture(nil, "BORDER")
            row.separatortop:SetHeight(1)
            row.separatortop:SetPoint("TOPLEFT")
            row.separatortop:SetPoint("TOPRIGHT")
            row.separatortop:SetColorTexture(1, 1, 1, 0.10)

            LG.professionRows[index] = row
        end

        local row = LG.professionRows[index]
        row:Show()
        row:SetSize(560, rowHeight)
        row:ClearAllPoints()

        if index % 2 == 0 then
            row.bg:SetColorTexture(1, 0.82, 0, 0.07)
            row.separatorbottom:Show()
            row.separatortop:Show()
        else
            row.bg:SetColorTexture(0, 0, 0, 0)
            row.separatorbottom:Hide()
            row.separatortop:Hide()
        end

        if index == 1 then
            row:SetPoint("TOPLEFT", LG.professionHeader, "BOTTOMLEFT", 0, -6)
        else
            row:SetPoint("TOPLEFT", LG.professionRows[index - 1], "BOTTOMLEFT", 0, -2)
        end

        -- Spec text aligned with nameText start
        local nameLeftOffset = 10 + 18 + 6 + 40 + 10 -- itemBtn + gap + skill + gap

        -- Spec text
        if data.isSpec then
            row.specText:ClearAllPoints()
            row.specText:SetPoint("TOPLEFT", row, "TOPLEFT", nameLeftOffset, -3)
            row.specText:SetText("|cff888888Specialization only|r")
            row.specText:Show()
        else
            row.specText:Hide()
        end

        -- Vertical offset for item/skill/name
        local topPad = data.isSpec and (extraLineHeight + 2) or 0
        local hasCd = data.cdText or data.cdReady
        -- For normal rows (no spec, no cd) center vertically
        local itemOffsetY
        if not data.isSpec and not hasCd then
            itemOffsetY = -(rowHeight / 2) + 9
        else
            itemOffsetY = -(topPad + 6)
        end

        row.itemBtn:ClearAllPoints()
        row.itemBtn:SetPoint("TOPLEFT", row, "TOPLEFT", 10, itemOffsetY)

        row.skillText:ClearAllPoints()
        row.skillText:SetPoint("LEFT", row.itemBtn, "RIGHT", 6, 0)

        row.nameText:ClearAllPoints()
        row.nameText:SetPoint("LEFT", row.skillText, "RIGHT", 10, 0)
        row.nameText:SetPoint("RIGHT", row, "RIGHT", -170, 0)

        row.moneyText:ClearAllPoints()
        row.moneyText:SetPoint("RIGHT", row, "RIGHT", -10, 0)
        row.moneyText:SetPoint("TOP", row.itemBtn, "TOP", 0, 0)

        -- Cooldown text
        if data.cdText then
            row.cdText:ClearAllPoints()
            row.cdText:SetPoint("TOPLEFT", row.itemBtn, "BOTTOMLEFT", nameLeftOffset - 10, -2)
            row.cdText:SetText("|cffff4444Craft Cooldown: " .. data.cdText .. "|r")
            row.cdText:Show()
        elseif data.cdReady then
            row.cdText:ClearAllPoints()
            row.cdText:SetPoint("TOPLEFT", row.itemBtn, "BOTTOMLEFT", nameLeftOffset - 10, -2)
            row.cdText:SetText("|cff00ff00Craft Cooldown: Ready|r")
            row.cdText:Show()
        else
            row.cdText:Hide()
        end

        row.itemBtn:SetItem(data.itemID)
        -- Recipe popup on click
        local spellID = data.spellID
        local recipe  = data.recipe
        row.itemBtn:SetScript("OnClick", function(self, button)
            if IsShiftKeyDown() then
                local link = select(2, GetItemInfo(self.itemID))
                if link then HandleModifiedItemClick(link) end
                return
            end
            LG:ShowRecipePopup(self, spellID, recipe)
        end)
        if not row.itemBtn._hookAdded then
            row.itemBtn:HookScript("OnEnter", function(self)
                C_Timer.After(0.01, function()
                    if GameTooltip:IsShown() then
                        GameTooltip:AddLine("|cff00ccffLazy Gold: Left click to view recipe|r")
                        GameTooltip:Show()
                    end
                end)
            end)
            row.itemBtn._hookAdded = true
        end
        row.itemBtn:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        row.skillText:SetText("|cff00ccff" .. data.skill .. "|r")
        row.nameText:SetText(data.name)

        if data.profit < 0 then
            row.moneyText:SetText(
                "|cffff0000-" ..
                C_CurrencyInfo.GetCoinTextureString(math.abs(data.profit)) .. "|r"
            )
        else
            row.moneyText:SetText(
                "|cff00ff00+" ..
                C_CurrencyInfo.GetCoinTextureString(data.profit) .. "|r"
            )
        end

        totalHeight = totalHeight + rowHeight + 2
    end

    for i = index + 1, #LG.professionRows do
        LG.professionRows[i]:Hide()
    end

    if index == 0 then
        LG.content:SetHeight(LG.text:GetStringHeight() + 20)
    else
        LG.content:SetHeight(totalHeight + 20)
    end

    LG.content:SetWidth(580)
end