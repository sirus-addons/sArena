-- Russian localization for sArena Sirus Reborn
-- sArena Sirus Reborn Русская локализация

local locale = GetLocale()
if locale ~= "ruRU" then return end

local L = sArenaMixin.L

-- Russian translations will be added here
-- Falls back to English if not translated

L["AuraHighlight_ExternalOnly"] = "Подсветка управляется внешними трекерами аур (например, BigAuras). sArena сама ауры не сканирует, поэтому если включить её без трекера, ничего не подсветится - нужен аддон, который вызывает sArena:SetExternalAuraHighlight(unit, category)."

