local LG = LazyGold
LG.professionRows = LG.professionRows or {}
LG.gatheringRows = LG.gatheringRows or {}
LG.sortMode = LG.sortMode or "profit" -- profit | alpha | skill
LG.sortAscending = LG.sortAscending or false

function LG:UpdateGatheringHeaderSortState()

    if not self.gatheringHeader then
        return
    end

    local active = "ffffd100"
    local inactive = "ffb8b8b8"

    self.gatheringHeader.nameText:SetText(
        "|c" ..
        (self.sortMode == "alpha" and active or inactive) ..
        "Name" ..
        "|r"
    )

    self.gatheringHeader.profitText:SetText(
        "|c" ..
        (self.sortMode == "profit" and active or inactive) ..
        "Profit" ..
        "|r"
    )

    local header = self.gatheringHeader

    -- header.skillArrow:Hide()
    header.nameArrow:Hide()
    header.profitArrow:Hide()

    local activeArrow

    if self.sortMode == "alpha" then
        activeArrow = header.nameArrow
    elseif self.sortMode == "profit" then
        activeArrow = header.profitArrow
    end

    if activeArrow then
        activeArrow:SetTexture(
            self.sortAscending
            and "Interface\\ChatFrame\\UI-ChatIcon-ScrollUp-Up"
            or "Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up"
        )

        activeArrow:SetSize(30, 30)
        activeArrow:SetDesaturated(false)
        activeArrow:SetAlpha(0.9)
        activeArrow:Show()
    end
end

function LG:UpdateGathering(professionID)
    if not LG.text or not LG.content or not LG.scroll then return end

    local list = {}
    if LG.essenceRows then
        for _, row in pairs(LG.essenceRows) do
            row:Hide()
        end
    end

    if LG.elementRows then
        for _, row in pairs(LG.elementRows) do
            row:Hide()
        end
    end

    if LG.repturnRows then
        for _, row in pairs(LG.repturnRows) do
            row:Hide()
        end
    end

    if not LG.GATHERING or not LG.GATHERING[professionID] then
      return
    end

    for _, row in pairs(LG.gatheringRows) do
        row:Hide()
    end

    LG.text:SetText("")

    if not LG.gatheringHeader then
        local headerHeight = 28

        local header = CreateFrame("Frame", nil, LG.content)
        header:SetHeight(headerHeight)

        header:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 10, -5)
        header:SetPoint("TOPRIGHT", LG.content, "TOPRIGHT", -10, -5)

        -- NAME
        header.nameBtn = CreateFrame("Button", nil, header)
        header.nameBtn:SetSize(140, headerHeight)
        header.nameBtn:SetPoint("LEFT", header, "LEFT", 10, 0)

        header.nameText = header.nameBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        header.nameText:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
        header.nameText:SetPoint("CENTER")

        header.nameBtn:SetScript("OnClick", function()
            LG.SetSortMode("alpha")
        end)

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

        header.profitBtn:SetScript("OnClick", function()
            LG.SetSortMode("profit")
        end)

        header.profitArrow = header.profitBtn:CreateTexture(nil, "OVERLAY")
        header.profitArrow:SetSize(20, 20)
        header.profitArrow:SetPoint("LEFT", header.profitText, "RIGHT", 2, 0)
        header.profitArrow:Hide()

        -- SEPARATOR LINE
        header.line = header:CreateTexture(nil, "BORDER")
        header.line:SetHeight(1)
        header.line:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
        header.line:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
        header.line:SetColorTexture(1, 0.82, 0, 0.25)

        LG.gatheringHeader = header
    end

    LG.gatheringHeader:Show()
    LG:UpdateGatheringHeaderSortState()

    local mode = LG.sortMode
    local asc = LG.sortAscending

    local items = LG.GATHERING[professionID]
    if not items then return end

    for _, data in ipairs(items) do

        local price = Auctionator.API.v1.GetAuctionPriceByItemID("LG", data.itemID)

        if price then
            table.insert(list, {
                itemID = data.itemID,
                name = data.name,
                profit = price,
            })
        end
    end

    if mode == "profit" then

        table.sort(list, function(a, b)

            if asc then
                return a.profit < b.profit
            else
                return a.profit > b.profit
            end
        end)

    elseif mode == "alpha" then

        table.sort(list, function(a, b)

            if asc then
                return a.name < b.name
            else
                return a.name > b.name
            end
        end)
    end

    local yOffset = -10
    local rowHeight = 28
    local index = 0

    for _, data in ipairs(list) do
        if data.profit and data.itemID then
            index = index + 1

            if not LG.gatheringRows[index] then
                local row = CreateFrame("Frame", nil, LG.content)
                row:SetHeight(rowHeight)
                row:SetWidth(560)

                row.itemBtn = LG.ItemButton:Create(row, 20, 0)
                row.itemBtn:SetPoint("LEFT", row, "LEFT", 10, 0)

                row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                row.nameText:SetPoint("LEFT", row.itemBtn, "RIGHT", 10, 0)
                row.nameText:SetPoint("RIGHT", row, "RIGHT", -170, 0)
                row.nameText:SetJustifyH("LEFT")

                row.moneyText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                row.moneyText:SetPoint("RIGHT", row, "RIGHT", -10, 0)
                row.moneyText:SetWidth(150)
                row.moneyText:SetJustifyH("RIGHT")

                row.bg = row:CreateTexture(nil, "BACKGROUND")
                row.bg:SetAllPoints()
                if index % 2 == 0 then
                    row.bg:SetColorTexture(1, 0.82, 0, 0.07)
                else
                    row.bg:SetColorTexture(0, 0, 0, 0)
                end

                row.separatorbottom = row:CreateTexture(nil, "BORDER")
                row.separatorbottom:SetHeight(1)
                row.separatorbottom:SetPoint("BOTTOMLEFT")
                row.separatorbottom:SetPoint("BOTTOMRIGHT")
                row.separatorbottom:SetColorTexture(1,1,1,0.10)

                row.separatortop = row:CreateTexture(nil, "BORDER")
                row.separatortop:SetHeight(1)
                row.separatortop:SetPoint("TOPLEFT")
                row.separatortop:SetPoint("TOPRIGHT")
                row.separatortop:SetColorTexture(1,1,1,0.10)

                if index % 2 == 0 then
                    row.separatorbottom:Show()
                    row.separatortop:Show()
                else
                    row.separatorbottom:Hide()
                    row.separatortop:Hide()
                end

                LG.gatheringRows[index] = row
            end

            local row = LG.gatheringRows[index]
            
            row:Show()

            row:ClearAllPoints()

            row.itemBtn:SetItem(data.itemID)
            row.nameText:SetText(data.name)

            row.moneyText:SetText(
                "|cff00ff00+" .. GetCoinTextureString(data.profit) .. "|r"
            )

            if index == 1 then
                row:SetPoint("TOPLEFT", LG.gatheringHeader, "BOTTOMLEFT", 0, -6)
            else
                row:SetPoint("TOPLEFT", LG.gatheringRows[index - 1], "BOTTOMLEFT", 0, -2)
            end
        end
    end



    for i = index + 1, #LG.gatheringRows do
        LG.gatheringRows[i]:Hide()
    end

    LG.content:SetHeight(index * (rowHeight + 2) + 50)
    LG.content:SetWidth(580)
end