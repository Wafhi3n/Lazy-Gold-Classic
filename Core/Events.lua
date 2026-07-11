local LG = LazyGold

LG.eventFrame = CreateFrame("Frame")
LG.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
LG.eventFrame:RegisterEvent("AUCTION_HOUSE_CLOSED")
LG.eventFrame:RegisterEvent("TRADE_SKILL_SHOW")

LG.eventFrame:SetScript("OnEvent", function(_, event, ...)
    LG:OnEvent(event, ...)
end)

function LG:OnEvent(event, addon)
    if event == "PLAYER_ENTERING_WORLD" then
        if LG.uiCreated then
            LG:Update()
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        if LG.uiCreated then
            LG:Update()
        end
    elseif event == "TRADE_SKILL_SHOW" then
        local profName = GetTradeSkillLine()
        LG:CacheKnownRecipes()
        if LG.CacheCooldowns then LG:CacheCooldowns() end
        if profName then
            print("|cff00ccffLazy Gold:|r Profession |cffffff00" .. profName .. "|r recipes saved!")
        end
    end

    -- Check Auctionator scan complete
    if Auctionator and Auctionator.EventBus then
        local listener = {
            ReceiveEvent = function(self, eventName, eventData)
                if not LG.uiCreated then return end
                if eventName == "get_all_scan_complete" then
                    LG:Update()
                    print("|cff00ccffLazy Gold:|r Prices updated after |cffffff00Auction House|r scan.")
                elseif eventName == "ah_scan_results_update" then
                    LG:Update()
                end
            end
        }
        Auctionator.EventBus:Register(listener, {
            "get_all_scan_complete",
            "ah_scan_results_update",
        })
    end
end