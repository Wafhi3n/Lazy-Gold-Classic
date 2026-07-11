local LG = LazyGold

local popup = nil

local function CreateTextureBorder(frame, r, g, b, a, size)
    r = r or 1; g = g or 0.82; b = b or 0; a = a or 0.8; size = size or 1
    local function makeLine(point1, point2, isHoriz)
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetTexture("Interface\\Buttons\\WHITE8X8")
        t:SetVertexColor(r, g, b, a)
        if isHoriz then t:SetHeight(size) else t:SetWidth(size) end
        t:SetPoint(point1, frame, point1, 0, 0)
        t:SetPoint(point2, frame, point2, 0, 0)
    end
    makeLine("TOPLEFT",    "TOPRIGHT",    true)
    makeLine("BOTTOMLEFT", "BOTTOMRIGHT", true)
    makeLine("TOPLEFT",    "BOTTOMLEFT",  false)
    makeLine("TOPRIGHT",   "BOTTOMRIGHT", false)
end

local function GetOrCreatePopup()
    if popup then return popup end

    local f = CreateFrame("Frame", "LGRecipePopup", UIParent)
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f:Hide()

    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetVertexColor(0.05, 0.05, 0.08, 0.97)

    CreateTextureBorder(f, 1, 0.82, 0, 0.8, 1)

    f:SetScript("OnHide", function()
        if f.ownerBtn then
            f.ownerBtn._popupOpen = false
            f.ownerBtn = nil
        end
    end)

    popup = f
    return f
end

local function HidePopup()
    if popup then popup:Hide() end
end

local origSetTab = LG.SetTab
function LG:SetTab(tab)
    HidePopup()
    if origSetTab then origSetTab(self, tab) end
end

local function AddCountBadge(parent, count)
    if count <= 1 then return end
    local bg = parent:CreateTexture(nil, "OVERLAY")
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetVertexColor(0, 0, 0, 0.85)
    bg:SetSize(18, 14)
    bg:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 2, -2)
    local label = parent:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    label:SetPoint("CENTER", bg, "CENTER", 0, 0)
    label:SetText(count)
end

local ICON_SIZE = 32
local PADDING   = 10
local ROW_GAP   = 6

