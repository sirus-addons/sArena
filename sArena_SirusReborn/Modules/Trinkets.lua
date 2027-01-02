-- Copyright (c) 2026 Bodify. All rights reserved.
-- This file is part of the sArena Sirus Reborn addon.
-- No portion of this file may be copied, modified, redistributed, or used
-- in other projects without explicit prior written permission from the author.

local isRetail = sArenaMixin.isRetail
local isMidnight = sArenaMixin.isMidnight
local isTBC = sArenaMixin.isTBC
local useHardcodedTrinketDuration = sArenaMixin.useHardcodedTrinketDuration
local LSM = LibStub("LibSharedMedia-3.0")

function sArenaFrameMixin:GetFactionTrinketIcon()
    local faction, _ = UnitFactionGroup(self.unit)
    if (faction == "Alliance") then
        return "Interface\\Icons\\INV_Jewelry_TrinketPVP_01"
    else
        return "Interface\\Icons\\INV_Jewelry_TrinketPVP_02"
    end
end

-- Old trinket func for MoP until I can figure out whats going on
function sArenaFrameMixin:FindTrinket()
    local trinket = self.Trinket
    local cdIsShown = trinket.Cooldown:IsShown()
    if not cdIsShown then
        local db = self.parent and self.parent.db
        if db and db.profile.playTrinketSound then
            local isHealer = self.isHealer
            local fileID = isHealer and db.profile.healerTrinketSoundFileID or db.profile.trinketSoundFileID
            local soundName = isHealer and (db.profile.healerTrinketSoundName or "Lossa Trinket") or (db.profile.trinketSoundName or "Lossa Trinket")
            local channel = db.profile.trinketSoundChannel or "Master"
            if fileID and fileID ~= 0 then
                PlaySound(fileID, channel)
            else
                local soundPath = LSM:Fetch(LSM.MediaType.SOUND, soundName)
                if soundPath then
                    PlaySoundFile(soundPath, channel)
                end
            end
        end

        if db and db.profile.trinketUseGlow and (not db.profile.trinketUseGlowHealerOnly or self.isHealer) then
            local LCG = LibStub("LibCustomGlow-1.0", true)
            if LCG then
                local glowColor = db.profile.trinketUseGlowColorEnabled and db.profile.trinketUseGlowColor or nil
                LCG.ButtonGlow_Start(self.Trinket, glowColor)
                if self.trinketGlowTimer then self.trinketGlowTimer:Cancel() end
                self.trinketGlowTimer = C_Timer.NewTimer(1, function()
                    LCG.ButtonGlow_Stop(self.Trinket)
                    self.trinketGlowTimer = nil
                end)
            end
        end
    end

    trinket.cleuUntil = GetTime() + 120
    trinket.Cooldown:SetCooldown(GetTime(), 120)
    trinket.Cooldown:Show()

    if self.Racial.Texture:GetTexture() and not self.Racial.Cooldown:IsShown() then
        local sharedCD = self:GetSharedCD()
        if sharedCD then
            self.Racial.Cooldown:SetCooldown(GetTime(), sharedCD)
        end
    end
end

function sArenaFrameMixin:UpdateTrinketIcon(available)
    local colors = self.parent.db.profile.trinketColors
    local keepTexture = self.parent.db.profile.colorTrinketKeepTexture
    if available then
        if self.parent.db.profile.colorTrinket then
            if keepTexture then
                self.Trinket.Texture:SetDesaturated(true)
            else
                self.Trinket.Texture:SetTexture("Interface\\Buttons\\WHITE8X8")
            end
            self.Trinket.Texture:SetVertexColor(unpack(colors.available))
        else
            self.Trinket.Texture:SetDesaturated(false)
        end
    else
        if self.parent.db.profile.colorTrinket then
            if not self.Trinket.spellID then
                self.Trinket.Texture:SetTexture(nil)
            else
                if keepTexture then
                    self.Trinket.Texture:SetDesaturated(true)
                else
                    self.Trinket.Texture:SetTexture("Interface\\Buttons\\WHITE8X8")
                end
                self.Trinket.Texture:SetVertexColor(unpack(colors.used))
            end
        else
            self.Trinket.Texture:SetDesaturated(self.parent.db.profile.desaturateTrinketCD)
        end
    end
end

function sArenaFrameMixin:GetArenaCCInfo()
    local unit = self.unit
    if isMidnight then
        local durationObj = C_PvP.GetArenaCrowdControlDuration(unit)
        return durationObj
    end

    -- Current client arena frames use C_PvP.GetArenaCrowdControlInfo(unit):
    -- returns spellID, startTimeMs, durationMs. Convert to seconds for SetCooldown.
    if C_PvP and type(C_PvP.GetArenaCrowdControlInfo) == "function" then
        local ok, spellID, startTimeMs, durationMs = pcall(C_PvP.GetArenaCrowdControlInfo, unit)
        if ok then
            spellID = tonumber(spellID)
            if not spellID or spellID <= 0 then
                return nil, 0, 0
            end
            return spellID, (tonumber(startTimeMs) or 0) / 1000, (tonumber(durationMs) or 0) / 1000
        end
    end

    -- Fallback for servers that do not populate the crowd-control API.
    if useHardcodedTrinketDuration then
        return self.Trinket.spellID, GetTime(), 120
    end
end

