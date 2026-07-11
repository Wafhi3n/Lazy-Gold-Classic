local LG = LazyGold
LG.essenceRows = LG.essenceRows or {}

function LG:UpdateEssenceFlip()
    if not LG.text or not LG.content or not LG.scroll then return end

    if not Auctionator or not Auctionator.API then
        LG.text:SetText("Auctionator not loaded")
        LG.content:SetHeight(LG.text:GetStringHeight())
        return
    end

    if LG.professionRows then
        for _, row in ipairs(LG.professionRows) do row:Hide() end
    end
    if LG.repturnRows then
        for _, row in pairs(LG.repturnRows) do row:Hide() end
    end
    if LG.elementRows then
        for _, row in pairs(LG.elementRows) do row:Hide() end
    end

    LG.text:SetText("")

    local yOffset   = -10
    local rowHeight = 100
    local iconSize  = 20
    local needsRefresh = false

    for i, e in ipairs(LG.essences) do
        local lesser  = Auctionator.API.v1.GetAuctionPriceByItemID("LG", e.lesser)
        local greater = Auctionator.API.v1.GetAuctionPriceByItemID("LG", e.greater)

        if not LG.essenceRows[i] then
            local row = CreateFrame("Frame", nil, LG.content)
            row:SetSize(560, rowHeight)

            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            if i % 2 == 0 then
                row.bg:SetColorTexture(1, 0.82, 0, 0.05)
            else
                row.bg:SetColorTexture(0, 0, 0, 0)
            end

            row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
            row.title:SetPoint("TOPLEFT", row, "TOPLEFT", 10, -6)
            row.title:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")

            row.lesserBtn = LG.ItemButton:Create(row, iconSize, e.lesser)
            row.lesserBtn:SetPoint("TOPLEFT", row, "TOPLEFT", 10, -24)

            row.lesserText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.lesserText:SetPoint("LEFT", row.lesserBtn, "RIGHT", 6, 0)

            row.greaterBtn = LG.ItemButton:Create(row, iconSize, e.greater)
            row.greaterBtn:SetPoint("TOPLEFT", row.lesserBtn, "BOTTOMLEFT", 0, -6)

            row.greaterText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.greaterText:SetPoint("LEFT", row.greaterBtn, "RIGHT", 6, 0)

            row.resultText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.resultText:SetPoint("TOPLEFT", row.greaterBtn, "BOTTOMLEFT", 0, -6)

            row.line = row:CreateTexture(nil, "BORDER")
            row.line:SetHeight(2)
            row.line:SetPoint("BOTTOMLEFT")
            row.line:SetPoint("BOTTOMRIGHT")
            row.line:SetColorTexture(1, 0.75, 0, 0.6)

            LG.essenceRows[i] = row
        end

        local row = LG.essenceRows[i]
        row:Show()
        row:SetSize(580, rowHeight)
        row.lesserBtn:SetItem(e.lesser)
        row.greaterBtn:SetItem(e.greater)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 0, yOffset)
        row:SetPoint("TOPRIGHT", LG.content, "TOPRIGHT", 0, yOffset)

        row.title:SetText("|cffffff00" .. e.name .. "|r")

        local lesserName  = GetItemInfo(e.lesser)
        local greaterName = GetItemInfo(e.greater)

        -- Request item info but don't schedule refresh here
        if not lesserName then
            GetItemInfo(e.lesser)
            needsRefresh = true
        end
        if not greaterName then
            GetItemInfo(e.greater)
            needsRefresh = true
        end

        local lesserPrice  = lesser  and GetCoinTextureString(lesser)  or "|cff888888—|r"
        local greaterPrice = greater and GetCoinTextureString(greater) or "|cff888888—|r"

        row.lesserText:SetText((lesserName or "...") .. "  " .. lesserPrice)
        row.greaterText:SetText((greaterName or "...") .. "  " .. greaterPrice)

        if lesser and greater then
            local sellGreater = greater * 0.95
            local sellLesser  = lesser  * 0.95
            local diffGreater = sellGreater - lesser * 3
            local diffLesser  = sellLesser  * 3 - greater

            if diffGreater > 0 then
                row.resultText:SetText("|cff00ff003x Lesser -> Greater  +" .. GetCoinTextureString(diffGreater) .. "|r")
            elseif diffLesser > 0 then
                row.resultText:SetText("|cff00ff00Greater -> 3x Lesser  +" .. GetCoinTextureString(diffLesser) .. "|r")
            else
                row.resultText:SetText("|cffff4444Not profitable (AH 5% cut)|r")
            end
        else
            row.resultText:SetText("|cff888888No data|r")
        end

        yOffset = yOffset - rowHeight
    end

    -- Schedule ONE refresh if any item names are missing
    if needsRefresh and C_Timer and not LG._essenceRefreshPending then
        LG._essenceRefreshPending = true
        C_Timer.After(0.5, function()
            LG._essenceRefreshPending = false
            LG:Update()
        end)
    end

    LG.content:SetWidth(580)
    LG.content:SetHeight(-yOffset + 10)
end