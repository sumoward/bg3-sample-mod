local gear = Ext.Require("Server/Gear.lua")
local spell = "Shout_BG3BestInSlot_Summon"
local summon = {}

-- Index the template table by slot without maintaining a second list by hand.
local templatesBySlot = {}
local slots = {}
for template, item in pairs(gear) do
    templatesBySlot[item.slot] = template
    slots[#slots + 1] = item.slot
end
table.sort(slots)

local function log(message)
    Ext.Utils.Print("[BG3 Best in Slot] " .. message)
end

local function getEquippedTemplates(character)
    local equipped = {}
    for _, item in pairs(gear) do
        local equippedItem = Osi.GetEquippedItem(character, item.equippedSlot)
        local template = equippedItem and Osi.GetTemplate(equippedItem)
        if template then
            -- Osiris may return "template_name_UUID" rather than a bare UUID.
            equipped[template:sub(-36):lower()] = true
        end
    end
    return equipped
end

local function grant(character, requestedSlots)
    local equipped = getEquippedTemplates(character)
    local added, skipped = 0, 0
    for _, slot in ipairs(requestedSlots) do
        local template = templatesBySlot[slot]
        if equipped[template] or (Osi.TemplateIsInInventory(template, character) or 0) > 0 then
            skipped = skipped + 1
        else
            Osi.TemplateAddTo(template, character, 1, 1)
            added = added + 1
        end
    end
    log(("Requested %d new item(s); skipped %d already owned."):format(added, skipped))
end

local function teachSpell(character)
    -- HasSpell returns an integer, and unlike some languages Lua treats 0 as true.
    if Osi.HasSpell(character, spell) == 0 then
        Osi.AddSpell(character, spell, 1)
    end
end

function summon.register()
    Ext.Osiris.RegisterListener("LevelGameplayReady", 2, "after", function(_, isEditorMode)
        local host = isEditorMode == 0 and Osi.GetHostCharacter()
        if host then
            teachSpell(host)
        end
    end)

    -- A Shout is a self-targeted Stats spell. The cast event does the work in Lua.
    Ext.Osiris.RegisterListener("CastedSpell", 5, "after", function(caster, spellId)
        if spellId == spell and Osi.IsPlayer(caster) == 1 then
            grant(caster, slots)
        end
    end)

    Ext.RegisterConsoleCommand("bis", function(_, action, slot)
        if action == "list" then
            for _, key in ipairs(slots) do
                log(key .. ": " .. gear[templatesBySlot[key]].name)
            end
            return
        end

        slot = (slot or "all"):lower()
        if action ~= "learn" and (action ~= "summon" or (slot ~= "all" and not templatesBySlot[slot])) then
            log("Usage: !bis summon [slot|all], !bis list, or !bis learn")
            return
        end

        local host = Osi.GetHostCharacter()
        if not host then
            log("Load a save with a host character first.")
            return
        end
        if action == "learn" then
            teachSpell(host)
        else
            grant(host, slot == "all" and slots or {slot})
        end
    end)
end

return summon
