-- A local table makes an ordinary Lua module. Its values are not written to a save.
local settings = {
    logEvents = true,
}

function settings.registerConsoleCommand()
    -- The callback receives the command name first, then any arguments as strings.
    Ext.RegisterConsoleCommand("bg3sample", function(_, action)
        if action == "on" then
            settings.logEvents = true
        elseif action == "off" then
            settings.logEvents = false
        elseif action ~= "status" then
            Ext.Utils.Print("[BG3 Sample] Usage: !bg3sample <on|off|status>")
            return
        end

        local state = settings.logEvents and "on" or "off"
        Ext.Utils.Print("[BG3 Sample] Event logging is " .. state .. ".")
    end)
end

return settings
