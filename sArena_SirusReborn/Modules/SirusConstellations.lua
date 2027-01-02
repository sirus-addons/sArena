local constellations2Spells = {
	[371796] = {
		id = 375015,
		icon = select(3, GetSpellInfo(375015)),
		cd = 120,
	},
	[371804] = {
		id = 374992,
		icon = select(3, GetSpellInfo(374992)),
		cd = 120,
	},
	[371798] = {
		id = 374999,
		icon = select(3, GetSpellInfo(374999)),
		cd = 120,
	},
	[371808] = {
		id = 375038,
		icon = select(3, GetSpellInfo(375038)),
		cd = 120,
	},
	[371795] = {
		id = 374997,
		icon = select(3, GetSpellInfo(374997)),
		cd = 120,
	},
	[371791] = {
		id = 375020,
		icon = select(3, GetSpellInfo(375020)),
		cd = 120,
	},
	[371801] = {
		id = 374988,
		icon = select(3, GetSpellInfo(374988)),
		cd = 120,
	},
	[371803] = {
		id = 375024,
		icon = select(3, GetSpellInfo(375024)),
		cd = 120,
	},
	[371788] = { --синд
		id = 375001,
		alt = {["316421"] = 1, ["302387"] = 1, ["316419"] = 1, ["316420"] = 1},
		icon = select(3, GetSpellInfo(375001)),
		cd = 120,
	},
	[371805] = {
		id = 374994,
		icon = select(3, GetSpellInfo(374994)),
		cd = 120,
	},
	[371806] = {
		id = 374996,
		icon = select(3, GetSpellInfo(374996)),
		cd = 120,
	},
	[371800] = {
		id = 375018,
		icon = select(3, GetSpellInfo(375018)),
		cd = 120,
	},
	[371802] = {
		id = 375035,
		icon = select(3, GetSpellInfo(375035)),
		cd = 120,
	},
	[371792] = {
		id = 375016,
		icon = select(3, GetSpellInfo(375016)),
		cd = 120,
	},
	[371794] = {
		id = 375019,
		icon = select(3, GetSpellInfo(375019)),
		cd = 120,
	},
	[371809] = {
		id = 375022,
		icon = select(3, GetSpellInfo(375022)),
		cd = 120,
	},
	[371799] = {
		id = 375006,
		icon = select(3, GetSpellInfo(375006)),
		cd = 120,
	},
	[371807] = {
		id = 375026,
		icon = select(3, GetSpellInfo(375026)),
		cd = 120,
	},
	[371789] = {
		id = 375029,
		icon = select(3, GetSpellInfo(375029)),
		cd = 120,
	},
	[371793] = {
		id = 375010,
		icon = select(3, GetSpellInfo(375010)),
		cd = 120,
	},
	[371810] = {
		id = 375013,
		icon = select(3, GetSpellInfo(375013)),
		cd = 120,
	},
	[371797] = {
		id = 375033,
		icon = select(3, GetSpellInfo(375033)),
		cd = 120,
	},
	[371790] = {
		id = 375040,
		icon = select(3, GetSpellInfo(375040)),
		cd = 120,
	},
	None = {
		id = nil,
		icon = "Interface\\Icons\\inv_misc_questionmark",
		cd = 0,
	},
}

local constellations = {
    [1] = 371796,
    [2] = 371804,
    [3] = 371805,
    [4] = 371788,
    [5] = 371798,
    [6] = 371803,
    [7] = 371802,
    [8] = 371801,
    [9] = 371806,
    [10] = 371800,
    [11] = 371791,
    [12] = 371808,
    [13] = 371794,
    [14] = 371792,
    [15] = 371809,
    [16] = 371799,
    [17] = 371807,
    [18] = 371795,
    [19] = 371789,
    [20] = 371793,
    [21] = 371810,
    [22] = 371797,
    [23] = 371790,
    [24] = "None",
}

