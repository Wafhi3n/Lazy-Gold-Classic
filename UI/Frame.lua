local LG = LazyGold
function LG:CreateMainFrame()
    if self.frame then return end

    local frame = CreateFrame("Frame", "LazyGoldFrame", UIParent, "BackdropTemplate")
    frame:SetSize(640, 540)
    frame:SetPoint("CENTER")
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = false,
        edgeSize = 16,
        insets = {
            left = 4,
            right = 4,
            top = 4,
            bottom = 4
        }
    })

    frame:SetBackdropColor(0, 0, 0, 0.85)

    frame:SetMovable(true)
    frame:EnableMouse(true)

    frame:RegisterForDrag("LeftButton")

    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    -- Resize handle
    local resizeHandle = CreateFrame("Button", nil, frame)
    resizeHandle:SetSize(16, 16)
    resizeHandle:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
    resizeHandle:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resizeHandle:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resizeHandle:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    local baseWidth  = 640
    local baseHeight = 540
    local aspectRatio = baseWidth / baseHeight  -- 1.185

    resizeHandle:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            self._dragging = true
            self._startX, self._startY = GetCursorPosition()
            self._startScale = LG.db.scale or 1.0
        end
    end)

    resizeHandle:SetScript("OnMouseUp", function(self, button)
        self._dragging = false
    end)

    resizeHandle:SetScript("OnUpdate", function(self)
        if not self._dragging then return end

        local curX, curY = GetCursorPosition()
        local deltaX = (curX - self._startX) / UIParent:GetEffectiveScale()

        -- Calculate new scale based on horizontal drag only
        local newScale = self._startScale + (deltaX / baseWidth)
        newScale = math.max(0.5, math.min(1.5, newScale))

        LG.db.scale = newScale
        LG:ApplySettings()
    end)

    frame:SetScript("OnHide", function()
        if LG.HideRecipePopup then
            LG:HideRecipePopup()
        end
    end)
    
    frame:Hide()
    
    self.frame = frame

    self:ApplySettings()
end