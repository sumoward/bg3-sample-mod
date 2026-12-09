local events = {}

function events.registerListeners(settings)
    -- Osiris arity is the number of event parameters, not just the ones we use.
    -- "after" observes the engine event without changing it.
    Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function(levelName, _isEditorMode)
        if settings.logEvents then
            Ext.Utils.Print("[BG3 Sample] Level gameplay started: " .. levelName)
        end
    end)

    -- Read the toggle each time the callback runs, so changes take effect immediately.
    Ext.Osiris.RegisterListener("CombatStarted", 1, "after", function(combatGuid)
        if settings.logEvents then
            Ext.Utils.Print("[BG3 Sample] Combat started: " .. tostring(combatGuid))
        end
    end)
end

return events