local overallCooldown = {
    [371796] = 90,
    [371804] = 45,
}

local constellationNames = {
    [371796] = "Human",
    [371804] = "Scourge",
    [371805] = "Tauren",
    [371788] = "BloodElf",
    [371798] = "Naga",
    [371803] = "Queldo",
    [371802] = "Pandaren",
    [371801] = "Orc",
    [371806] = "Troll",
    [371800] = "NightElf",
    [371791] = "Draenei",
    [371808] = "Vulpera",
    [371794] = "Gnome",
    [371792] = "Dwarf",
    [371809] = "Worgen",
    [371799] = "Nightborne",
    [371807] = "VoidElf",
    [371795] = "Goblin",
    [371789] = "DarkIronDwarf",
    [371793] = "Eredar",
    [371810] = "ZandalariTroll",
    [371797] = "Lightforged",
    [371790] = "Dracthyr",
}

local constellationFallbackIcons = {
    Human = "Interface\\Icons\\Human_Lion",
    Scourge = "Interface\\Icons\\Scourge_Ghoul",
    Naga = "Interface\\Icons\\Naga_Snake",
    Vulpera = "Interface\\Icons\\Vulpera_Fox",
    Goblin = "Interface\\Icons\\Goblin_Merchant",
    Draenei = "Interface\\Icons\\Draenei_Wanderer",
    Orc = "Interface\\Icons\\Orc_Barbarian",
    Queldo = "Interface\\Icons\\Queldo_Aristocrat",
    BloodElf = "Interface\\Icons\\BloodElf_Phoenix",
    Tauren = "Interface\\Icons\\Tauren_Bull",
    Troll = "Interface\\Icons\\Troll_Voodoo",
    NightElf = "Interface\\Icons\\NightElf_Sentinel",
    Pandaren = "Interface\\Icons\\Pandaren_Harmony",
    Dwarf = "Interface\\Icons\\Dwarf_Anvil",
    Gnome = "Interface\\Icons\\Gnome_Inventor",
    Worgen = "Interface\\Icons\\Worgen_Wolf",
    Nightborne = "Interface\\Icons\\Nightborne_Magister",
    VoidElf = "Interface\\Icons\\VoidElf_Faceless",
    DarkIronDwarf = "Interface\\Icons\\DarkIronDwarf_Vulkan",
    Eredar = "Interface\\Icons\\Eredar_Demon",
    ZandalariTroll = "Interface\\Icons\\ZandalariTroll_Lizard",
    Lightforged = "Interface\\Icons\\Lightforged_Naaru",
    Dracthyr = "Interface\\Icons\\Dracthyr_Dragon",
}

for auraID, data in pairs(constellations2Spells) do
    if type(data.icon) ~= "string" or data.icon == "" then
        data.icon = constellationFallbackIcons[constellationNames[auraID]] or "Interface\\Icons\\INV_Misc_QuestionMark"
    end
end

sArenaMixin.racialSpells = {}
for _, data in pairs(constellations2Spells) do
    if data.id then
        sArenaMixin.racialSpells[data.id] = data.cd
    end
    if data.alt then
        for alt in pairs(data.alt) do
            sArenaMixin.racialSpells[tonumber(alt)] = data.cd
        end
    end
end
sArenaMixin.racialData = {}
sArenaMixin.defaultSettings.profile.racialCategories = {}
for auraID, data in pairs(constellations2Spells) do
    local name = constellationNames[auraID]
    if name then
        data.name = name
        sArenaMixin.racialData[name] = {
            texture = data.icon,
            spellID = data.id,
            sharedCD = overallCooldown[auraID],
            auraID = auraID,
        }
        sArenaMixin.defaultSettings.profile.racialCategories[name] = true
        if sArenaMixin.L then
            sArenaMixin.L["Race_" .. name] = name
        end
    end
