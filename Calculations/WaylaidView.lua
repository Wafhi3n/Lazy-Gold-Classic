local LG = LazyGold

LG.waylaidRows = LG.waylaidRows or {}

function LG:UpdateWaylaidHeaderSortState()
    if not self.waylaidHeader then return end

    local active   = "ffffd100"
    local inactive = "ffb8b8b8"

    self.waylaidHeader.skillText:SetText(
        "|c" .. (self.sortMode == "skill" and active or inactive) .. "Skill|r"
    )
    self.waylaidHeader.nameText:SetText(
        "|c" .. (self.sortMode == "alpha" and active or inactive) .. "Name|r"
    )
    self.waylaidHeader.profitText:SetText(
        "|c" .. (self.sortMode == "profit" and active or inactive) .. "Profit|r"
    )

    local header = self.waylaidHeader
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

    if header.knownCheck then
        header.knownCheck:SetChecked(LG.filterMyProfessions)
    end
end

function LG:UpdateWaylaid()
    if not LG.text or not LG.content or not LG.scroll then return end
    if LG.CLIENT ~= "VANILLA" then return end

    -- Hide other rows
    if LG.essenceRows then
        for _, row in pairs(LG.essenceRows) do row:Hide() end
    end
    if LG.professionRows then
        for _, row in pairs(LG.professionRows) do row:Hide() end
    end
    if LG.gatheringRows then
        for _, row in pairs(LG.gatheringRows) do row:Hide() end
    end
    if LG.professionHeader then LG.professionHeader:Hide() end
    if LG.gatheringHeader then LG.gatheringHeader:Hide() end

    LG.text:SetText("")

    if not LG.WAYLAID_SPELLS then
        LG.text:SetText("|cffff4444No Waylaid Supplies data loaded.|r")
        return
    end

    -- Create header if needed
    if not LG.waylaidHeader then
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
        header.knownCheck = CreateFrame("CheckButton", "LGWaylaidKnownCheck", header, "UICheckButtonTemplate")
        header.knownCheck:SetSize(22, 22)
        header.knownCheck:SetPoint("RIGHT", header.profitBtn, "LEFT", -16, 0)
        header.knownCheck:SetChecked(LG.filterMyProfessions)
        header.knownCheck:SetScript("OnClick", function(self)
            LG.filterMyProfessions = self:GetChecked()
            LG:Update()
        end)
        header.knownCheck:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_NONE")
            GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 4)
            GameTooltip:SetText("Known Recipes Only")
            GameTooltip:AddLine("Show only recipes known by this character.", 0.8, 0.8, 0.8)
            GameTooltip:AddLine("(!) Open your profession window(s) to save your recipes.", 1, 0.82, 0)
            GameTooltip:Show()
        end)
        header.knownCheck:SetScript("OnLeave", function() GameTooltip:Hide() end)

        header.knownLabel = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.knownLabel:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.knownLabel:SetPoint("RIGHT", header.knownCheck, "LEFT", -2, 0)
        header.knownLabel:SetText("|cffb8b8b8Known|r")

        -- SEPARATOR LINE
        header.line = header:CreateTexture(nil, "BORDER")
        header.line:SetHeight(1)
        header.line:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
        header.line:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
        header.line:SetColorTexture(1, 0.82, 0, 0.25)

        LG.waylaidHeader = header
    end

    LG.waylaidHeader:Show()
    LG:UpdateWaylaidHeaderSortState()

    -- Build list
    local list = {}

    for spellID, recipe in pairs(LG.RECIPES) do
        if LG.WAYLAID_SPELLS[spellID] then
            if not LG.filterMyProfessions or LG.knownRecipes[spellID] then
                local profit = LG:CalculateCraftProfit(recipe)
                if profit ~= nil then
                    profit = math.floor(tonumber(profit) or 0)
                    table.insert(list, {
                        spellID = spellID,
                        recipe  = recipe,
                        profit  = profit,
                        name    = GetSpellInfo(spellID) or ("Spell " .. spellID),
                        itemID  = recipe.createdItemID,
                        skill   = recipe.skill or 0,
                    })
                end
            end
        end
    end

    -- Sort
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
    local rowHeight = 28
    local totalHeight = 0

    for _, data in ipairs(list) do
        index = index + 1

        if not LG.waylaidRows[index] then
            local row = CreateFrame("Frame", nil, LG.content)

            row.itemBtn = LG.ItemButton:Create(row, 20, data.itemID)

            row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.nameText:SetJustifyH("LEFT")

            row.skillText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.skillText:SetWidth(40)
            row.skillText:SetJustifyH("CENTER")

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

            LG.waylaidRows[index] = row
        end

        local row = LG.waylaidRows[index]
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
            row:SetPoint("TOPLEFT", LG.waylaidHeader, "BOTTOMLEFT", 0, -6)
        else
            row:SetPoint("TOPLEFT", LG.waylaidRows[index - 1], "BOTTOMLEFT", 0, -2)
        end

        row.itemBtn:SetPoint("LEFT", row, "LEFT", 10, 0)
        row.itemBtn:SetItem(data.itemID)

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

        row.skillText:ClearAllPoints()
        row.skillText:SetPoint("LEFT", row.itemBtn, "RIGHT", 6, 0)
        row.skillText:SetText("|cff00ccff" .. data.skill .. "|r")

        row.nameText:ClearAllPoints()
        row.nameText:SetPoint("LEFT", row.skillText, "RIGHT", 10, 0)
        row.nameText:SetPoint("RIGHT", row, "RIGHT", -170, 0)
        row.nameText:SetText(data.name)

        row.moneyText:ClearAllPoints()
        row.moneyText:SetPoint("RIGHT", row, "RIGHT", -10, 0)

        if data.profit < 0 then
            row.moneyText:SetText("|cffff0000-" .. GetCoinTextureString(math.abs(data.profit)) .. "|r")
        else
            row.moneyText:SetText("|cff00ff00+" .. GetCoinTextureString(data.profit) .. "|r")
        end

        totalHeight = totalHeight + rowHeight + 2
    end

    for i = index + 1, #LG.waylaidRows do
        LG.waylaidRows[i]:Hide()
    end

    if index == 0 then
        LG.text:SetText("|cffaaaaaa No price data available. Run an Auctionator scan first.|r")
        LG.content:SetHeight(60)
    else
        LG.content:SetHeight(totalHeight + 50)
    end
    LG.content:SetWidth(580)
end