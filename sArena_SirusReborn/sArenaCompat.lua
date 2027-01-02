-- 5.4.8 compatibility shims for sArena Sirus Reborn.
-- Provides the small part of the modern client API that the addon expects.

local function SpellInfo(id)
    if type(GetSpellInfo) ~= "function" then return end
    local name, rank, icon, castTime, minRange, maxRange, spellID = GetSpellInfo(id)
    if not name then return end
    return {
        name = name,
        rank = rank,
        iconID = icon,
        castTime = castTime,
        minRange = minRange,
        maxRange = maxRange,
        spellID = spellID or id,
    }
end

local function SpellTexture(id)
    if type(GetSpellInfo) ~= "function" then return end
    return select(3, GetSpellInfo(id))
end

local function SpellName(id)
    if type(GetSpellInfo) ~= "function" then return end
    return select(1, GetSpellInfo(id))
end

C_CVar = C_CVar or {}
C_CVar.GetCVar = C_CVar.GetCVar or function(name)
    return GetCVar and GetCVar(name)
end
C_CVar.GetCVarBool = C_CVar.GetCVarBool or function(name)
    if GetCVarBool then
        return GetCVarBool(name)
    end
    local value = GetCVar and GetCVar(name)
    return value == "1" or value == "true"
end
C_CVar.SetCVar = C_CVar.SetCVar or function(name, value)
    if SetCVar then
        SetCVar(name, value)
    end
end

-- C_ClassColor.GetClassColor is native (verified), no shim needed.

C_PlayerInfo.GUIDIsPlayer = C_PlayerInfo.GUIDIsPlayer or function(guid)
    if not guid or not GetPlayerInfoByGUID then
        return false
    end
    local _, class = GetPlayerInfoByGUID(guid)
    return class ~= nil
end

-- Added long after 5.4.8; sArena's class fallback no longer calls it (the MoP
-- path always uses UnitClass), so no global shim is needed.


C_Commentator = C_Commentator or {}
C_Commentator.GetDampeningPercent = C_Commentator.GetDampeningPercent or function()
    return 0
end

C_DurationUtil = C_DurationUtil or {}
C_DurationUtil.CreateDuration = C_DurationUtil.CreateDuration or function()
    local duration = {
        startTime = 0,
        duration = 0,
    }
    function duration:SetTimeFromStart(startTime, length)
        self.startTime = startTime or 0
        self.duration = length or 0
        return self
    end
    return duration
end

function sArenaSetCooldownFromDurationObject(cooldown, duration)
    if not cooldown then
        return
    end
    if cooldown.SetCooldownFromDurationObject then
        cooldown:SetCooldownFromDurationObject(duration)
    elseif duration then
        cooldown:SetCooldown(duration.startTime or GetTime(), duration.duration or 0)
    else
        cooldown:Clear()
    end
end

C_AddOns.GetAddOnMetadata = C_AddOns.GetAddOnMetadata or function(addon, field)
    return GetAddOnMetadata and GetAddOnMetadata(addon, field)
end
C_AddOns.IsAddOnLoaded = C_AddOns.IsAddOnLoaded or function(addon)
    return IsAddOnLoaded and IsAddOnLoaded(addon) or false
end
C_AddOns.DisableAddOn = C_AddOns.DisableAddOn or function(addon)
    if DisableAddOn then DisableAddOn(addon) end
end
C_AddOns.EnableAddOn = C_AddOns.EnableAddOn or function(addon)
    if EnableAddOn then EnableAddOn(addon) end
end

C_Spell.GetSpellInfo = C_Spell.GetSpellInfo or SpellInfo
C_Spell.GetSpellName = C_Spell.GetSpellName or SpellName
C_Spell.GetSpellTexture = C_Spell.GetSpellTexture or SpellTexture
C_Spell.GetSpellDescription = C_Spell.GetSpellDescription or function() return "" end
-- C_Spell.IsSpellCrowdControl is native (verified).
C_Spell.RequestLoadSpellData = C_Spell.RequestLoadSpellData or function() end
C_Spell.IsSpellInRange = C_Spell.IsSpellInRange or function(spell, unit)
    return IsSpellInRange and IsSpellInRange(spell, unit)
end
C_Spell.GetSpellCooldown = C_Spell.GetSpellCooldown or function(spell)
    local start, duration, enabled = GetSpellCooldown(spell)
    return { startTime = start, duration = duration, isEnabled = enabled }
end
C_Spell.GetSpellCooldownDuration = C_Spell.GetSpellCooldownDuration or function(spell)
    local start, duration = GetSpellCooldown(spell)
    return {
        startTime = start,
        duration = duration,
    }
end

-- WOW_PROJECT_ID and its constants are not available in 5.4.8.
if not WOW_PROJECT_ID then
    WOW_PROJECT_ID = 5
end
WOW_PROJECT_MAINLINE = WOW_PROJECT_MAINLINE or 1
WOW_PROJECT_MISTS = WOW_PROJECT_MISTS or 5