end
if sArenaMixin.L then
    sArenaMixin.L["Category_Racials"] = "Constellations"
    sArenaMixin.L["Racial_EnableAll"] = "Enable all constellations"
    sArenaMixin.L["Racial_DisableAll"] = "Disable all constellations"
end

function sArenaRandomConstellation()
    local list = {}
    for _, auraID in pairs(constellations) do
        local data = constellations2Spells[auraID]
        if data and data.id then
            list[#list + 1] = data
        end
    end
    if #list == 0 then return end
    return list[math.random(#list)]
end

local bySpellID = {}
for auraID, data in pairs(constellations2Spells) do
    if data.id then
        bySpellID[data.id] = data
    end
    if data.alt then
        for alt in pairs(data.alt) do
            bySpellID[tonumber(alt)] = data
        end
    end
end

local function GetArenaFrame(unit)
    if not _G.sArena then return end
    for i = 1, 5 do
        if UnitGUID("arena" .. i) == UnitGUID(unit) then
            return _G.sArena["arena" .. i]
        end
    end
end

function sArenaFrameMixin:UpdateSirusConstellation()
    if not self.unit or not self.Racial then return end
    self.sirusConstellation = nil
    self.Racial.Texture:SetTexture(nil)
    for i = 1, 40 do
        local _, _, icon, _, _, _, _, _, _, _, spellID = UnitAura(self.unit, i, "HARMFUL")
        if not spellID then break end
        local data = constellations2Spells[spellID]
        local profile = self.parent and self.parent.db and self.parent.db.profile
        if data and (not profile or not profile.racialCategories or profile.racialCategories[data.name] ~= false) then
            self.sirusConstellation = data
            self.Racial.Texture:SetTexture(data.icon)
            if overallCooldown[spellID] and self.Trinket then
                self.Trinket.Cooldown:SetCooldown(GetTime(), overallCooldown[spellID])
            end
            return
        end
    end
end

function sArenaFrameMixin:UpdateRacial()
    -- Sirus constellations replace the standard racial icon entirely.
    self.race = nil
    self.localizedRace = nil
    self:UpdateSirusConstellation()
end

function sArenaFrameMixin:FindRacial(spellID)
    local data = bySpellID[spellID]
    local profile = self.parent and self.parent.db and self.parent.db.profile
    if data and (not profile or not profile.racialCategories or profile.racialCategories[data.name] ~= false) then
        self.sirusConstellation = data
        self.Racial.Texture:SetTexture(data.icon)
        self.Racial.Cooldown:SetCooldown(GetTime(), data.cd)
    end
end

function sArenaFrameMixin:GetRacialDuration()
    return self.sirusConstellation and self.sirusConstellation.cd
end

function sArenaFrameMixin:GetSharedCD()
    local data = self.sirusConstellation
    if not data then return end
    for auraID, cooldown in pairs(overallCooldown) do
        if constellations2Spells[auraID] == data then
            return cooldown
        end
    end
end

function sArenaFrameMixin:ResetRacial()
    self.race = nil
    self.localizedRace = nil
    self.sirusConstellation = nil
    self.updateRacialOnTrinketSlot = nil
    self.sharedRacialCDActive = nil
    if self.Racial then
        self.Racial.Texture:SetTexture(nil)
        self.Racial.Cooldown:Clear()
    end
    self:UpdateRacial()
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "UNIT_AURA" then
        local unit = ...
        if unit and unit:find("^arena") then
            local frame = GetArenaFrame(unit)
            if frame then frame:UpdateSirusConstellation() end
        end
        return
    end

    local _, combatEvent, _, sourceGUID, _, _, _, _, _, _, _, spellID = ...
    if combatEvent ~= "SPELL_CAST_SUCCESS" then return end
    for i = 1, 5 do
        local unit = "arena" .. i
        if UnitGUID(unit) == sourceGUID then
            local frame = _G.sArena and _G.sArena["arena" .. i]
            if frame then frame:FindRacial(spellID) end
            return
        end
    end
end)
