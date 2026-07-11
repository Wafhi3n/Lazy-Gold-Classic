local LG = LazyGold

function LG:CreateSettingsPanel()

    local category, layout = Settings.RegisterVerticalLayoutCategory("Lazy Gold Classic")

    -- Transparency
    local alphaSetting = Settings.RegisterAddOnSetting(
        category,
        "LGAlpha",
        "alpha",
        LG.db,
        "number",
        "Frame Transparency",
        LG.DEFAULTS.alpha
    )

    local alphaOptions = Settings.CreateSliderOptions(0.1, 1.0, 0.05)
    alphaOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value)
            return math.floor(value * 100) .. "%"
        end
    )

    Settings.CreateSlider(
        category,
        alphaSetting,
        alphaOptions,
        "Controls the transparency of the main frame"
    )

    alphaSetting:SetValueChangedCallback(function(_, value)
        LG.db.alpha = value
        LG:ApplySettings()
    end)

    -- Scaling
    local scaleSetting = Settings.RegisterAddOnSetting(
        category,
        "LGScale",
        "scale",
        LG.db,
        "number",
        "Frame Scale",
        LG.DEFAULTS.scale
    )

    local scaleOptions = Settings.CreateSliderOptions(0.5, 1.5, 0.05)
    scaleOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value)
            return math.floor(value * 100) .. "%"
        end
    )

    Settings.CreateSlider(
        category,
        scaleSetting,
        scaleOptions,
        "Controls the scale of the main frame"
    )

    scaleSetting:SetValueChangedCallback(function(_, value)
        LG.db.scale = value
        LG:ApplySettings()
    end)

    -- Background Color Themes
    local presets = {
        { name = "Default Dark",    r = 0.00, g = 0.00, b = 0.00 },

        -- WoW-like themes
        { name = "Arcane",          r = 0.12, g = 0.05, b = 0.30 },
        { name = "Fel Green",       r = 0.00, g = 0.22, b = 0.08 },
        { name = "Holy Gold",       r = 0.25, g = 0.18, b = 0.02 },
        { name = "Blood Knight",    r = 0.28, g = 0.03, b = 0.03 },
        { name = "Frost",           r = 0.05, g = 0.15, b = 0.25 },
        { name = "Shadow",          r = 0.08, g = 0.00, b = 0.12 },
        { name = "Paladin",         r = 0.96, g = 0.55, b = 0.73 },

        -- Modern UI themes
        { name = "Carbon",          r = 0.08, g = 0.08, b = 0.09 },
        { name = "Slate Blue",      r = 0.08, g = 0.12, b = 0.22 },
        { name = "Deep Emerald",    r = 0.02, g = 0.18, b = 0.12 },
        { name = "Burgundy",        r = 0.20, g = 0.04, b = 0.08 },
        { name = "Copper",          r = 0.22, g = 0.10, b = 0.03 },

        -- Stylish accents
        { name = "Cyber Blue",      r = 0.00, g = 0.18, b = 0.35 },
        { name = "Neon Violet",     r = 0.18, g = 0.05, b = 0.35 },
        { name = "Ruby",            r = 0.30, g = 0.02, b = 0.08 },
        { name = "Jade",            r = 0.02, g = 0.22, b = 0.15 },
        { name = "Obsidian",        r = 0.03, g = 0.03, b = 0.05 },
    }

    -- Flag to prevent slider callbacks firing during preset selection
    local updatingFromPreset = false

    -- Dropdown (registered first but callback set later)
    local colorPresetSetting = Settings.RegisterAddOnSetting(
        category,
        "LGColorPreset",
        "colorPreset",
        LG.db,
        "string",
        "Pick a Color",
        "Default Dark"
    )

    Settings.CreateDropdown(
        category,
        colorPresetSetting,
        function()
            local container = Settings.CreateControlTextContainer()
            for _, preset in ipairs(presets) do
                container:Add(preset.name, preset.name)
            end
            return container:GetData()
        end,
        "Choose a preset color for the frame background"
    )

    -- Red slider
    local rSetting = Settings.RegisterAddOnSetting(
        category,
        "LGColorR",
        "bgR",
        LG.db,
        "number",
        "Frame Red",
        0
    )

    local rOptions = Settings.CreateSliderOptions(0, 1, 0.01)
    rOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return math.floor(value * 255) end
    )

    Settings.CreateSlider(category, rSetting, rOptions, "Red channel (0-255)")

    rSetting:SetValueChangedCallback(function(_, value)
        if updatingFromPreset then return end
        LG.db.bgR = value
        LG:ApplySettings()
    end)

    -- Green slider
    local gSetting = Settings.RegisterAddOnSetting(
        category,
        "LGColorG",
        "bgG",
        LG.db,
        "number",
        "Frame Green",
        0
    )

    local gOptions = Settings.CreateSliderOptions(0, 1, 0.01)
    gOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return math.floor(value * 255) end
    )

    Settings.CreateSlider(category, gSetting, gOptions, "Green channel (0-255)")

    gSetting:SetValueChangedCallback(function(_, value)
        if updatingFromPreset then return end
        LG.db.bgG = value
        LG:ApplySettings()
    end)

    -- Blue slider
    local bSetting = Settings.RegisterAddOnSetting(
        category,
        "LGColorB",
        "bgB",
        LG.db,
        "number",
        "Frame Blue",
        0
    )

    local bOptions = Settings.CreateSliderOptions(0, 1, 0.01)
    bOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return math.floor(value * 255) end
    )

    Settings.CreateSlider(category, bSetting, bOptions, "Blue channel (0-255)")

    bSetting:SetValueChangedCallback(function(_, value)
        if updatingFromPreset then return end
        LG.db.bgB = value
        LG:ApplySettings()
    end)

    -- Dropdown callback set AFTER sliders are created
    colorPresetSetting:SetValueChangedCallback(function(_, value)
        for _, preset in ipairs(presets) do
            if preset.name == value then
                updatingFromPreset = true
                LG.db.bgR = preset.r
                LG.db.bgG = preset.g
                LG.db.bgB = preset.b
                rSetting:SetValue(preset.r)
                gSetting:SetValue(preset.g)
                bSetting:SetValue(preset.b)
                updatingFromPreset = false
                LG:ApplySettings()
                break
            end
        end
    end)

    -- Border style options
    local borderStyles = {
        { name = "Tooltip",        path = "Interface\\Tooltips\\UI-Tooltip-Border"                    },
        { name = "Dialog",         path = "Interface\\DialogFrame\\UI-DialogBox-Border"               },
        { name = "Dialog Gold",    path = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border"          },
        { name = "Solid",      path = "Interface\\Buttons\\WHITE8X8"                              },
        { name = "Parchment",      path = "Interface\\AchievementFrame\\UI-Achievement-Parchment"     },
        { name = "Chat Bubble",    path = "Interface\\Tooltips\\ChatBubble-Backdrop"                  },
        -- { name = "Raid Frame",     path = "Interface\\RaidFrame\\UI-RaidFrame-GroupBorder"            },
        { name = "None",           path = ""                                                           },
    }

    local borderStyleSetting = Settings.RegisterAddOnSetting(
        category,
        "LGBorderStyle",
        "borderStyle",
        LG.db,
        "string",
        "Border Style",
        LG.DEFAULTS.borderStyle
    )

    Settings.CreateDropdown(
        category,
        borderStyleSetting,
        function()
            local container = Settings.CreateControlTextContainer()
            for _, style in ipairs(borderStyles) do
                container:Add(style.path, style.name)
            end
            return container:GetData()
        end,
        "Choose the border style for the main frame"
    )

    borderStyleSetting:SetValueChangedCallback(function(_, value)
        LG.db.borderStyle = value
        LG._lastBorderStyle = nil -- force backdrop rebuild
        LG:ApplySettings()
    end)

    -- Border size slider
    local borderSizeSetting = Settings.RegisterAddOnSetting(
        category,
        "LGBorderSize",
        "borderSize",
        LG.db,
        "number",
        "Border Thickness",
        LG.DEFAULTS.borderSize
    )

    local borderSizeOptions = Settings.CreateSliderOptions(8, 32, 2)
    borderSizeOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return value .. "px" end
    )

    Settings.CreateSlider(
        category,
        borderSizeSetting,
        borderSizeOptions,
        "Controls the thickness of the frame border"
    )

    borderSizeSetting:SetValueChangedCallback(function(_, value)
        LG.db.borderSize = value
        LG._lastBorderSize = nil -- force backdrop rebuild
        LG:ApplySettings()
    end)

    -- Border color R
    local brSetting = Settings.RegisterAddOnSetting(
        category,
        "LGBorderR",
        "borderR",
        LG.db,
        "number",
        "Border Red",
        LG.DEFAULTS.borderColor.r
    )

    local brOptions = Settings.CreateSliderOptions(0, 1, 0.01)
    brOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return math.floor(value * 255) end
    )

    Settings.CreateSlider(category, brSetting, brOptions, "Border red channel")

    brSetting:SetValueChangedCallback(function(_, value)
        LG.db.borderR = value
        LG:ApplySettings()
    end)

    -- Border color G
    local bgSetting = Settings.RegisterAddOnSetting(
        category,
        "LGBorderG",
        "borderG",
        LG.db,
        "number",
        "Border Green",
        LG.DEFAULTS.borderColor.g
    )

    local bgOptions = Settings.CreateSliderOptions(0, 1, 0.01)
    bgOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return math.floor(value * 255) end
    )

    Settings.CreateSlider(category, bgSetting, bgOptions, "Border green channel")

    bgSetting:SetValueChangedCallback(function(_, value)
        LG.db.borderG = value
        LG:ApplySettings()
    end)

    -- Border color B
    local bbSetting = Settings.RegisterAddOnSetting(
        category,
        "LGBorderB",
        "borderB",
        LG.db,
        "number",
        "Border Blue",
        LG.DEFAULTS.borderColor.b
    )

    local bbOptions = Settings.CreateSliderOptions(0, 1, 0.01)
    bbOptions:SetLabelFormatter(
        MinimalSliderWithSteppersMixin.Label.Right,
        function(value) return math.floor(value * 255) end
    )

    Settings.CreateSlider(category, bbSetting, bbOptions, "Border blue channel")

    bbSetting:SetValueChangedCallback(function(_, value)
        LG.db.borderB = value
        LG:ApplySettings()
    end)

    -- Button Reset All
    local resetInitializer = CreateSettingsButtonInitializer(
        "Reset to Defaults",
        "Reset",
        function()
            LG:ResetSettings()
            alphaSetting:SetValue(LG.DEFAULTS.alpha)
            scaleSetting:SetValue(LG.DEFAULTS.scale)
            rSetting:SetValue(0)
            gSetting:SetValue(0)
            bSetting:SetValue(0)
            colorPresetSetting:SetValue("Default Dark")
            borderSizeSetting:SetValue(LG.DEFAULTS.borderSize)
            brSetting:SetValue(LG.DEFAULTS.borderColor.r)
            bgSetting:SetValue(LG.DEFAULTS.borderColor.g)
            bbSetting:SetValue(LG.DEFAULTS.borderColor.b)
            borderStyleSetting:SetValue(LG.DEFAULTS.borderStyle)
        end,
        "Reset all settings to default values",
        true
    )
    layout:AddInitializer(resetInitializer)

    Settings.RegisterAddOnCategory(category)

    LG.settingsCategory = category

    -- Slash command
    SLASH_LGSETTINGS1 = "/lgs"
    SlashCmdList["LGSETTINGS"] = function()
        Settings.OpenToCategory(LG.settingsCategory.ID)
    end
end