-- Keep the MoP sArena surface close to the old 1.23 setup:
-- unit frames, cast bars, trinket and racial only.
-- DR, auras, dispels, absorbs, range checks and target widgets are handled
-- by separate addons.
--
-- Note: the aura *visuals* are trimmed here, but the aura highlight API in
-- Modules\AuraHighlight.lua stays active - external trackers (BigAuras) use
-- sArena:SetExternalAuraHighlight(unit, category) to highlight arena frames.

-- The Dispels and DiminishingReturns modules are no longer loaded. Keep the
-- core frame code working without resurrecting those features.
function sArenaFrameMixin:FindAura() end
function sArenaFrameMixin:UpdateAuraStacks() end
function sArenaMixin:UpdateAuraSortSettings() end
function sArenaFrameMixin:FindDR() end
function sArenaFrameMixin:FindDispel() end
function sArenaFrameMixin:UpdateDispel() end
function sArenaFrameMixin:ResetDispel() end
function sArenaFrameMixin:GetDispelData() return nil end
function sArenaFrameMixin:GetTestModeDispelData() return nil end
function sArenaFrameMixin:UpdateDRPositions() end
function sArenaFrameMixin:ResetDR() end
function sArenaFrameMixin:ResetDRCooldownTextColors() end
function sArenaFrameMixin:UpdateDRCooldownReverse() end
function sArenaMixin:ResetDetectedDispels() end
function sArenaMixin:UpdateDRTimeSetting() end
function sArenaMixin:UpdateDRSettings() end
function sArenaMixin:UpdateDispelSettings() end

-- Only defined by the variants that are not loaded on MoP
-- (SpecFinder.lua, Absorbs_Midnight.lua, Auras*.lua) but still referenced from
-- shared code paths.
function sArenaFrameMixin:CheckForSpecSpell() return false end
function sArenaFrameMixin:CreateAbsorbBar() end
function sArenaFrameMixin:CreateOvershieldBar() end
function sArenaMixin:RefreshAuraDisplays() end

-- Diminishing returns are not displayed on this setup at all: the tracker and
-- the options are stubbed above, and CreateDRFrames() would only build hidden
-- frames. The MoP category list (Data\DRs\DrList_MoP.lua) is therefore no
-- longer loaded, but several places iterate it without a nil guard
-- (#self.drCategories in Functions.lua/TestMode.lua, #frame.parent.drCategories
-- in Layouts\BlizzRaid.lua and Layouts\Pixelated.lua), so the tables are kept
-- as empty ones instead of nil. This also makes CreateDRFrames() a no-op.
sArenaMixin.drCategories = {}
sArenaMixin.drIcons = {}
if sArenaMixin.defaultSettings and sArenaMixin.defaultSettings.profile then
    sArenaMixin.defaultSettings.profile.drCategories = {}
    sArenaMixin.defaultSettings.profile.drIcons = {}
end

-- Range check is not part of this MoP setup.
function sArenaMixin:RegisterRangeCheckEvents() end
function sArenaMixin:UnregisterRangeCheckEvents() end
function sArenaMixin:GetRangeCheckAtlas() return nil end
function sArenaMixin:UpdateRangeSettings() end
function sArenaMixin:UpdatePlayerRangeSpell() end
function sArenaMixin:CreateRangeCheckFrames() end
function sArenaMixin:ApplyRangeCheckTextures() end
function sArenaMixin:ResetRangeChecks() end
function sArenaMixin:UpdateAllRangeChecks() end
function sArenaMixin:UpdateRangeCheck() end
function sArenaMixin:ApplyRangeAlpha() end
function sArenaFrameMixin:UpdateRangeCheck() end
function sArenaFrameMixin:ApplyRangeAlpha() end
if sArenaPetFrameMixin then
    function sArenaPetFrameMixin:UpdateRangeCheck() end
    function sArenaPetFrameMixin:ApplyRangeAlpha() end
end

