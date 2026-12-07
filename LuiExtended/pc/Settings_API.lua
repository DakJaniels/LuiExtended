-- -----------------------------------------------------------------------------
--  LuiExtended Settings API                                                    --
--  Common utility functions for settings modules                               --
--  Distributed under The MIT License (MIT) (see LICENSE file)                --
-- -----------------------------------------------------------------------------

--- @class (partial) LuiExtended
local LUIE = LUIE

-- Settings API namespace
local SettingsAPI = {}
LUIE.SettingsAPI = SettingsAPI

-- Local references.
local table_insert = table.insert
local pairs = pairs
local zo_strformat = zo_strformat
local string = string

-- Cache for media lists to avoid regenerating them
local mediaCache =
{
    fonts = nil,
    sounds = nil,
    statusbarTextures = nil
}

-- -----------------------------------------------------------------------------
-- Media List Generation Functions
-- -----------------------------------------------------------------------------
-- Note: LuiMedia addon handles all LibMediaProvider registration
-- We just fetch the combined lists here for settings UI

--- Get list of all fonts (LuiMedia already has everything including external media)
--- @return table fontsList
function SettingsAPI.GetFontsList()
    if mediaCache.fonts then
        return mediaCache.fonts
    end

    local fontsList = {}
    for font, _ in pairs(LUIE.Fonts) do
        table_insert(fontsList, font)
    end

    mediaCache.fonts = fontsList
    return fontsList
end

-- Fixed size for fontable_dropdown previews (face/style only - not the in-game font size slider).
SettingsAPI.LAM_DROPDOWN_PREVIEW_FONT_SIZE = 14

-- Memoize font strings for fontable_dropdown list previews (ZO scroll list recycles rows).
local lamPreviewFontStringCache = {}
local function CachedLamPreviewFontString(facePath, size, style)
    -- Named fonts (ZoFont*/LUIE_Font_*) are applied as-is; only slug faces compose.
    if LUIE.Font.IsNamedData(facePath) then
        return facePath
    end
    local k = (facePath or "") .. "\0" .. tostring(size) .. "\0" .. tostring(style or "")
    local v = lamPreviewFontStringCache[k]
    if v == nil then
        v = LUIE.CreateFontString(facePath, size, style)
        lamPreviewFontStringCache[k] = v
    end
    return v
end

--- Map dropdown style args (choicesValues entry or label) for CreateFontString.
--- @param choiceValue any
--- @param choiceName string|nil
--- @return any
function SettingsAPI.ResolveFontStyleForPreview(choiceValue, choiceName)
    local v = choiceValue
    if v == nil then
        v = choiceName
    end
    if v == nil then
        return nil
    end
    for i, val in ipairs(LUIE.FONT_STYLE_CHOICES_VALUES) do
        if val == v then
            return val
        end
    end
    for i, name in ipairs(LUIE.FONT_STYLE_CHOICES) do
        if name == v then
            return LUIE.FONT_STYLE_CHOICES_VALUES[i]
        end
    end
    return v
end

--- itemFont for fontable_dropdown: preview each font face at LAM preview size + current style.
--- @param getFace fun(): string|nil
--- @param getSize fun(): number|nil unused; previews use LAM_DROPDOWN_PREVIEW_FONT_SIZE
--- @param getStyle fun(): any|nil
--- @return function(choiceValue, choiceName)
function SettingsAPI.DropdownItemFontFacePreview(getFace, getSize, getStyle)
    local previewSize = SettingsAPI.LAM_DROPDOWN_PREVIEW_FONT_SIZE
    return function (faceKey, choiceName)
        local fp = LUIE.Fonts[faceKey]
        if not fp then
            return nil
        end
        local st
        if getStyle then
            st = SettingsAPI.ResolveFontStyleForPreview(getStyle(), nil)
        end
        return CachedLamPreviewFontString(fp, previewSize, st)
    end
end

