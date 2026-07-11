local LG = LazyGold

function LG:SetTab(tabID)
    if self.currentTab == tabID then return end
    self.currentTab = tabID

    if self.UpdateSortButtonsVisibility then
        self:UpdateSortButtonsVisibility()
    end

    self:Update()

    -- dropdown sync: the modern Menu dropdown reflects its selected radio
    -- automatically; GenerateMenu() refreshes the displayed text when the tab
    -- changes from outside the dropdown itself.
    if self.viewDropdown and self.viewDropdown.GenerateMenu then
        self.viewDropdown:GenerateMenu()
    end
end

function LG:Update()

    self:HideAllRows()

    if LG.professionHeader then
        LG.professionHeader:Hide()
    end

    if LG.gatheringHeader then
        LG.gatheringHeader:Hide()
    end

    if LG.waylaidHeader then
        LG.waylaidHeader:Hide()
    end

    if LG.warEffortHeader then
        LG.warEffortHeader:Hide()
    end

    local tab = self.currentTab

    -- ALWAYS CONTROL SORT BUTTONS HERE (IMPORTANT)
    -- if self.UpdateSortButtonsVisibility then
    --     self:UpdateSortButtonsVisibility()
    --     self:SyncSortButtons()
    -- end

    if tab == LG.TABS.ESSENCE then
        self:UpdateEssenceFlip()
        return
    end

    if tab == LG.TABS.ELEMENT then
        self:UpdateElementFlip()
        return
    end

    if tab == LG.TABS.REPTURN then
        self:UpdateRepTurn()
        return
    end

    if tab == LG.TABS.WAYLAID then
        if self.UpdateWaylaid then
            self:UpdateWaylaid()
        end
        return
    end

    if tab == LG.TABS.WAR_EFFORT then
        if self.UpdateWarEffort then
            self:UpdateWarEffort()
        end
        return
    end

    if LG.GATHERING and LG.GATHERING[tab] then
        self:UpdateGathering(tab)
        return
    end

    self:UpdateProfession(tab)

end