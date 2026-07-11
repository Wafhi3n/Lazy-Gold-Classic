local LG = LazyGold

local function CreateTextureBorder(frame, r, g, b, a, size)
    r = r or 1; g = g or 0.82; b = b or 0; a = a or 1; size = size or 1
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

function LG:CreateGuideFrame()
    if self.guideFrame then
        self.guideFrame:Show()
        return
    end

    local frame = CreateFrame("Frame", "LazyGoldGuideFrame", UIParent)
    frame:SetSize(520, 500)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    -- Background
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetVertexColor(0, 0, 0, 0.92)

    -- Border
    CreateTextureBorder(frame, 1, 0.82, 0, 1, 1)

    -- Title bar background
    local titleBar = frame:CreateTexture(nil, "BACKGROUND")
    titleBar:SetHeight(28)
    titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
    titleBar:SetTexture("Interface\\Buttons\\WHITE8X8")
    titleBar:SetVertexColor(1, 0.82, 0, 0.1)

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -10)
    title:SetText("|cffffff00Lazy Gold Classic — Guide|r")

    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetSize(26, 26)
    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    closeBtn:SetScript("OnClick", function() frame:Hide() end)

    local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -36)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, 12)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(scroll:GetWidth() or 460, 1)
    scroll:SetScrollChild(content)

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
 
Some recipes have craft cooldowns (Transmutes) —
these are shown in |cffff4444red|r if on cooldown or |cff00ff00green|r if ready.

|cffffff00MIXOLOGY (Season of Discovery)|r
If you have the |cff00ccffMixology|r Alchemy specialization,
enable the |cffffff00Mixology|r checkbox when viewing Alchemy
recipes to calculate profit assuming minimum 2x yield.

|cffff4444Applies to Potions and Elixirs only.|r
Transmutes and other recipes are not affected.

Open your Alchemy window and use the Mixology
checkbox to see updated profit calculations.
 
|cffffff00WAYLAID SUPPLIES (Season of Discovery)|r
Shows crafting profit for all items needed to fill
|cff00ccffWaylaid Supplies|r crates in Season of Discovery.
Turning in filled crates earns reputation with
|cffffff00Azeroth Commerce Authority|r (Alliance) or
|cffffff00Durotar Supply & Logistics|r (Horde).
 
Items are sorted by profit by default — craft what's
most profitable and sell on the AH or use to fill crates.
 
Use the |cffffff00Known|r checkbox to filter to recipes
your character knows.
 
|cffffff00WAR EFFORT (Season of Discovery)|r
Shows crafting profit for items requested during the
|cff00ccffSeason of Discovery War Effort|r.

Players can turn in required supplies to earn
|cff2459ffAlliance Commendation Signets|r or
|cffff2020Horde Commendation Signets|r, which can be
exchanged for valuable rewards, including consumable
world buffs.

Demand for War Effort turn-in items can be very high,
making them some of the most profitable crafts.

Use the |cffffff00Known|r checkbox to filter to recipes
your character knows.
 
|cffffff00TIPS|r
- Rescan the AH regularly for accurate prices.
- You can move this window and the main window by dragging.
- Use |cff00ccff/lg|r to toggle the main window.
- Open your profession windows once to cache your known recipes.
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