local function AuraData(unit, index, filter)
    local name, rank, icon, count, debuffType, duration, expirationTime,
        sourceUnit, isStealable, _, spellID = UnitAura(unit, index, filter)
    if not name then return end
    return {
        name = name,
        icon = icon,
        applications = count,
        dispelName = debuffType,
        duration = duration,
        expirationTime = expirationTime,
        sourceUnit = sourceUnit,
        isStealable = isStealable,
        spellId = spellID,
    }
end
C_UnitAuras.GetAuraDataByIndex = C_UnitAuras.GetAuraDataByIndex or AuraData
C_UnitAuras.GetPlayerAuraBySpellID = C_UnitAuras.GetPlayerAuraBySpellID or function(spellID)
    for i = 1, 40 do
        local aura = AuraData("player", i, "HELPFUL|HARMFUL")
        if not aura then break end
        if aura.spellId == spellID then return aura end
    end
end

-- Native: GetActiveMatchState, RequestCrowdControlSpell, GetArenaCrowdControlInfo.
C_PvP.IsSoloShuffle = C_PvP.IsSoloShuffle or function() return false end
C_PvP.GetActiveMatchDuration = C_PvP.GetActiveMatchDuration or function()
    if GetBattlefieldInstanceRunTime then
        local t = GetBattlefieldInstanceRunTime()
        if t and t > 0 then return t / 1000 end
    end
end
C_PvP.GetArenaCrowdControlDuration = C_PvP.GetArenaCrowdControlDuration or function() return nil end

-- AuraUtil.FindAuraByName is provided by the client (AuraUtil has 20 members).


