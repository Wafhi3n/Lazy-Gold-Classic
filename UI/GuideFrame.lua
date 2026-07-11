local LG = LazyGold

function LG:CreateGuideFrame()
    if self.guideFrame then
        self.guideFrame:Show()
        return
    end

    local frame = CreateFrame("Frame", "LazyGoldGuideFrame", UIParent, "BackdropTemplate")
    frame:SetSize(520, 500)
    frame:SetPoint("CENTER")
    frame:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile     = false,
        edgeSize = 16,
        insets   = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    frame:SetBackdropColor(0, 0, 0, 0.92)
    frame:SetBackdropBorderColor(1, 0.82, 0, 1)
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    -- Title bar
    local titleBar = frame:CreateTexture(nil, "BACKGROUND")
    titleBar:SetHeight(28)
    titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
    titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
    titleBar:SetColorTexture(1, 0.82, 0, 0.1)

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -10)
    title:SetText("|cffffff00Lazy Gold Classic — Guide|r")

    -- Close button
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetSize(26, 26)
    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function()
        frame:Hide()
    end)

    -- Scroll frame
    local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -36)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, 12)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(scroll:GetWidth() or 460, 1)
    scroll:SetScrollChild(content)

    -- Guide text
    local text = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -8)
    text:SetWidth(450)
    text:SetJustifyH("LEFT")
    text:SetSpacing(4)

    local guide = [[
|cffffff00GETTING STARTED|r
Before using Lazy Gold Classic, you need price data.
Open Auctionator and run a |cff00ccffFull Scan|r of the Auction House.
This usually takes 2-3 minutes. Prices update automatically
each time you run a scan.

|cffffff00ESSENCE FLIP|r
Essences come in two forms: Lesser and Greater.
3x Lesser Essences can be combined into 1 Greater Essence,
and vice versa. This section shows you which conversion
is currently profitable after the 5% AH cut.

|cff00ff00Green result|r = profitable trade, shows your expected profit.
|cffff4444Red result|r = not profitable at current prices.

|cffffff00ELEMENT FLIP|r
Similar to Essence Flip but for Primal elements.
10x Motes of X combine into 1 Primal X.
Use this section to find profitable Mote/Primal conversions.

|cffffff00GATHERING|r
Shows current Auction House prices for gathered materials
such as herbs, ore, and leather. Use this to quickly
compare which materials are worth farming right now.
Sorted by profit — highest value items appear first.

|cffffff00CRAFTING (PROFESSIONS)|r
Shows all craftable items from your professions with
estimated profit after material costs and the 5% AH cut.

|cff00ff00Green profit|r = item sells for more than it costs to craft.
|cffff4444Red profit|r = crafting costs more than the sell price.

Use the |cffffff00Known|r checkbox to show only recipes your
character knows. |cffffff00Open your profession window first|r
to load your recipes into the filter.

Click any item icon to see the full recipe breakdown
including all reagents and their current prices.

Some recipes have craft cooldowns (Primal Cloth, Transmutes) —
these are shown in |cffff4444red|r if on cooldown or |cff00ff00green|r if ready.
Items requiring a tailoring |cffffff00Specialization|r are marked accordingly.

|cffffff00REPUTATION TURN-INS|r
Lists items that can be turned in for reputation,
sorted by faction. The |cff6ec6ffblue text|r below each item
shows how much reputation you gain per turn-in.
Use this to find the most cost-effective way to
grind reputation with a specific faction.

|cffffff00TIPS|r
- Rescan the AH regularly for accurate prices.
- Resize the window via |cff00ccffFrame Scale|r in Settings or by dragging the bottom-right corner.
- You can move this window and the main window by dragging.
- Use |cff00ccff/lg|r to toggle the main window.
- Right click the minimap icon or use |cff00ccff/lgs|r to open Settings.
- Open your profession windows once to cache your known recipes for the Known filter.
]]

    text:SetText(guide)
    content:SetHeight(text:GetStringHeight() + 20)

    self.guideFrame = frame
end

function LG:ToggleGuideFrame()
    if self.guideFrame and self.guideFrame:IsShown() then
        self.guideFrame:Hide()
    else
        self:CreateGuideFrame()
    end
end