local function StripOptions(tbl, seen)
    if type(tbl) ~= "table" then return end
    seen = seen or {}
    if seen[tbl] then return end
    seen[tbl] = true
    tbl.dr = nil
    tbl.drGroup = nil
    tbl.dispel = nil
    tbl.dispelGroup = nil
    tbl.textSettings = nil
    tbl.widgets = nil
    tbl.arenaWidgetsGroup = nil
    tbl.petFrameWidgetSettings = nil
    tbl.petFrameRangeCheckSettings = nil
    tbl.racialOptions = nil
    tbl.rangeCheckGroup = nil
    tbl.rangeCheckSettings = nil
    tbl.rangeSpellSettings = nil
    tbl.resetRangeCheck = nil
    tbl.petFrameRangeCheck = nil
    tbl.auraSortGroup = nil
    tbl.auraGroup = nil
    tbl.onlyShowAuras = nil
    tbl.onlyShowCCAuras = nil
    tbl.disableAurasOnClassIcon = nil
    tbl.sorting = nil
    for _, value in pairs(tbl) do
        if type(value) == "table" and not value.GetObjectType then
            StripOptions(value, seen)
        end
    end
end

local function NormalizeWidths(tbl, seen)
    if type(tbl) ~= "table" then return end
    seen = seen or {}
    if seen[tbl] then return end
    seen[tbl] = true
    for key, value in pairs(tbl) do
        if key == "width" and type(value) == "number" then
            tbl[key] = tostring(value)
        elseif type(value) == "table" and not value.GetObjectType then
            NormalizeWidths(value, seen)
        end
    end
end

local function EnsureMinimapButton(handler)
    if handler.minimapButton then return end
    local LDB = LibStub("LibDataBroker-1.1", true)
    local icon = LibStub("LibDBIcon-1.0", true)
    if not LDB or not icon then return end

    handler.db.profile.minimap = handler.db.profile.minimap or {}
    handler.db.profile.minimap.hide = handler.db.profile.minimap.hide or false
    handler.db.profile.minimap.minimapPos = handler.db.profile.minimap.minimapPos or 84.73

    local data = LDB:NewDataObject("sArena_SirusReborn", {
        type = "launcher",
        icon = "Interface\\AddOns\\sArena_SirusReborn\\Media\\logo",
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("sArena Sirus Reborn")
            tooltip:AddLine("Left-click: open settings", 1, 1, 1)
        end,
        OnClick = function()
            local config = LibStub("AceConfigDialog-3.0")
            if config.OpenFrames and config.OpenFrames["sArena"] then
                config:Close("sArena")
            else
                config:Open("sArena")
            end
        end,
    })
    handler.minimapButton = icon
    icon:Register("sArena_SirusReborn", data, handler.db.profile.minimap)
end

local function HideExtraFrames(handler)
    if not handler then return end
    for i = 1, 5 do
        local frame = handler["arena" .. i]
        if frame then
            if frame.Dispel then frame.Dispel:Hide() end
            if frame.WidgetOverlay then frame.WidgetOverlay:Hide() end
            if frame.totalAbsorbBar then frame.totalAbsorbBar:Hide() end
            if frame.overAbsorbGlow then frame.overAbsorbGlow:Hide() end
            if frame.otherHealPredictionBar then frame.otherHealPredictionBar:Hide() end
            if frame.AuraStacks then frame.AuraStacks:Hide() end
            if frame.DispelStacks then frame.DispelStacks:Hide() end
            for _, category in ipairs(handler.drCategories or {}) do
                if frame[category] then frame[category]:Hide() end
            end
        end
    end
end

local function RefreshClassIcons(handler)
    for i = 1, handler.maxArenaOpponents or 5 do
        local frame = handler["arena" .. i]
        if frame then
            frame.currentAuraSpellID = nil
            frame.currentAuraStartTime = nil
            frame.currentAuraDuration = 0
            if frame.SetUnitAuraRegistration then
                frame:SetUnitAuraRegistration()
            end
            local profile = handler.db and handler.db.profile
            local layout = profile and profile.currentLayout and profile.layoutSettings and profile.layoutSettings[profile.currentLayout]
            if frame.UpdateClassIcon and layout then
                frame:UpdateClassIcon(true)
            end
        end
    end
end

