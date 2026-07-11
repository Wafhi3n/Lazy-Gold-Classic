local LG = LazyGold
local ADDON_NAME = "Lazy Gold Classic"

function LG:GetItemCost(itemID)

    itemID = tonumber(itemID)
    if not itemID then
        return 0
    end

    local vendorPrice = LG.VENDOR_ITEMS[itemID]
    if vendorPrice then
        return vendorPrice
    end

    if Auctionator
        and Auctionator.API
        and Auctionator.API.v1
        and Auctionator.API.v1.GetAuctionPriceByItemID
    then
        local ok, ahPrice = pcall(function()
            return Auctionator.API.v1.GetAuctionPriceByItemID(ADDON_NAME, itemID)
        end)

        if ok and ahPrice then
            return ahPrice
        end
    end

    return nil
end