-- Minimal casting bar used by the MoP layout. Keep it under a private name:
-- overwriting Blizzard's CastingBarMixin would taint every cast bar on the
-- client (including the target frame's cast bar).
sArenaCastingBarMixin = sArenaCastingBarMixin or {}
function sArenaCastingBarMixin:OnLoad(unit)
    self.unit = unit
    self.casting = false
    self.channeling = false
    self:RegisterEvent("UNIT_SPELLCAST_START")
    self:RegisterEvent("UNIT_SPELLCAST_STOP")
    self:RegisterEvent("UNIT_SPELLCAST_FAILED")
    self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
    self:RegisterEvent("UNIT_SPELLCAST_DELAYED")
    self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
    self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")
    self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    self:SetMinMaxValues(0, 1)
    self:Hide()
end

function sArenaCastingBarMixin:SetUnit(unit)
    self.unit = unit
end

local function CastInfo(unit, channel)
    local info = channel and { UnitChannelInfo(unit) } or { UnitCastingInfo(unit) }
    if not info[1] then return end

    -- This client returns: name, displayName, texture, spellID?, startTimeMS, endTimeMS, ...
    -- (the client's own CastingBarFrame takes the 5th value as startTime and the
    -- 6th as endTime). The texture is the 3rd value, not the 4th.
    local icon = info[3]
    local startTime, endTime = info[5], info[6]

    if type(startTime) ~= "number" or type(endTime) ~= "number"
        or startTime < 1000 or endTime < 1000
    then
        startTime, endTime = nil, nil
        for i = 1, #info - 1 do
            if type(info[i]) == "number" and info[i] > 1000000
                and type(info[i + 1]) == "number"
            then
                startTime, endTime = info[i], info[i + 1]
                break
            end
        end
    end

    if type(icon) ~= "string" or icon == "" then
        icon = "Interface\\Icons\\INV_Misc_QuestionMark"
    end

    return info[1], icon, startTime, endTime
end

function sArenaCastingBarMixin:StartCast(unit, spell, icon, startTime, endTime, channel)
    if self.unit ~= unit or not startTime or not endTime then return end
    self.casting, self.channeling = not channel, channel
    self.startTime, self.endTime = startTime / 1000, endTime / 1000
    self.Text:SetText(spell or "")
    if type(icon) ~= "string" or icon == "" then
        icon = "Interface\\Icons\\INV_Misc_QuestionMark"
    end
    self.Icon:SetTexture(icon)
    self:SetValue(channel and 1 or 0)
    self:Show()
end

function sArenaCastingBarMixin:OnEvent(event, unit)
    if unit ~= self.unit then return end
    if event == "UNIT_SPELLCAST_START" then
        local spell, icon, startTime, endTime = CastInfo(unit, false)
        self:StartCast(unit, spell, icon, startTime, endTime, false)
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        local spell, icon, startTime, endTime = CastInfo(unit, true)
        self:StartCast(unit, spell, icon, startTime, endTime, true)
    elseif event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
        local channel = self.channeling
        local spell, icon, startTime, endTime = CastInfo(unit, channel)
        if startTime and endTime then
            self.startTime, self.endTime = startTime / 1000, endTime / 1000
        end
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_FAILED"
        or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        self.casting, self.channeling = false, false
        self:Hide()
    end
end

function sArenaCastingBarMixin:OnUpdate()
    if not (self.casting or self.channeling) or not self.startTime or not self.endTime then return end
    local duration = self.endTime - self.startTime
    if duration <= 0 then return end
    local elapsed = GetTime() - self.startTime
    local value = elapsed / duration
    if value >= 1 then
        self.casting, self.channeling = false, false
        self:Hide()
        return
    end
    if self.channeling then value = 1 - value end
    self:SetValue(value)
end

function sArenaCastingBarMixin:OnShow() end

-- 5.4.8 uses CooldownFrame_Clear() instead of the modern :Clear() method.
function sArenaClearCooldown(frame)
    if not frame then return end
    if CooldownFrame_Clear then
        CooldownFrame_Clear(frame)
    elseif frame.SetCooldown then
        frame:SetCooldown(0, 0)
    end
end

-- 5.4.8 cooldowns don't have GetCountdownFontString().
local countdownFallback
function sArenaGetCountdownFontString(frame)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:GetObjectType() == "FontString" then
            return region
        end
    end
    if not countdownFallback then
        countdownFallback = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        countdownFallback.fontFile = countdownFallback:GetFont()
        countdownFallback:Hide()
    end
    return countdownFallback
end

function sArenaSetVertexColorFromBoolean(texture, condition, trueColor, falseColor)
    local color = condition and trueColor or falseColor
    if color then
        texture:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
    end
end

function sArenaSetAlphaFromBoolean(region, condition, trueValue, falseValue)
    region:SetAlpha(condition and trueValue or falseValue)
end

function sArenaSetColorTexture(region, r, g, b, a)
    if region.SetColorTexture then
        region.SetColorTexture(region, r, g, b, a)
    else
        region:SetTexture("Interface\\Buttons\\WHITE8X8")
        region:SetVertexColor(r, g, b, a or 1)
    end
end

function sArenaSetUseCircularEdge(frame, value)
    if frame.SetUseCircularEdge then frame:SetUseCircularEdge(value) end
end
function sArenaSetReverse(frame, value)
    if frame.SetReverse then frame:SetReverse(value) end
end
function sArenaSetSwipeColor(frame, r, g, b, a)
    if frame.SetSwipeColor then frame:SetSwipeColor(r, g, b, a) end
end
function sArenaSetSwipeTexture(frame, texture)
    if type(texture) == "number" then texture = "Interface\\Buttons\\WHITE8X8" end
    if frame.SetSwipeTexture then frame:SetSwipeTexture(texture) end
end
function sArenaSetDrawBling(frame, value)
    if frame.SetDrawBling then frame:SetDrawBling(value) end
end
function sArenaSetHideCountdownNumbers(frame, value)
    if frame.SetHideCountdownNumbers then frame:SetHideCountdownNumbers(value) end
end
function sArenaSetTexelSnappingBias(texture, value)
    if texture.SetTexelSnappingBias then texture:SetTexelSnappingBias(value) end
end
function sArenaSetSnapToPixelGrid(texture, value)
    if texture.SetSnapToPixelGrid then texture:SetSnapToPixelGrid(value) end
end
-- SetAtlas() on this client does not always apply the sub-region of the atlas
-- (the texture is switched to the atlas sheet but the texcoords stay 0..1).
-- Resolve the atlas through C_Texture.GetAtlasInfo / S_ATLAS_STORAGE instead.
function sArenaSetAtlas(texture, atlas)
    if not texture or not atlas then return end

    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
    if not (info and info.filename and info.leftTexCoord) then
        local raw = S_ATLAS_STORAGE and S_ATLAS_STORAGE[atlas]
        if raw then
            info = {
                filename = raw[9],
                leftTexCoord = raw[3],
                rightTexCoord = raw[4],
                topTexCoord = raw[5],
                bottomTexCoord = raw[6],
            }
        end
    end

    if info and info.filename and info.leftTexCoord then
        texture:SetTexture(info.filename)
        texture:SetTexCoord(info.leftTexCoord, info.rightTexCoord,
                            info.topTexCoord, info.bottomTexCoord)
    else
        texture:SetAtlas(atlas)
    end
end

function sArenaSetCountdownMillisecondsThreshold(frame, value)
    if frame.SetCountdownMillisecondsThreshold then frame:SetCountdownMillisecondsThreshold(value) end
end

local dummyMask = {}
function dummyMask:SetTexture() end
function dummyMask:SetPoint() end
function dummyMask:SetAllPoints() end
function dummyMask:Show() end
function dummyMask:Hide() end
function sArenaCreateMaskTexture(frame)
    if frame.CreateMaskTexture then
        return frame:CreateMaskTexture()
    end
    return dummyMask
end
function sArenaAddMaskTexture(texture, mask)
    if texture.AddMaskTexture then
        texture:AddMaskTexture(mask)
    end
end
function sArenaRemoveMaskTexture(texture, mask)
    if texture.RemoveMaskTexture then
        texture:RemoveMaskTexture(mask)
    end
end

-- CreateTexturePool is provided by the client itself
-- (interface/sharedxml/pools.lua) - never shadow it.
