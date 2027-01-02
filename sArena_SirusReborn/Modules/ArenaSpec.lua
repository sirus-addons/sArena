-- Arena opponent spec detection for the 5.4.8 client.
-- The client exposes GetArenaOpponentSpec(index) and
-- GetNumArenaOpponentSpecs(); the values are populated during arena preparation.

sArenaMixin.opponentSpecs = sArenaMixin.opponentSpecs or {}

local function NormalizeArenaIndex(unitOrIndex)
    if type(unitOrIndex) == "number" then
        return unitOrIndex
    end
    local index = tonumber(tostring(unitOrIndex or ""):match("arena(%d+)"))
    return index
end

local function ReadSpecInfo(index)
    if type(GetArenaOpponentSpec) ~= "function" then return nil end
    local ok, specID = pcall(GetArenaOpponentSpec, index)
    if not ok then return nil end
    specID = tonumber(specID)
    if not specID or specID <= 0 then return nil end

    local specName, specIcon, role, class
    if type(GetSpecializationInfoByID) == "function" then
        -- Current client returns: id, name, description, icon, background, role, class.
        local okInfo, id, name, _, icon, _, specRole, specClass = pcall(GetSpecializationInfoByID, specID)
        if okInfo then
            specName, specIcon, role, class = name, icon, specRole, specClass
        end
    end
    if not role and type(GetSpecializationRoleByID) == "function" then
        local okRole, specRole = pcall(GetSpecializationRoleByID, specID)
        if okRole then role = specRole end
    end

    local arenaUnit = "arena" .. index
    local unitClassLocal, unitClass = UnitClass(arenaUnit)
    class = class or unitClass

    return {
        specID = specID,
        specName = specName,
        specIcon = specIcon,
        role = role,
        class = class,
        classLocal = unitClassLocal or (class and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class]) or class,
    }
end

function sArenaMixin:GetArenaOpponentSpecInfo(unitOrIndex)
    local index = NormalizeArenaIndex(unitOrIndex)
    if not index then return nil end

    local info = ReadSpecInfo(index)
    if info then
        self.opponentSpecs[index] = info
        return info
    end

    return self.opponentSpecs[index]
end

function sArenaMixin:GetNumArenaOpponentSpecs()
    if type(GetNumArenaOpponentSpecs) == "function" then
        local ok, count = pcall(GetNumArenaOpponentSpecs)
        if ok and type(count) == "number" then return count end
    end
    return 0
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ARENA_PREP_OPPONENT_SPECIALIZATIONS")
eventFrame:RegisterEvent("ARENA_OPPONENT_UPDATE")
eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "ARENA_PREP_OPPONENT_SPECIALIZATIONS" then
        wipe(sArenaMixin.opponentSpecs)
        for i = 1, math.max(sArenaMixin.maxArenaOpponents or 5, sArenaMixin:GetNumArenaOpponentSpecs()) do
            local info = ReadSpecInfo(i)
            if info then sArenaMixin.opponentSpecs[i] = info end
        end
    elseif event == "ARENA_OPPONENT_UPDATE" then
        local unit = ...
        local index = NormalizeArenaIndex(unit)
        if index then
            local info = ReadSpecInfo(index)
            if info then sArenaMixin.opponentSpecs[index] = info end
        end
    end
end)