local function ApplyTrim(handler)
    if not handler or not handler.db then return end
    local profile = handler.db.profile
    profile.showDampening = false
    profile.shadowSightTimer = false
    profile.gladTracker = false
    profile.rangeCheck = nil
    profile.rangeCheckSpellsPerSpec = nil
    -- Aura highlighting on this client is driven by BigAuras (sArena's own aura
    -- scanner is trimmed), so keep the user's enable toggle instead of forcing
    -- it off on every layout/config refresh. The Aura Highlight options tab
    -- stays available and still controls categories, colors, pulse and glow.
    profile.auraHighlight = profile.auraHighlight or {}
    if profile.auraHighlight.enabled == nil then
        profile.auraHighlight.enabled = false
    end
    profile.disableAurasOnClassIcon = true
    profile.onlyShowAuras = false
    profile.onlyShowCCAuras = false
    profile.onlyShowAurasBeforeBlizzRaid = nil
    profile.showDispels = false
    profile.hideSpecIcon = false
    profile.hideClassIcon = false
    profile.replaceHealerIcon = false
    profile.replaceClassIcon = false
    profile.forceShowTrinketOnHuman = false
    profile.replaceHumanRacialWithTrinket = false
    profile.swapRacialTrinket = false
    profile.swapHumanTrinket = false

    -- Restore the spec-icon layout table for older profiles, so the icon can
    -- be positioned from its options or with Shift+Ctrl drag.
    for layoutName, layout in pairs(handler.layouts or {}) do
        local layoutDB = profile.layoutSettings and profile.layoutSettings[layoutName]
        local defaults = layout and layout.defaultSettings
        if layoutDB and defaults and defaults.specIcon then
            layoutDB.specIcon = layoutDB.specIcon or {}
            for key, value in pairs(defaults.specIcon) do
                if layoutDB.specIcon[key] == nil then
                    layoutDB.specIcon[key] = value
                end
            end
        end
    end
    local currentLayoutSettings = profile.layoutSettings and profile.layoutSettings[profile.currentLayout]
    if currentLayoutSettings and currentLayoutSettings.specIcon then
        handler:UpdateSpecIconSettings(currentLayoutSettings.specIcon)
    end

    profile.drCategories = profile.drCategories or {}
    profile.drCategoriesPerSpec = false
    profile.drCategoriesPerClass = false
    for category in pairs(profile.drCategories) do
        profile.drCategories[category] = false
    end
    for category in pairs(profile.dispelCategories or {}) do
        profile.dispelCategories[category] = false
    end
    if profile.petFrames then
        -- Pet frames are part of the old setup; keep the module itself but
        -- remove its extra widgets/range checks.
        profile.petFrames.enabled = profile.petFrames.enabled
    end

    local options = handler.optionsTable
    if options then
        NormalizeWidths(options)
    end
    if options and options.args then
        StripOptions(options.args)
        local global = options.args.globalSettingsGroup
        if global and global.args then
            global.args.arenaWidgetsGroup = nil
        end
        local layout = options.args.layoutSettingsGroup
        if layout then StripOptions(layout.args) end
    end

    local current = handler.layouts and handler.layouts[profile.currentLayout]
    if current and current.optionsTable then
        StripOptions(current.optionsTable)
    end

    local main = _G.sArena
    if main then
        if main.DampeningText then main.DampeningText:Hide() end
        if main.ShadowsightTimer then main.ShadowsightTimer:Hide() end
    end

    RefreshClassIcons(handler)
    EnsureMinimapButton(handler)

    if handler.optionsTable and handler.optionsTable.args then
        handler.optionsTable.args.minimapButton = {
            order = 900,
            type = "toggle",
            name = "Minimap Button",
            width = "full",
            get = function() return not handler.db.profile.minimap.hide end,
            set = function(_, value)
                handler.db.profile.minimap.hide = not value
                if handler.minimapButton then
                    handler.minimapButton:Refresh("sArena_SirusReborn", handler.db.profile.minimap)
                end
            end,
        }
    end

    HideExtraFrames(handler)
end

local originalSetLayout = sArenaMixin.SetLayout
function sArenaMixin:SetLayout(...)
    local result = originalSetLayout(self, ...)
    ApplyTrim(self)
    return result
end

local originalInitialize = sArenaMixin.Initialize
function sArenaMixin:Initialize(...)
    local result = originalInitialize(self, ...)
    ApplyTrim(self)
    return result
end

local originalRefreshConfig = sArenaMixin.RefreshConfig
function sArenaMixin:RefreshConfig(...)
    local result = originalRefreshConfig(self, ...)
    ApplyTrim(self)
    return result
end

local function HideExtrasSoon(handler)
    if not handler then return end
    HideExtraFrames(handler)
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() HideExtraFrames(handler) end)
        C_Timer.After(0.5, function() HideExtraFrames(handler) end)
    end
end

local originalTest = sArenaMixin.Test
function sArenaMixin:Test(...)
    local result = originalTest(self, ...)
    HideExtrasSoon(self)
    return result
end

local originalPreviewLayout = sArenaMixin.PreviewLayout
function sArenaMixin:PreviewLayout(...)
    local result = originalPreviewLayout(self, ...)
    HideExtrasSoon(self)
    return result
end
