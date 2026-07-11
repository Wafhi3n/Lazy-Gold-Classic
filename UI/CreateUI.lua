local LG = LazyGold

function LG:CreateUI()
    if self.uiCreated then return end
    self.uiCreated = true

    -- Dropdown with categories (modern taint-safe Menu API)
    self.viewDropdown = CreateFrame("DropdownButton", "LGViewDropdown", LG.frame, "WowStyle1DropdownTemplate")
    self.viewDropdown:SetWidth(180)
    self.viewDropdown:SetPoint("TOPLEFT", self.frame, 15, -16)
    self.viewDropdown:SetDefaultText("Essence Flip")

    -- Gathering professions
    local gatheringProfs = {}
    local craftingProfs  = {}

    for _, prof in pairs(LG.PROFESSIONS) do
        if LG.GATHERING and LG.GATHERING[prof.id] then
            table.insert(gatheringProfs, prof)
        else
            table.insert(craftingProfs, prof)
        end
    end

    table.sort(gatheringProfs, function(a, b) return a.name < b.name end)
    table.sort(craftingProfs,  function(a, b) return a.name < b.name end)

    self.viewDropdown:SetupMenu(function(dropdown, rootDescription)
        local function isSelected(value) return LG.currentTab == value end
        local function setSelected(value) LG:SetTab(value) end

        rootDescription:CreateTitle("-- Flip --")
        rootDescription:CreateRadio("Essence Flip", isSelected, setSelected, LG.TABS.ESSENCE)
        rootDescription:CreateRadio("Element Flip", isSelected, setSelected, LG.TABS.ELEMENT)

        rootDescription:CreateTitle("-- Reputation --")
        rootDescription:CreateRadio("Reputation Turn-Ins", isSelected, setSelected, LG.TABS.REPTURN)

        rootDescription:CreateTitle("-- Gathering --")
        for _, prof in ipairs(gatheringProfs) do
            rootDescription:CreateRadio(prof.name, isSelected, setSelected, prof.id)
        end

        rootDescription:CreateTitle("-- Crafting --")
        for _, prof in ipairs(craftingProfs) do
            rootDescription:CreateRadio(prof.name, isSelected, setSelected, prof.id)
        end
    end)

    self.viewDropdown:GenerateMenu()

    -- sorting
    LG.sortButtons = LG.sortButtons or {}
    LG.sortMode = LG.sortMode or "profit"

    local function SetSortMode(mode)

        if LG.sortMode == mode then
            LG.sortAscending = not LG.sortAscending
        else
            LG.sortMode = mode

            if mode == "profit" then
                LG.sortAscending = false
            else
                LG.sortAscending = true
            end
        end

        LG:Update()

        if LG.UpdateProfessionHeaderSortState then
            LG:UpdateProfessionHeaderSortState()
        end
        if LG.UpdateGatheringHeaderSortState then
            LG:UpdateGatheringHeaderSortState()
        end
    end

    LG.SetSortMode = SetSortMode

    function LG:HideAllRows()

        local function hide(list)
            if not list then return end
            for _, row in pairs(list) do
                if row then
                    row:Hide()
                end
            end
        end

        hide(self.professionRows)
        hide(self.gatheringRows)
        hide(self.essenceRows)
        hide(self.elementRows)
        hide(self.repturnRows)
    end

    -- scroll
    LG.scroll = CreateFrame("ScrollFrame", "LGMainScrollFrame", LG.frame, "UIPanelScrollFrameTemplate")
    LG.scroll:SetPoint("TOPLEFT", 10, -70)
    LG.scroll:SetPoint("BOTTOMRIGHT", -35, 15)

    LG.scrollBar = _G["LGMainScrollFrameScrollBar"]


    LG.content = CreateFrame("Frame", nil, LG.scroll)
    LG.content:SetSize(1, 1)
    LG.content:EnableMouse(false)
    LG.scroll:SetScrollChild(LG.content)

    -- text
    LG.text = LG.content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    LG.text:SetPoint("TOPLEFT", LG.content, "TOPLEFT", 30, -25)

    LG.text:SetJustifyH("LEFT")
    LG.text:SetJustifyV("TOP")
    LG.text:SetWordWrap(true)

    C_Timer.After(0, function()
        LG.text:SetWidth(LG.scroll:GetWidth() - 16)
    end)

    -- toggle
    function LG:Toggle()
        if LG.frame:IsShown() then
            LG.frame:Hide()
        else
            LG.frame:Show()
            LG:SetTab(LG.currentTab)
        end
    end

    -- close button
    LG.toggle = CreateFrame("Button", nil, LG.frame, "UIPanelCloseButton")
    LG.toggle:SetSize(40, 40)
    LG.toggle:SetPoint("TOPRIGHT", 5.5, 5.5)

    LG.toggle:SetScript("OnClick", function()
        LG:Toggle()
    end)

    LG.toggle:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, -2)
        GameTooltip:SetText("Close")
        GameTooltip:AddLine("Hide window", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)

    LG.toggle:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- refresh button
    LG.refresh = CreateFrame("Button", nil, LG.frame)
    LG.refresh:SetSize(20, 20)
    LG.refresh:SetPoint("RIGHT", LG.toggle, "LEFT", 5, 0)
    LG.refresh.tex = LG.refresh:CreateTexture(nil, "ARTWORK")
    LG.refresh.tex:SetAllPoints()
    LG.refresh.tex:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    LG.refresh:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    LG.refresh:SetScript("OnClick", function()
        LG:Update()
    end)

    LG.refresh:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 8)
        GameTooltip:SetText("Refresh")
        GameTooltip:AddLine("Update data", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)

    LG.refresh:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Settings button
    LG.settingsBtn = CreateFrame("Button", nil, LG.frame)
    LG.settingsBtn:SetSize(20, 20)
    LG.settingsBtn:SetPoint("RIGHT", LG.refresh, "LEFT", -2, 0)

    LG.settingsBtn.tex = LG.settingsBtn:CreateTexture(nil, "ARTWORK")
    LG.settingsBtn.tex:SetAllPoints()
    LG.settingsBtn.tex:SetTexture("Interface\\Buttons\\UI-OptionsButton")

    LG.settingsBtn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")

    LG.settingsBtn:SetScript("OnClick", function()
        if LG.settingsCategory then
            Settings.OpenToCategory(LG.settingsCategory.ID)
        end
    end)

    LG.settingsBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 8)
        GameTooltip:SetText("Settings")
        GameTooltip:AddLine("Open addon settings", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)

    LG.settingsBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Guide button
    LG.guideBtn = CreateFrame("Button", nil, LG.frame)
    LG.guideBtn:SetSize(20, 20)
    LG.guideBtn:SetPoint("RIGHT", LG.settingsBtn, "LEFT", -2, 0)
    LG.guideBtn:SetText("|cffffff00?|r")
    local btnFont = LG.guideBtn:GetFontString()
    btnFont:SetFont(STANDARD_TEXT_FONT, 20, "OUTLINE")

    LG.guideBtn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")

    LG.guideBtn:SetScript("OnClick", function()
        LG:ToggleGuideFrame()
    end)

    LG.guideBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 8)
        GameTooltip:SetText("Guide")
        GameTooltip:AddLine("How to use Lazy Gold Classic", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)

    LG.guideBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- ESC close support
    LG.frame:SetClampedToScreen(true)

    LG.frame:SetScript("OnKeyDown", function(self, key)
        if key == "ESCAPE" then
            self:Hide()
        end
    end)
    LG.frame:SetPropagateKeyboardInput(true)

    -- slash command
    SLASH_LAZYGOLD1 = "/lg"
    SlashCmdList["LAZYGOLD"] = function(msg)
        if msg == "Refresh" then
            LG:Update()
        else
            if LG.frame:IsShown() then
                LG.frame:Hide()
            else
                LG.frame:Show()
                LG:Update()
            end
        end
    end

    -- minimap
    local LDB = LibStub("LibDataBroker-1.1")
    local icon = LibStub("LibDBIcon-1.0")

    LG.dataObj = LDB:NewDataObject("LazyGoldClassic", {
        type = "launcher",
        text = "Lazy Gold Classic",
        icon = "Interface\\Icons\\INV_Misc_Coin_01",

        OnClick = function(_, button)
            if button == "LeftButton" then
                LG:Toggle()
            elseif button == "RightButton" then
                if LG.settingsCategory then
                    Settings.OpenToCategory(LG.settingsCategory.ID)
                end
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("|cffffffffLazy Gold Classic|r")
            tooltip:AddLine("|cffff8000Left click:|r |cffccccccshow / hide|r")
            tooltip:AddLine("|cffff8000Right click:|r |cffccccccsettings|r")
        end,
    })

    -- Register minimap icon
    LibStub("LibDBIcon-1.0"):Register(
        "LazyGoldClassic",
        LG.dataObj,
        LazyGoldDB.minimap
    )

    -- Title
    LG.titleFrame = CreateFrame("Frame", nil, LG.frame)
    LG.titleFrame:SetPoint("TOP", 0, 0)
    LG.titleFrame:SetSize(410, 56)

    local banner = LG.titleFrame:CreateTexture(nil, "ARTWORK")
    banner:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Gold-Header")
    banner:SetSize(410, 76)
    banner:SetPoint("TOP", 0, 14)

    LG.title = LG.titleFrame:CreateFontString(nil, "OVERLAY")
    LG.title:SetFont("Fonts\\FRIZQT__.TTF", 20, "")
    LG.title:SetPoint("TOP", 0, 0)
    LG.title:SetText("|cffffd100Lazy Gold|r")
    LG.title:SetShadowOffset(1, -1)
    LG.title:SetShadowColor(0, 0, 0, 1)

    local coinLeft = LG.titleFrame:CreateTexture(nil, "OVERLAY")
    coinLeft:SetSize(20, 20)
    coinLeft:SetPoint("RIGHT", LG.title, "LEFT", -6, 0)
    coinLeft:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    coinLeft:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local coinRight = LG.titleFrame:CreateTexture(nil, "OVERLAY")
    coinRight:SetSize(20, 20)
    coinRight:SetPoint("LEFT", LG.title, "RIGHT", 6, 0)
    coinRight:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    coinRight:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end