--- itemFont for fontable_dropdown: preview each style at LAM preview size + current face.
--- @param getFace fun(): string|nil
--- @param getSize fun(): number|nil unused; previews use LAM_DROPDOWN_PREVIEW_FONT_SIZE
--- @return function(choiceValue, choiceName)
function SettingsAPI.DropdownItemFontStylePreview(getFace, getSize)
    local previewSize = SettingsAPI.LAM_DROPDOWN_PREVIEW_FONT_SIZE
    return function (styleValue, choiceName)
        local styleResolved = SettingsAPI.ResolveFontStyleForPreview(styleValue, choiceName)
        local faceKey = getFace and getFace() or nil
        local fp = (faceKey and LUIE.Fonts[faceKey]) or LUIE.Fonts["LUIE Default Font"]
        if not fp then
            return nil
        end
        return CachedLamPreviewFontString(fp, previewSize, styleResolved)
    end
end

--- Get list of all sounds (LuiMedia already has everything including external media)
--- @return table soundsList
function SettingsAPI.GetSoundsList()
    if mediaCache.sounds then
        return mediaCache.sounds
    end

    local soundsList = {}
    for sound, _ in pairs(LUIE.Sounds) do
        table_insert(soundsList, sound)
    end

    mediaCache.sounds = soundsList
    return soundsList
end

--- Get list of all statusbar textures (LuiMedia already has everything including external media)
--- @return table statusbarTexturesList
function SettingsAPI.GetStatusbarTexturesList()
    if mediaCache.statusbarTextures then
        return mediaCache.statusbarTextures
    end

    local statusbarTexturesList = {}
    for texture, _ in pairs(LUIE.StatusbarTextures) do
        table_insert(statusbarTexturesList, texture)
    end

    mediaCache.statusbarTextures = statusbarTexturesList
    return statusbarTexturesList
end

-- -----------------------------------------------------------------------------
-- Common Option Creation Helpers
-- -----------------------------------------------------------------------------

