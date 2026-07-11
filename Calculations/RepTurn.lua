local LG = LazyGold

LG.repturnRows = LG.repturnRows or {}

function LG:UpdateRepTurn()

    if not Auctionator or not Auctionator.API then
        LG.text:SetText("Auctionator not loaded")
        LG.content:SetHeight(LG.text:GetStringHeight())
        return
    end

    if LG.professionRows then
        for _, row in pairs(LG.professionRows) do row:Hide() end
    end
    if LG.essenceRows then
        for _, row in pairs(LG.essenceRows) do row:Hide() end
    end
    if LG.elementRows then
        for _, row in pairs(LG.elementRows) do row:Hide() end
    end

    LG.text:SetText("")

    local yOffset    = -10
    local rowHeight  = 40
    local headerHeight = 28
    local iconSize   = 24
    local index      = 0

    for fi, faction in ipairs(LG.reputation) do

        -- Faction header
        index = index + 1

        if not LG.repturnRows[index] then
            local row = CreateFrame("Frame", nil, LG.content)
            row:SetHeight(headerHeight)

            -- Header background
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            row.bg:SetColorTexture(1, 0.82, 0, 0.08)

            -- Header separator top
            row.lineTop = row:CreateTexture(nil, "BORDER")
            row.lineTop:SetHeight(2)
            row.lineTop:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
            row.lineTop:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
            row.lineTop:SetColorTexture(1, 0.75, 0, 0.6)

            row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
            row.title:SetPoint("LEFT", row, "LEFT", 10, 0)

            LG.repturnRows[index] = row
        end

        local headerRow = LG.repturnRows[index]
        headerRow:Show()
        headerRow:ClearAllPoints()
        headerRow:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 0, yOffset)
        headerRow:SetPoint("TOPRIGHT", LG.content, "TOPRIGHT", 0, yOffset)
        headerRow:SetHeight(headerHeight)
        headerRow.title:SetText("|cffffff00" .. faction.name .. "|r")

        yOffset = yOffset - headerHeight

        -- Items
        local itemIndex = 0
        for _, item in ipairs(faction.items) do

            local price = Auctionator.API.v1.GetAuctionPriceByItemID("LG", item.itemID)

            if price then
                itemIndex = itemIndex + 1
                index = index + 1

                if not LG.repturnRows[index] then
                    local row = CreateFrame("Frame", nil, LG.content)
                    row:SetHeight(rowHeight)

                    -- Alternating background
                    row.bg = row:CreateTexture(nil, "BACKGROUND")
                    row.bg:SetAllPoints()

                    -- Item icon
                    row.itemBtn = LG.ItemButton:Create(row, iconSize, 0)
                    row.itemBtn:SetPoint("LEFT", row, "LEFT", 10, 4)

                    -- Item name
                    row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                    row.nameText:SetPoint("TOPLEFT", row.itemBtn, "TOPRIGHT", 6, -2)

                    -- Rep hint (sky blue)
                    row.repText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    row.repText:SetPoint("TOPLEFT", row.nameText, "BOTTOMLEFT", 0, -2)
                    row.repText:SetPoint("RIGHT", row, "RIGHT", -160, 0)
                    row.repText:SetJustifyH("LEFT")
                    row.repText:SetWordWrap(false)

                    -- Price
                    row.moneyText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                    row.moneyText:SetPoint("RIGHT", row, "RIGHT", -10, 0)
                    row.moneyText:SetWidth(150)
                    row.moneyText:SetJustifyH("RIGHT")

                    -- Bottom separator
                    row.line = row:CreateTexture(nil, "BORDER")
                    row.line:SetHeight(1)
                    row.line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
                    row.line:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
                    row.line:SetColorTexture(1, 1, 1, 0.06)

                    LG.repturnRows[index] = row
                end

                local row = LG.repturnRows[index]
                row:Show()
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 0, yOffset)
                row:SetPoint("TOPRIGHT", LG.content, "TOPRIGHT", 0, yOffset)
                row:SetHeight(rowHeight)

                -- Alternating background
                if itemIndex % 2 == 0 then
                    row.bg:SetColorTexture(1, 0.82, 0, 0.05)
                else
                    row.bg:SetColorTexture(0, 0, 0, 0)
                end

                row.itemBtn:SetItem(item.itemID)
                row.nameText:SetText(item.name)

                -- Rep hint in sky blue
                if item.rep then
                    row.repText:SetText("|cff6ec6ff" .. item.rep .. "|r")
                    row.repText:Show()
                else
                    row.repText:Hide()
                end

                row.moneyText:SetText(
                    "|cff00ff00+" .. GetCoinTextureString(price) .. "|r"
                )

                yOffset = yOffset - rowHeight
            end
        end

        yOffset = yOffset - 4
    end

    -- Hide unused rows
    for i = index + 1, #LG.repturnRows do
        LG.repturnRows[i]:Hide()
    end

    LG.content:SetHeight(-yOffset + 10)
end