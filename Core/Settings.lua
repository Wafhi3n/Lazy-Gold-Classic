local LG = LazyGold

-- Default values
LG.DEFAULTS = {
    scale       = 1.0,
    alpha       = 0.85,
    bgColor     = { r = 0, g = 0, b = 0 },
    borderStyle = "Interface\\Tooltips\\UI-Tooltip-Border",
    borderSize  = 16,
    borderColor = { r = 1, g = 0.82, b = 0 },
}

function LG:ApplySettings()
    if not self.frame then return end

    -- Sync bgColor from individual R/G/B values
    self.db.bgColor = {
        r = self.db.bgR or LG.DEFAULTS.bgColor.r,
        g = self.db.bgG or LG.DEFAULTS.bgColor.g,
        b = self.db.bgB or LG.DEFAULTS.bgColor.b,
    }

    -- Sync borderColor from individual R/G/B values
    self.db.borderColor = {
        r = self.db.borderR or LG.DEFAULTS.borderColor.r,
        g = self.db.borderG or LG.DEFAULTS.borderColor.g,
        b = self.db.borderB or LG.DEFAULTS.borderColor.b,
    }

    -- Scale
    self.frame:SetScale(self.db.scale or LG.DEFAULTS.scale)

    -- Border style
    local borderStyle = self.db.borderStyle or LG.DEFAULTS.borderStyle
    local borderSize  = self.db.borderSize  or LG.DEFAULTS.borderSize

    local needsBackdropUpdate =
        self._lastBorderStyle ~= borderStyle or
        self._lastBorderSize  ~= borderSize

    if self.frame.SetBackdrop then
        if needsBackdropUpdate then
            self.frame:SetBackdrop({
                bgFile   = "Interface\\Buttons\\WHITE8X8",
                edgeFile = borderStyle,
                tile     = false,
                edgeSize = borderSize,
                insets   = { left = 4, right = 4, top = 4, bottom = 4 }
            })
            self._lastBorderStyle = borderStyle
            self._lastBorderSize  = borderSize
        end

        -- Background color
        local bg = self.db.bgColor
        self.frame:SetBackdropColor(
            bg.r,
            bg.g,
            bg.b,
            self.db.alpha or LG.DEFAULTS.alpha
        )

        -- Border color
        local bc = self.db.borderColor
        self.frame:SetBackdropBorderColor(bc.r, bc.g, bc.b, 1)
    end
end

function LG:ResetSettings()
    self.db.scale        = LG.DEFAULTS.scale
    self.db.alpha        = LG.DEFAULTS.alpha
    self.db.bgR          = LG.DEFAULTS.bgColor.r
    self.db.bgG          = LG.DEFAULTS.bgColor.g
    self.db.bgB          = LG.DEFAULTS.bgColor.b
    self.db.borderR      = LG.DEFAULTS.borderColor.r
    self.db.borderG      = LG.DEFAULTS.borderColor.g
    self.db.borderB      = LG.DEFAULTS.borderColor.b
    self.db.borderSize   = LG.DEFAULTS.borderSize
    self.db.borderStyle  = LG.DEFAULTS.borderStyle
    self.db.colorPreset  = "Default Dark"
    self.db.borderColor  = LG.DEFAULTS.borderColor
    self:ApplySettings()
end