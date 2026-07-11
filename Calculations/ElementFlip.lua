local LG = LazyGold

LG.elementRows = LG.elementRows or {}

function LG:UpdateElementFlip()
    if not LG.text or not LG.content or not LG.scroll then return end
    
    if not Auctionator or not Auctionator.API then
        LG.text:SetText("Auctionator not loaded")
        LG.content:SetHeight(LG.text:GetStringHeight())
        return
    end

    if LG.professionRows then
        for _, row in ipairs(LG.professionRows) do
            row:Hide()
        end
    end

    if LG.essenceRows then
        for _, row in pairs(LG.essenceRows) do
            row:Hide()
        end
    end

    if LG.repturnRows then
        for _, row in pairs(LG.repturnRows) do
            row:Hide()
        end
    end

    LG.text:SetText("")

    local yOffset = -10
    local rowHeight = 100
    local iconSize = 20

    for i, e in ipairs(LG.elements) do
        local mote = Auctionator.API.v1.GetAuctionPriceByItemID("LG", e.mote)
        local primal = Auctionator.API.v1.GetAuctionPriceByItemID("LG", e.primal)

        if not LG.elementRows[i] then
            local row = CreateFrame("Frame", nil, LG.content)
            -- row:SetHeight(rowHeight)
            row:SetSize(560, rowHeight)

            -- Background
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()

            if i % 2 == 0 then
                row.bg:SetColorTexture(1, 0.82, 0, 0.05)
            else
                row.bg:SetColorTexture(0, 0, 0, 0)
            end

            -- title
            row.title = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.title:SetPoint("TOPLEFT", row, "TOPLEFT", 35, 0)

            -- Mote
            row.moteBtn = LG.ItemButton:Create(row, iconSize, e.mote)
            row.moteBtn:SetPoint("TOPLEFT", row, "TOPLEFT", 10, -24)

            row.moteText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.moteText:SetPoint("LEFT", row.moteBtn, "RIGHT", 6, 0)

            -- Primal
            row.primalBtn = LG.ItemButton:Create(row, iconSize, e.primal)
            row.primalBtn:SetPoint("TOPLEFT", row.moteBtn, "BOTTOMLEFT", 0, -6)

            row.primalText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.primalText:SetPoint("LEFT", row.primalBtn, "RIGHT", 6, 0)

            -- Result
            row.resultText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.resultText:SetPoint("TOPLEFT", row.primalBtn, "BOTTOMLEFT", 0, -6)

            -- Golden line
            row.line = row:CreateTexture(nil, "BACKGROUND")
            row.line:SetHeight(2)
            -- row.line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 10, 2)
            row.line:SetPoint("BOTTOMLEFT")
            row.line:SetPoint("BOTTOMRIGHT")
            -- row.line:SetWidth(LG.scroll:GetWidth() - 20)
            row.line:SetColorTexture(1, 0.75, 0, 0.6)

            row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
            row.title:SetPoint("TOPLEFT", row, "TOPLEFT", 10, -6)
            row.title:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")

            LG.elementRows[i] = row
        end

        local row = LG.elementRows[i]
        row:Show()
        row:SetSize(LG.scroll:GetWidth() - 20, rowHeight)

        row.moteBtn:SetItem(e.mote)
        row.primalBtn:SetItem(e.primal)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 0, yOffset)
        row:SetPoint("TOPRIGHT", LG.content, "TOPRIGHT", 0, yOffset)

        row.title:SetText("|cffffff00" .. e.name .. "|r")

        local moteName   = GetItemInfo(e.mote)
        local primalName = GetItemInfo(e.primal)

        -- If names not cached yet, request and refresh when ready
        if not moteName then
            GetItemInfo(e.mote)
            if C_Timer then
                C_Timer.After(0.5, function() LG:Update() end)
            end
        end
        if not primalName then
            GetItemInfo(e.primal)
            if C_Timer then
                C_Timer.After(0.5, function() LG:Update() end)
            end
        end

        local motePrice   = mote   and GetCoinTextureString(mote)   or "|cff888888—|r"
        local primalPrice = primal and GetCoinTextureString(primal) or "|cff888888—|r"

        row.moteText:SetText(
            (moteName   or "...") .. "  " .. motePrice
        )
        row.primalText:SetText(
            (primalName or "...") .. "  " .. primalPrice
        )

        if mote and primal then
            local sellPrimal = primal * 0.95
            local sellMote = mote * 0.95

            local diffPrimal = sellPrimal - mote * 10
            local diffMote = sellMote * 10 - primal

            if diffPrimal > 0 then
                row.resultText:SetText(
                    "|cff00ff0010x Mote -> Primal  +" ..
                    GetCoinTextureString(diffPrimal) .. "|r"
                )
            elseif diffMote > 0 then
                row.resultText:SetText(
                    "|cff00ff00Primal -> 10x Mote  +" ..
                    GetCoinTextureString(diffMote) .. "|r"
                )
            else
                row.resultText:SetText(
                    "|cffff4444Not profitable (AH 5% cut)|r"
                )
            end
        else
            row.resultText:SetText("|cff888888No data|r")
        end

        yOffset = yOffset - rowHeight
    end

    LG.content:SetHeight(-yOffset + 10)

end