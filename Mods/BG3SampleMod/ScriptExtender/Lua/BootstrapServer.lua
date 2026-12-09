-- Ext.Require loads files relative to this mod's ScriptExtender/Lua directory.
-- The returned table is shared by both modules in this server Lua state.
local settings = Ext.Require("Server/Settings.lua")
local events = Ext.Require("Server/Events.lua")

settings.registerConsoleCommand()
events.registerListeners(settings)
Ext.Utils.Print("[BG3 Sample] Server Lua loaded. Try !bg3sample status in the server console.")
