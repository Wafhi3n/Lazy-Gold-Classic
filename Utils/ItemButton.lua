local LG = LazyGold
LG.ItemButton = LG.ItemButton or {}

LG.ItemButton.pending = LG.ItemButton.pending or {}

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
eventFrame:SetScript("OnEvent", function(_, _, itemID)

    local buttons = LG.ItemButton.pending[itemID]
    if not buttons then return end

    local texture = select(10, GetItemInfo(itemID))
    if not texture then return end

    for _, btn in ipairs(buttons) do
        btn.icon:SetTexture(texture)
    end

    LG.ItemButton.pending[itemID] = nil
    end)

function LG.ItemButton:Create(parent, size, itemID)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(size, size)

    btn.icon = btn:CreateTexture(nil, "ARTWORK")
    btn.icon:SetAllPoints()
    btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    btn.itemID = itemID

    function btn:SetItem(newItemID)
        if not newItemID then
            self.itemID = nil
            self.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
            return
        end
        
        self.itemID = newItemID

        self.icon:SetTexture(nil)

        local texture = select(10, GetItemInfo(newItemID))
        if texture then
            self.icon:SetTexture(texture)
            return
        end

        self.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

        LG.ItemButton.pending[newItemID] = LG.ItemButton.pending[newItemID] or {}
        table.insert(LG.ItemButton.pending[newItemID], self)
    end

    function btn:SetSpell(spellID, iconItemID)
        self.spellID = spellID
        self.itemID = nil

        local texture = iconItemID and select(10, GetItemInfo(iconItemID))
        if texture then
            self.icon:SetTexture(texture)
        else
            self.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        end
    end

    btn:SetItem(itemID)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.itemID)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    btn:RegisterForClicks("AnyUp")
    btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")

    btn:SetScript("OnClick", function(self, button)
        local link = select(2, GetItemInfo(self.itemID))
        if not link then return end

        if HandleModifiedItemClick(link) then
            return
        end
    end)
    
    return btn
end