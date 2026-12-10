local root = assert(arg[1], "provide the mod's Lua directory")
local listeners, commands, messages = {}, {}, {}
local host, player = "host", "other-player"
local learned, grants, owned = {}, {}, {[host] = {}, [player] = {}}
local helmet = "0a64283a-1fc4-45cd-9e5e-f463f6b762ea"
local ring = "1352a999-76cc-46c5-a67a-26edc2011911"
local spell = "Shout_BG3BestInSlot_Summon"

Ext = {
    Require = function(path) return dofile(root .. "/" .. path) end,
    Osiris = {
        RegisterListener = function(name, arity, phase, callback)
            listeners[name] = {arity = arity, phase = phase, callback = callback}
        end,
    },
    RegisterConsoleCommand = function(name, callback) commands[name] = callback end,
    Utils = {Print = function(message) messages[#messages + 1] = message end},
}
Osi = {
    GetHostCharacter = function() return host end,
    HasSpell = function(character, id)
        assert(character == host and id == spell)
        return #learned
    end,
    AddSpell = function(character, id, notification)
        assert(character == host and id == spell and notification == 1)
        learned[#learned + 1] = id
    end,
    IsPlayer = function(character) return owned[character] and 1 or 0 end,
    GetEquippedItem = function(character, slot)
        -- First-ring pick is already equipped in the second slot.
        return character == host and slot == "Ring2" and "equipped-ring" or nil
    end,
    GetTemplate = function(item)
        assert(item == "equipped-ring")
        return "RingOfProtection_" .. ring:upper()
    end,
    TemplateIsInInventory = function(template, character)
        return owned[character][template] and 1 or 0
    end,
    TemplateAddTo = function(template, character, count, notification)
        assert(count == 1 and notification == 1)
        assert(not owned[character][template], "duplicate inventory grant")
        assert(character ~= host or template ~= ring, "duplicate equipped grant")
        owned[character][template] = true
        grants[#grants + 1] = {template = template, character = character}
    end,
}

dofile(root .. "/BootstrapServer.lua")
local ready = assert(listeners.LevelGameplayReady)
assert(ready.arity == 2 and ready.phase == "after")
local cast = assert(listeners.CastedSpell)
assert(cast.arity == 5 and cast.phase == "after")
local console = assert(commands.bis)

ready.callback("test-level", 1)
assert(#learned == 0, "editor should not learn the spell")
ready.callback("test-level", 0)
ready.callback("test-level", 0)
console("bis", "learn")
assert(#learned == 1, "host should learn the spell exactly once")

local activeHost = host
host = nil
console("bis", "summon", "helmet")
assert(messages[#messages]:find("Load a save", 1, true))
host = activeHost

console("bis", "list")
assert(messages[#messages]:find("underwear:", 1, true))
console("bis", "summon", "not-a-slot")
assert(#grants == 0 and messages[#messages]:find("Usage:", 1, true))
console("bis", "summon", "Helmet")
assert(#grants == 1 and grants[1].template == helmet and grants[1].character == host)
console("bis", "summon", "ring1")
console("bis", "summon", "helmet")
assert(#grants == 1, "repeat commands should skip equipped and carried gear")

cast.callback(host, "Shout_AnotherSpell", "Shout", "", 1)
cast.callback("non-player", spell, "Shout", "", 2)
assert(#grants == 1, "unrelated casts and NPCs must not summon gear")
cast.callback(player, spell, "Shout", "", 3)
local gear = dofile(root .. "/Server/Gear.lua")
local size, slots = 0, {}
for template, item in pairs(gear) do
    assert(not slots[item.slot], "duplicate slot")
    slots[item.slot] = true
    assert(owned[player][template], "the action must grant the caster each entry")
    size = size + 1
end
assert(size == 16)
assert(#grants == size + 1)

console("bis", "summon")
assert(#grants == size * 2 - 1, "slot omitted should grant all except the equipped ring")
cast.callback(host, spell, "Shout", "", 4)
assert(#grants == size * 2 - 1, "repeated full summons should not add duplicates")
print("Mocked best-in-slot test: learn, cast, console and duplicate checks passed")
