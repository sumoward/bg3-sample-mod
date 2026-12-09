-- Stub only the Script Extender calls used by the actual server bootstrap.
local root = assert(arg[1], "provide the mod's Lua directory")
local logs, listeners, commands = {}, {}, {}
Ext = {
    Require = function(path)
        return dofile(root .. "/" .. path)
    end,
    Utils = {
        Print = function(message)
            logs[#logs + 1] = message
        end,
    },
    Osiris = {
        RegisterListener = function(name, arity, phase, callback)
            listeners[name] = {arity = arity, phase = phase, callback = callback}
        end,
    },
    RegisterConsoleCommand = function(name, callback)
        commands[name] = callback
    end,
}

dofile(root .. "/BootstrapServer.lua")
assert(logs[1] == "[BG3 Sample] Server Lua loaded. Try !bg3sample status in the server console.")
local level = assert(listeners.LevelGameplayStarted)
assert(level.arity == 2 and level.phase == "after")
local combat = assert(listeners.CombatStarted)
assert(combat.arity == 1 and combat.phase == "after")

local command = assert(commands.bg3sample)
command("bg3sample", "status")
assert(logs[#logs] == "[BG3 Sample] Event logging is on.")
level.callback("TestLevel", 0)
assert(logs[#logs] == "[BG3 Sample] Level gameplay started: TestLevel")
combat.callback("test-guid")
assert(logs[#logs] == "[BG3 Sample] Combat started: test-guid")

command("bg3sample", "off")
assert(logs[#logs] == "[BG3 Sample] Event logging is off.")
local count = #logs
level.callback("TestLevel", 0)
combat.callback("test-guid")
assert(#logs == count, "no event messages should be printed while logging is off")
command("bg3sample", "unknown")
assert(logs[#logs] == "[BG3 Sample] Usage: !bg3sample <on|off|status>")
command("bg3sample", "status")
assert(logs[#logs] == "[BG3 Sample] Event logging is off.")

command("bg3sample", "on")
assert(logs[#logs] == "[BG3 Sample] Event logging is on.")
combat.callback("test-guid")
assert(logs[#logs] == "[BG3 Sample] Combat started: test-guid")
print("Mocked server test: listeners and console toggle passed")