--- Create a standard checkbox option
--- @param name string
--- @param tooltip string|nil
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @param resetFunc function|nil
--- @return table option
function SettingsAPI.CreateCheckboxOption(name, tooltip, getFunc, setFunc, width, disabled, default, warning, requiresReload, resetFunc)
    local option =
    {
        type = "checkbox",
        name = name,
        getFunc = getFunc,
        setFunc = setFunc,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if default ~= nil then
        option.default = default
    end

    if warning then
        option.warning = warning
    end

    if requiresReload then
        option.requiresReload = true
    end

    if resetFunc then
        option.resetFunc = resetFunc
    end

    return option
end

--- Create a standard dropdown option
--- @param name string
--- @param tooltip string|nil
--- @param choices table
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param sort string|nil
--- @param requiresReload boolean|nil
--- @param choicesValues table|nil
--- @param scrollable boolean|number|nil
--- @return table option
function SettingsAPI.CreateDropdownOption(name, tooltip, choices, getFunc, setFunc, width, disabled, default, warning, sort, requiresReload, choicesValues, scrollable)
    local option =
    {
        type = "dropdown",
        name = name,
        choices = choices,
        getFunc = getFunc,
        setFunc = setFunc,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if default ~= nil then
        option.default = default
    end

    if warning then
        option.warning = warning
    end

    if sort then
        option.sort = sort
    end

    if requiresReload then
        option.requiresReload = true
    end

    if choicesValues then
        option.choicesValues = choicesValues
    end

    if scrollable then
        option.scrollable = scrollable
    end

    return option
end

--- LuiExtended LAM widget: dropdown with per-row font preview (requires pc/lam_extension/fontable_dropdown.lua).
--- @param name string
--- @param tooltip string|nil
--- @param choices table
--- @param getFunc function
--- @param setFunc function
--- @param itemFont function
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param sort string|nil
--- @param requiresReload boolean|nil
--- @param choicesValues table|nil
--- @param scrollable boolean|number|nil
--- @return table option
function SettingsAPI.CreateFontableDropdownOption(name, tooltip, choices, getFunc, setFunc, itemFont, width, disabled, default, warning, sort, requiresReload, choicesValues, scrollable)
    local option =
    {
        type = "fontable_dropdown",
        name = name,
        choices = choices,
        getFunc = getFunc,
        setFunc = setFunc,
        itemFont = itemFont,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if default ~= nil then
        option.default = default
    end

    if warning then
        option.warning = warning
    end

    if sort then
        option.sort = sort
    end

    if requiresReload then
        option.requiresReload = true
    end

    if choicesValues then
        option.choicesValues = choicesValues
    end

    if scrollable then
        option.scrollable = scrollable
    end

    return option
end

--- Create a standard slider option
--- @param name string
--- @param tooltip string|nil
--- @param min number
--- @param max number
--- @param step number
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param decimals number|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateSliderOption(name, tooltip, min, max, step, getFunc, setFunc, width, disabled, default, warning, decimals, requiresReload)
    local option =
    {
        type = "slider",
        name = name,
        min = min,
        max = max,
        step = step,
        getFunc = getFunc,
        setFunc = setFunc,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if default ~= nil then
        option.default = default
    end

    if warning then
        option.warning = warning
    end

    if decimals then
        option.decimals = decimals
    end

    if requiresReload then
        option.requiresReload = true
    end

    return option
end

--- Create a standard editbox option
--- @param name string
--- @param tooltip string|nil
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param isMultiline boolean|nil
--- @param isExtraWide boolean|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateEditboxOption(name, tooltip, getFunc, setFunc, width, disabled, default, warning, isMultiline, isExtraWide, requiresReload)
    local option =
    {
        type = "editbox",
        name = name,
        getFunc = getFunc,
        setFunc = setFunc,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if default ~= nil then
        option.default = default
    end

    if warning then
        option.warning = warning
    end

    if isMultiline then
        option.isMultiline = true
    end

    if isExtraWide then
        option.isExtraWide = true
    end

    if requiresReload then
        option.requiresReload = true
    end

    return option
end

--- Create a standard colorpicker option
--- @param name string
--- @param tooltip string|nil
--- @param getFunc function Returns r, g, b, a (use unpack for table)
--- @param setFunc function Receives r, g, b, a
--- @param width string|nil
--- @param disabled function|nil
--- @param defaultR number|nil
--- @param defaultG number|nil
--- @param defaultB number|nil
--- @param defaultA number|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateColorpickerOption(name, tooltip, getFunc, setFunc, width, disabled, defaultR, defaultG, defaultB, defaultA, warning, requiresReload)
    local option =
    {
        type = "colorpicker",
        name = name,
        getFunc = getFunc,
        setFunc = setFunc,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if defaultR and defaultG and defaultB then
        option.default =
        {
            r = defaultR,
            g = defaultG,
            b = defaultB,
        }
        if defaultA then
            option.default.a = defaultA
        end
    end

    if warning then
        option.warning = warning
    end

    if requiresReload then
        option.requiresReload = true
    end

    return option
end

--- Create a standard button option
--- @param name string
--- @param tooltip string|nil
--- @param func function
--- @param width string|nil
--- @param disabled function|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateButtonOption(name, tooltip, func, width, disabled, warning, requiresReload)
    local option =
    {
        type = "button",
        name = name,
        func = func,
        width = width or "full"
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if warning then
        option.warning = warning
    end

    if requiresReload then
        option.requiresReload = true
    end

    return option
end

--- Create a standard description option
--- @param text string
--- @param width string|nil
--- @param title string|nil
--- @return table option
function SettingsAPI.CreateDescriptionOption(text, width, title)
    local option =
    {
        type = "description",
        text = text,
        width = width or "full"
    }

    if title then
        option.title = title
    end

    return option
end

--- Create a standard header option
--- @param name string
--- @param width string|nil
--- @return table option
function SettingsAPI.CreateHeaderOption(name, width)
    return
    {
        type = "header",
        name = name,
        width = width or "full"
    }
end

--- Create a standard divider option
--- @param width string|nil
--- @param height number|nil
--- @param alpha number|nil
--- @return table option
function SettingsAPI.CreateDividerOption(width, height, alpha)
    local option =
    {
        type = "divider",
        width = width or "full"
    }

    if height then
        option.height = height
    end

    if alpha then
        option.alpha = alpha
    end

    return option
end

--- Create a standard submenu option
--- @param name string
--- @param controls table
--- @param reference string|nil
--- @return table option
function SettingsAPI.CreateSubmenuOption(name, controls, reference)
    local option =
    {
        type = "submenu",
        name = name,
        controls = controls
    }

    if reference then
        option.reference = reference
    end

    return option
end

-- -----------------------------------------------------------------------------
-- Common Option Patterns
-- -----------------------------------------------------------------------------

--- Create a font selection dropdown (fontable_dropdown with face preview).
--- @param name string
--- @param tooltip string
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default string|nil
--- @param warning string|nil
--- @param sort string|nil
--- @param getSize fun(): number|nil Used for style context only; preview size is LAM_DROPDOWN_PREVIEW_FONT_SIZE
--- @param getStyle fun(): any|nil Current font style for row preview
--- @return table option
function SettingsAPI.CreateFontDropdown(name, tooltip, getFunc, setFunc, width, disabled, default, warning, sort, getSize, getStyle)
    return SettingsAPI.CreateFontableDropdownOption(
        name,
        tooltip,
        SettingsAPI.GetFontsList(),
        getFunc,
        setFunc,
        SettingsAPI.DropdownItemFontFacePreview(getFunc, getSize, getStyle),
        width,
        disabled,
        default,
        warning,
        sort or "name-up",
        nil,
        nil,
        7
    )
end

--- Font style dropdown with per-row preview (fontable_dropdown).
--- @param name string
--- @param tooltip string|nil
--- @param getFunc function
--- @param setFunc function
--- @param getFace fun(): string|nil
--- @param getSize fun(): number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param sort string|nil
--- @return table option
function SettingsAPI.CreateFontStyleDropdown(name, tooltip, getFunc, setFunc, getFace, getSize, width, disabled, default, warning, sort)
    return SettingsAPI.CreateFontableDropdownOption(
        name,
        tooltip,
        LUIE.FONT_STYLE_CHOICES,
        getFunc,
        setFunc,
        SettingsAPI.DropdownItemFontStylePreview(getFace, getSize),
        width,
        disabled,
        default,
        warning,
        sort or "name-up",
        nil,
        LUIE.FONT_STYLE_CHOICES_VALUES,
        nil
    )
end

--- Create a sound selection dropdown
--- @param name string
--- @param tooltip string
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default string|nil
--- @param warning string|nil
--- @param sort string|nil
--- @return table option
function SettingsAPI.CreateSoundDropdown(name, tooltip, getFunc, setFunc, width, disabled, default, warning, sort)
    return SettingsAPI.CreateDropdownOption(
        name,
        tooltip,
        SettingsAPI.GetSoundsList(),
        getFunc,
        setFunc,
        width,
        disabled,
        default,
        warning,
        sort
    )
end

--- Resolve LuiMedia statusbar texture path for dropdown row preview.
--- @param choiceValue any
--- @param choiceName string
--- @return string|nil
function SettingsAPI.DropdownItemStatusbarTexture(choiceValue, choiceName)
    local key = choiceName or choiceValue
    if key == nil then
        return nil
    end
    return LUIE.StatusbarTextures[key]
end

--- LAM widget: dropdown with per-row statusbar texture preview (requires textureable_dropdown.lua + XML).
--- @param name string
--- @param tooltip string|nil
--- @param choices table
--- @param getFunc function
--- @param setFunc function
--- @param itemTexture function
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param sort string|nil
--- @param requiresReload boolean|nil
--- @param choicesValues table|nil
--- @param scrollable boolean|number|nil
--- @return table option
function SettingsAPI.CreateTextureableDropdownOption(name, tooltip, choices, getFunc, setFunc, itemTexture, width, disabled, default, warning, sort, requiresReload, choicesValues, scrollable)
    local option =
    {
        type = "textureable_dropdown",
        name = name,
        choices = choices,
        getFunc = getFunc,
        setFunc = setFunc,
        itemTexture = itemTexture,
        width = width or "full",
    }

    if tooltip then
        option.tooltip = tooltip
    end

    if disabled then
        option.disabled = disabled
    end

    if default ~= nil then
        option.default = default
    end

    if warning then
        option.warning = warning
    end

    if sort then
        option.sort = sort
    end

    if requiresReload then
        option.requiresReload = true
    end

    if choicesValues then
        option.choicesValues = choicesValues
    end

    if scrollable then
        option.scrollable = scrollable
    end

    return option
end

--- Create a statusbar texture selection dropdown (textureable_dropdown with bar preview).
--- @param name string
--- @param tooltip string|nil
--- @param getFunc function
--- @param setFunc function
--- @param width string|nil
--- @param disabled function|nil
--- @param default string|nil
--- @param warning string|nil
--- @param sort string|nil
--- @return table option
function SettingsAPI.CreateStatusbarTextureDropdown(name, tooltip, getFunc, setFunc, width, disabled, default, warning, sort)
    return SettingsAPI.CreateTextureableDropdownOption(
        name,
        tooltip,
        SettingsAPI.GetStatusbarTexturesList(),
        getFunc,
        setFunc,
        SettingsAPI.DropdownItemStatusbarTexture,
        width,
        disabled,
        default,
        warning,
        sort or "name-up",
        nil,
        nil,
        7
    )
end

-- -----------------------------------------------------------------------------
-- Utility Functions
-- -----------------------------------------------------------------------------

--- Add indentation to an option name
--- @param name string
--- @param level number Number of tab indents (default 1 = 5 tabs)
--- @return string indentedName
function SettingsAPI.AddIndent(name, level)
    level = level or 1
    local tabs = string.rep("\t\t\t\t\t", level)
    return zo_strformat("<<1>><<2>>", tabs, name)
end

--- Create an indented checkbox option (common pattern for nested settings)
--- @param name string
--- @param tooltip string
--- @param getFunc function
--- @param setFunc function
--- @param indentLevel number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateIndentedCheckbox(name, tooltip, getFunc, setFunc, indentLevel, width, disabled, default, warning, requiresReload)
    local indentedName = SettingsAPI.AddIndent(name, indentLevel)
    return SettingsAPI.CreateCheckboxOption(
        indentedName,
        tooltip,
        getFunc,
        setFunc,
        width,
        disabled,
        default,
        warning,
        requiresReload
    )
end

--- Create an indented slider option (common pattern for nested settings)
--- @param name string
--- @param tooltip string
--- @param min number
--- @param max number
--- @param step number
--- @param getFunc function
--- @param setFunc function
--- @param indentLevel number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param decimals number|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateIndentedSlider(name, tooltip, min, max, step, getFunc, setFunc, indentLevel, width, disabled, default, warning, decimals, requiresReload)
    local indentedName = SettingsAPI.AddIndent(name, indentLevel)
    return SettingsAPI.CreateSliderOption(
        indentedName,
        tooltip,
        min,
        max,
        step,
        getFunc,
        setFunc,
        width,
        disabled,
        default,
        warning,
        decimals,
        requiresReload
    )
end

--- Create an indented editbox option (common pattern for nested settings)
--- @param name string
--- @param tooltip string
--- @param getFunc function
--- @param setFunc function
--- @param indentLevel number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param isMultiline boolean|nil
--- @param isExtraWide boolean|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateIndentedEditbox(name, tooltip, getFunc, setFunc, indentLevel, width, disabled, default, warning, isMultiline, isExtraWide, requiresReload)
    local indentedName = SettingsAPI.AddIndent(name, indentLevel)
    return SettingsAPI.CreateEditboxOption(
        indentedName,
        tooltip,
        getFunc,
        setFunc,
        width,
        disabled,
        default,
        warning,
        isMultiline,
        isExtraWide,
        requiresReload
    )
end

--- Create an indented colorpicker option (common pattern for nested settings)
--- @param name string
--- @param tooltip string
--- @param getFunc function Returns r, g, b, a (use unpack for table)
--- @param setFunc function Receives r, g, b, a
--- @param indentLevel number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param defaultR number|nil
--- @param defaultG number|nil
--- @param defaultB number|nil
--- @param defaultA number|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateIndentedColorpicker(name, tooltip, getFunc, setFunc, indentLevel, width, disabled, defaultR, defaultG, defaultB, defaultA, warning, requiresReload)
    local indentedName = SettingsAPI.AddIndent(name, indentLevel)
    return SettingsAPI.CreateColorpickerOption(
        indentedName,
        tooltip,
        getFunc,
        setFunc,
        width,
        disabled,
        defaultR,
        defaultG,
        defaultB,
        defaultA,
        warning,
        requiresReload
    )
end

--- Create an indented dropdown option (common pattern for nested settings)
--- @param name string
--- @param tooltip string
--- @param choices table
--- @param getFunc function
--- @param setFunc function
--- @param indentLevel number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param default any|nil
--- @param warning string|nil
--- @param sort string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateIndentedDropdown(name, tooltip, choices, getFunc, setFunc, indentLevel, width, disabled, default, warning, sort, requiresReload)
    local indentedName = SettingsAPI.AddIndent(name, indentLevel)
    return SettingsAPI.CreateDropdownOption(
        indentedName,
        tooltip,
        choices,
        getFunc,
        setFunc,
        width,
        disabled,
        default,
        warning,
        sort,
        requiresReload
    )
end

--- Extract colorpicker default values from a settings table
--- @param colorTable table Table containing color values [1]=r, [2]=g, [3]=b, [4]=a
--- @return number|nil r
--- @return number|nil g
--- @return number|nil b
--- @return number|nil a
function SettingsAPI.UnpackColorDefaults(colorTable)
    if colorTable then
        return colorTable[1], colorTable[2], colorTable[3], colorTable[4]
    end
    return nil, nil, nil, nil
end

--- Create a colorpicker option with simplified default handling from color table
--- @param name string
--- @param tooltip string
--- @param getFunc function Returns r, g, b, a (use unpack for table)
--- @param setFunc function Receives r, g, b, a
--- @param defaultColorTable table Table containing [1]=r, [2]=g, [3]=b, [4]=a (optional)
--- @param width string|nil
--- @param disabled function|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateColorpickerFromTable(name, tooltip, getFunc, setFunc, defaultColorTable, width, disabled, warning, requiresReload)
    local r, g, b, a = SettingsAPI.UnpackColorDefaults(defaultColorTable)
    return SettingsAPI.CreateColorpickerOption(
        name,
        tooltip,
        getFunc,
        setFunc,
        width,
        disabled,
        r, g, b, a,
        warning,
        requiresReload
    )
end

--- Create an indented colorpicker option with simplified default handling from color table
--- @param name string
--- @param tooltip string
--- @param getFunc function Returns r, g, b, a (use unpack for table)
--- @param setFunc function Receives r, g, b, a
--- @param defaultColorTable table Table containing [1]=r, [2]=g, [3]=b, [4]=a (optional)
--- @param indentLevel number|nil
--- @param width string|nil
--- @param disabled function|nil
--- @param warning string|nil
--- @param requiresReload boolean|nil
--- @return table option
function SettingsAPI.CreateIndentedColorpickerFromTable(name, tooltip, getFunc, setFunc, defaultColorTable, indentLevel, width, disabled, warning, requiresReload)
    local indentedName = SettingsAPI.AddIndent(name, indentLevel)
    local r, g, b, a = SettingsAPI.UnpackColorDefaults(defaultColorTable)
    return SettingsAPI.CreateColorpickerOption(
        indentedName,
        tooltip,
        getFunc,
        setFunc,
        width,
        disabled,
        r, g, b, a,
        warning,
        requiresReload
    )
end

-- -----------------------------------------------------------------------------
-- Deferred LAM option registration
-- -----------------------------------------------------------------------------

local lamBeforePanelControlsCallbackRegistered = false
--- @type table<string, fun(): table>
local deferredLamOptionsBuilders = {}

local function OnLamBeforePanelControlsCreated(panel)
    local panelId = panel:GetName()
    local buildOptions = deferredLamOptionsBuilders[panelId]
    if not buildOptions then
        return
    end
    deferredLamOptionsBuilders[panelId] = nil
    local optionsData = buildOptions()
    LUIE.LAM:RegisterOptionControls(panelId, optionsData)
end

--- Register a LAM panel immediately; build and register option controls on first open
--- via LAM-BeforePanelControlsCreated (avoids building huge options tables at load).
--- @param panelId string Same string passed to RegisterAddonPanel / panel control name
--- @param panelData table
--- @param buildOptions fun(): table Returns the options controls table
function SettingsAPI.RegisterDeferredLamOptions(panelId, panelData, buildOptions)
    local LAM = LUIE.LAM
    LAM:RegisterAddonPanel(panelId, panelData)
    deferredLamOptionsBuilders[panelId] = buildOptions
    if not lamBeforePanelControlsCallbackRegistered then
        lamBeforePanelControlsCallbackRegistered = true
        CALLBACK_MANAGER:RegisterCallback("LAM-BeforePanelControlsCreated", OnLamBeforePanelControlsCreated)
    end
end

return SettingsAPI
