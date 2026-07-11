LazyGold = {}
local LG = LazyGold

LG.name = "LazyGoldClassic"

-- Detect client version
local _, _, _, tocVersion = GetBuildInfo()
if tocVersion >= 20000 then
    LG.CLIENT = "TBC"
elseif tocVersion < 20000 then
    -- LG.CLIENT = "SOD"
-- else
    LG.CLIENT = "VANILLA"
end

LG.TABS = {
    ESSENCE = "ESSENCE",
    MINING  = "MINING",
    ELEMENT = "ELEMENT",
    REPTURN = "REPTURN",
    WAYLAID = "WAYLAID",
    WAR_EFFORT = "WAR_EFFORT",
}

LG.currentTab = LG.TABS.ESSENCE
LG.filterMyProfessions = false
LG.mixologyEnabled = false
LG.expansionFilter = "ALL"
LG.sortMode = "profit"
LG.sortAscending = false

-- Placeholder functions (overridden by their respective files)
function LG:UpdateProfession(tab) end
function LG:UpdateEssenceFlip() end
function LG:UpdateGathering() end
function LG:UpdateElementFlip() end
function LG:UpdateRepTurn() end
function LG:CalculateCraftProfit(recipe) return 0 end

LG.addonEventFrame = CreateFrame("Frame")
LG.addonEventFrame:RegisterEvent("ADDON_LOADED")

LG.addonEventFrame:SetScript("OnEvent", function(self, event, name)
    if name == "LazyGoldClassic" then
        LG:InitAddon()
    end
end)

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    LG:CacheKnownRecipes()
    LG:PrintStartupMessage()
end)

function LG:Init()
    -- SavedVariables are available here
    LazyGoldDB = LazyGoldDB or {}
    LazyGoldDB.minimap = LazyGoldDB.minimap or {}

    -- Link db FIRST before setting defaults
    LG.db = LazyGoldDB

    -- Set defaults only if not already saved
    LG.db.scale        = LG.db.scale        or 1.0
    LG.db.alpha        = LG.db.alpha        or 0.85
    LG.db.bgR          = LG.db.bgR          or 0
    LG.db.bgG          = LG.db.bgG          or 0
    LG.db.bgB          = LG.db.bgB          or 0
    LG.db.bgColor      = LG.db.bgColor      or { r = 0, g = 0, b = 0 }
    LG.db.colorPreset  = LG.db.colorPreset  or "Default Dark"
    LG.db.borderStyle  = LG.db.borderStyle  or "Interface\\Tooltips\\UI-Tooltip-Border"
    LG.db.borderSize   = LG.db.borderSize   or 16
    LG.db.borderR      = LG.db.borderR      or 1.0
    LG.db.borderG      = LG.db.borderG      or 0.82
    LG.db.borderB      = LG.db.borderB      or 0.0
    LG.db.borderColor  = LG.db.borderColor  or { r = 1, g = 0.82, b = 0 }
    LG.db.knownRecipes = LG.db.knownRecipes or {}

    -- Link knownRecipes to db so it persists
    LG.knownRecipes = LG.db.knownRecipes

    LG.db.cooldowns = LG.db.cooldowns or {}
end

function LG:InitAddon()
    self:Init()
    self:CreateMainFrame()
    self:CreateUI()
    if LG.CreateSettingsPanel then
        self:CreateSettingsPanel()
    end
    self:SetTab(self.TABS.ESSENCE)
end

function LG:PrintStartupMessage()
    local gold   = "|cffffd100"
    local green  = "|cff00ff00"
    local blue   = "|cff00ccff"
    local gray   = "|cffaaaaaa"
    local r      = "|r"

    print(gold .. "Lazy Gold Classic " .. green .. "loaded!" .. r)
    print(blue .. "  /lg" .. r .. "             — open / hide")
    print(blue .. "  /lgs" .. r .. "           — settings")
    print(blue .. "  Minimap" .. r .. "    — left click open, right click settings")
end