function sArenaFrameMixin:UpdateTrinket()
    if isMidnight then return end
    if not (self.Trinket and self.parent and self.parent.db) then return end

    local spellID, startTime, duration = self:GetArenaCCInfo()
    if not spellID then return end

    -- Keep the icon slot in sync with the spell reported by the crowd-control
    -- API even if ARENA_CROWD_CONTROL_SPELL_UPDATE was missed.
    if not self.Trinket.spellID then
        self.Trinket.spellID = spellID
        if not self.Trinket.Texture:GetTexture() then
            local trinketTexture = isRetail and (select(3, GetSpellInfo(spellID))) or self:GetFactionTrinketIcon()
            if trinketTexture then
                self.Trinket.Texture:SetTexture(trinketTexture)
            end
        end
    end

    local profile = self.parent.db.profile
    local colors = profile.trinketColors
    local hasCooldown = startTime and duration and startTime > 0 and duration > 0
    if hasCooldown then
        self.Trinket.cleuUntil = nil
        local currentTexture = self.Trinket.Texture:GetTexture()
        if currentTexture ~= self.parent.noTrinketTexture then
            if not self.Trinket.Cooldown:IsShown() then
                local db = self.parent and self.parent.db
                if db and profile.playTrinketSound then
                    local isHealer = self.isHealer
                    local fileID = isHealer and profile.healerTrinketSoundFileID or profile.trinketSoundFileID
                    local soundName = isHealer and (profile.healerTrinketSoundName or "Lossa Trinket") or (profile.trinketSoundName or "Lossa Trinket")
                    local channel = profile.trinketSoundChannel or "Master"
                    if fileID and fileID ~= 0 then
                        PlaySound(fileID, channel)
                    else
                        local soundPath = LSM:Fetch(LSM.MediaType.SOUND, soundName)
                        if soundPath then
                            PlaySoundFile(soundPath, channel)
                        end
                    end
                end

                if db and profile.trinketUseGlow and (not profile.trinketUseGlowHealerOnly or self.isHealer) then
                    local LCG = LibStub("LibCustomGlow-1.0", true)
                    if LCG then
                        local glowColor = profile.trinketUseGlowColorEnabled and profile.trinketUseGlowColor or nil
                        LCG.ButtonGlow_Start(self.Trinket, glowColor)
                        if self.trinketGlowTimer then self.trinketGlowTimer:Cancel() end
                        self.trinketGlowTimer = C_Timer.NewTimer(1, function()
                            LCG.ButtonGlow_Stop(self.Trinket)
                            self.trinketGlowTimer = nil
                        end)
                    end
                end
            end
            self.Trinket.Cooldown:SetCooldown(startTime, duration)
        end
        if profile.colorTrinket then
            if profile.colorTrinketKeepTexture then
                self.Trinket.Texture:SetDesaturated(true)
            else
                self.Trinket.Texture:SetTexture("Interface\\Buttons\\WHITE8X8")
            end
            self.Trinket.Texture:SetVertexColor(unpack(colors.used))
        else
            self.Trinket.Texture:SetDesaturated(profile.desaturateTrinketCD)
        end
    else
        -- The Sirus server reports a trinket spell ID but no crowd-control
        -- timing, and UpdatePlayer() runs every 2 seconds in arena. Do not let
        -- an empty API reply wipe the cooldown started from the combat log.
        if self.Trinket.cleuUntil and GetTime() < self.Trinket.cleuUntil then
            return
        end
        self.Trinket.cleuUntil = nil
        self.Trinket.Cooldown:Clear()
        if profile.colorTrinket then
            if profile.colorTrinketKeepTexture then
                self.Trinket.Texture:SetDesaturated(true)
            else
                self.Trinket.Texture:SetTexture("Interface\\Buttons\\WHITE8X8")
            end
            self.Trinket.Texture:SetVertexColor(unpack(colors.available))
        else
            self.Trinket.Texture:SetDesaturated(false)
        end
    end
end

function sArenaFrameMixin:ResetTrinket()
    self.updateRacialOnTrinketSlot = nil
    self.Trinket.cleuUntil = nil
    self.Trinket.spellID = nil
    self.Trinket.Texture:SetTexture(nil)
    self.Trinket.Texture:SetVertexColor(1, 1, 1)
    self.Trinket.Texture:SetDesaturated(false)
    self.Trinket.Cooldown:Clear()
end

-- On the current client the native C_PvP.GetArenaCrowdControlInfo API and
-- ARENA_CROWD_CONTROL_SPELL_UPDATE event drive the trinket slot. Keep the old
-- combat-log tracker only as a fallback for servers/clients without that API.
if not isRetail and not isMidnight then
    local trinketTracker = CreateFrame("Frame")
    trinketTracker:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    trinketTracker:SetScript("OnEvent", function(_, _, ...)
        local _, subevent, _, sourceGUID, _, _, _, _, _, _, _, spellID = ...
        if subevent ~= "SPELL_CAST_SUCCESS" or spellID ~= 42292 or not sourceGUID then
            return
        end

        local arena = _G.sArena
        if not (arena and arena.arena1) then
            return
        end

        for i = 1, (arena.maxArenaOpponents or 5) do
            local unit = "arena" .. i
            if UnitGUID(unit) == sourceGUID then
                local frame = arena[unit]
                if frame and frame.Trinket then
                    frame.Trinket.spellID = spellID
                    frame.Trinket.Texture:SetTexture(frame:GetFactionTrinketIcon())
                    frame:FindTrinket()
                    frame:UpdateTrinketIcon(false)
                end
                break
            end
        end
    end)
end