function LG:ShowRecipePopup(anchorBtn, spellID, recipe)
    local f = GetOrCreatePopup()

    if f:IsShown() and f.ownerBtn == anchorBtn then
        HidePopup()
        return
    end

    f.ownerBtn = anchorBtn

    for _, child in pairs({ f:GetChildren() }) do
        if child ~= f.closeBtn then
            child:Hide()
            child:SetParent(UIParent)
        end
    end

    local reagents      = recipe.reagents      or {}
    local reagentsCount = recipe.reagentsCount or {}
    local numCreated    = recipe.numCreatedItems or 1

    -- Mixology multiplier
    if LG.mixologyEnabled and LG.CLIENT == "VANILLA" and spellID then
        local isAlchemy = (recipe.profession == LG.PROFESSIONS.ALCHEMY.id)
        if isAlchemy then
            local spellName = (GetSpellInfo(spellID) or ""):lower()
            if spellName:find("potion") or spellName:find("elixir") then
                numCreated = math.max(numCreated * 2, 2)
            end
        end
    end

    local totalCost = 0
    local reagentPrices = {}
    for i, itemID in ipairs(reagents) do
        local count = reagentsCount[i] or 1
        local price = LG:GetItemCost(itemID) or 0
        reagentPrices[i] = price > 0 and price or nil
        totalCost = totalCost + price * count
    end

    local sellPrice = LG:GetItemCost(recipe.createdItemID)
    local profit = sellPrice and sellPrice > 0
        and math.floor(sellPrice * numCreated * 0.95 - totalCost)
        or nil

    -- ROW 1
    local row1 = CreateFrame("Frame", nil, f)
    row1:SetPoint("TOPLEFT", f, "TOPLEFT", PADDING, -PADDING)
    row1:SetHeight(ICON_SIZE)

    local createdBtn = LG.ItemButton:Create(row1, ICON_SIZE, recipe.createdItemID)
    createdBtn:SetPoint("LEFT", row1, "LEFT", 0, 0)
    if numCreated > 1 then AddCountBadge(createdBtn, numCreated) end

    -- Recipe item icon (Pattern/Plans/Recipe) if available
    local recipeItemID = LG.RECIPE_ITEMS and LG.RECIPE_ITEMS[spellID]
    local lastIconBtn = createdBtn

    if recipeItemID then
        local recipeBtn = LG.ItemButton:Create(row1, ICON_SIZE, recipeItemID)
        recipeBtn:SetPoint("LEFT", createdBtn, "RIGHT", 4, 0)
        recipeBtn:SetScript("OnClick", function(self, button)
            if IsShiftKeyDown() then
                local link = select(2, GetItemInfo(recipeItemID))
                if link then HandleModifiedItemClick(link) end
            end
        end)
        lastIconBtn = recipeBtn
    end

    local textFrame = CreateFrame("Frame", nil, row1)
    textFrame:SetPoint("LEFT", lastIconBtn, "RIGHT", 8, 0)
    textFrame:SetSize(160, ICON_SIZE)

    local craftText = textFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    craftText:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    craftText:SetPoint("TOPLEFT", textFrame, "TOPLEFT", 0, -4)
    craftText:SetJustifyH("LEFT")

    local profitText = textFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    profitText:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    profitText:SetPoint("TOPLEFT", craftText, "BOTTOMLEFT", 0, -2)
    profitText:SetJustifyH("LEFT")

    if profit ~= nil then
        craftText:SetText("|cffaaaaaacraft:|r  " .. GetCoinTextureString(totalCost))
        local profitColor = profit >= 0 and "|cff00ff00" or "|cffff4444"
        local profitSign  = profit >= 0 and "+" or "-"
        profitText:SetText(
            "|cffaaaaaaprofit:|r  " ..
            profitColor .. profitSign ..
            GetCoinTextureString(math.abs(profit)) .. "|r"
        )
    else
        craftText:SetText("|cffaaaaaa no price data|r")
        profitText:SetText("")
    end

    local numIcons = recipeItemID and 2 or 1
    row1:SetWidth(ICON_SIZE * numIcons + (numIcons * 4) + 160 + 8)

    -- ROW 2
    local row2 = CreateFrame("Frame", nil, f)
    row2:SetPoint("TOPLEFT", row1, "BOTTOMLEFT", 0, -ROW_GAP)
    row2:SetHeight(ICON_SIZE)

    local spellBtn = CreateFrame("Button", nil, row2)
    spellBtn:SetSize(ICON_SIZE, ICON_SIZE)
    spellBtn:SetPoint("LEFT", row2, "LEFT", 0, 0)
    local spellIcon = spellBtn:CreateTexture(nil, "ARTWORK")
    spellIcon:SetAllPoints()
    spellIcon:SetTexture("Interface\\Icons\\INV_Scroll_04")
    spellIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    spellBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(spellID)
        GameTooltip:Show()
    end)
    spellBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local totalWidth = ICON_SIZE + 4
    for i, itemID in ipairs(reagents) do
        local count = reagentsCount[i] or 1
        local btn = LG.ItemButton:Create(row2, ICON_SIZE, itemID)
        btn:SetPoint("LEFT", row2, "LEFT", totalWidth, 0)
        AddCountBadge(btn, count)
        local pricePerUnit = reagentPrices[i]
        btn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. itemID)
            if pricePerUnit then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(
                    "|cff00ccffLazy Gold|r Need: " .. count .. "x | Cost total: " ..
                    GetCoinTextureString(pricePerUnit * count),
                    1, 0.82, 0
                )
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
        totalWidth = totalWidth + ICON_SIZE + 4
    end

    row2:SetWidth(totalWidth)

    local popupWidth  = math.max(row1:GetWidth(), row2:GetWidth()) + PADDING * 2
    local popupHeight = PADDING + ICON_SIZE + ROW_GAP + ICON_SIZE + PADDING

    f:SetSize(popupWidth, popupHeight)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -4)
    f:Show()

    -- Close button
    if not f.closeBtn then
        f.closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        f.closeBtn:SetSize(26, 26)
        f.closeBtn:SetScript("OnClick", function() f:Hide() end)
    end
    f.closeBtn:ClearAllPoints()
    f.closeBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", 4, 4)
    f.closeBtn:Show()

    function LG:HideRecipePopup()
        HidePopup()
    end
end