# BG3 Sample Mod

A small PC mod for learning how Baldur’s Gate 3 mods are written. It logs when a level starts and when combat begins, and gives you a console command to turn those messages on or off. It also defines a separate, longer-range version of Guidance without replacing the original spell. The mod does not give anyone the new spell automatically.

This repo also includes [BG3 Best in Slot](#bg3-best-in-slot-add-on), a separate add-on that lets you summon equipment for every slot.

## What language do I use?

- **Lua** is the programming language used here. [Norbyte’s BG3 Script Extender][se] loads the scripts and supplies the `Ext` APIs, including event hooks and the developer console.
- **Osiris** is Larian’s story scripting language. The game fires Osiris events; this sample listens to them from Lua rather than adding any Osiris source files.
- **LSX** is Larian’s XML resource format. In this project, it describes the mod’s identity and version.
- **Stats text** is BG3’s declarative format for game data. `using` inherits fields from another entry. This example inherits vanilla Guidance’s effect, name, and icon but changes the range and removes the melee flag.
- **JSON** enables the extender’s Lua feature and specifies the mod’s Lua namespace and minimum extender API version (29, the baseline used in the extender’s API example; install a current release).

## Read the files in this order

| File | What to look for |
| --- | --- |
| `Mods/BG3SampleMod/meta.lsx` | The game-facing name, folder, module UUID, and packed `Version64` for 1.0.0.0. |
| `Mods/BG3SampleMod/ScriptExtender/Config.json` | How Script Extender opts the mod into Lua and makes its namespace available as `Mods.BG3SampleMod`. |
| `Mods/BG3SampleMod/ScriptExtender/Lua/BootstrapServer.lua` | The server entry point uses `Ext.Require` and passes one Lua table to the event module. |
| `Mods/BG3SampleMod/ScriptExtender/Lua/Server/Settings.lua` | The table holds the log toggle and registers `!bg3sample`. It is in memory, not written to a save, and resets when the Lua state is recreated. |
| `Mods/BG3SampleMod/ScriptExtender/Lua/Server/Events.lua` | Two Lua callbacks listen to the game’s `LevelGameplayStarted` and `CombatStarted` Osiris events. |
| `Mods/BG3SampleMod/ScriptExtender/Lua/BootstrapClient.lua` | A separate Lua entry point just prints a message. It does not share the server’s state, even in single-player. |
| `Public/BG3SampleMod/Stats/Generated/Data/Spell_Target.txt` | `new entry` creates a distinct spell; `using` extends the vanilla spell and `data` overrides specific fields. |
| `scripts/check.sh`, `tests/server.lua`, `.github/workflows/check.yml` | Syntax checks and a test that runs the server entry point against a small stand-in for the extender. |

For a first edit, change `logEvents = true` to `false` in `Settings.lua` and rebuild the package. The server should start quiet until you run `!bg3sample on` (the startup message still prints). The existing test intentionally asserts the sample’s original default.

## Install, package, and try it on Windows

1. Close BG3. From [Script Extender releases][se-releases], download the latest `BG3SE-Updater-*.zip` and put its `DWrite.dll` in the game’s `bin` directory beside `bg3.exe` and `bg3_dx11.exe`. For Steam, **Manage → Browse local files** opens the game directory. The updater downloads the extender when you launch the game; this mod does not bundle it.
2. For the developer console, create `ScriptExtenderSettings.json` in that same `bin` directory with the content below. If the file already exists, add the setting to the existing JSON object instead of replacing the file.

   ```json
   { "CreateConsole": true }
   ```

3. Download and extract a Windows release of [LSLib][lslib]. From the repo root in PowerShell, copy just the sample's mod folders into a staging directory and pack them with the included `Divine.exe`. Update `$divine` to point to the extracted tool:

   ```powershell
   $divine = 'C:\Tools\LSLib\Tools\Divine.exe'
   $stage = Join-Path $env:TEMP ("bg3-sample-" + [guid]::NewGuid())
   New-Item -ItemType Directory -Path "$stage\Mods", "$stage\Public" | Out-Null
   Copy-Item .\Mods\BG3SampleMod "$stage\Mods" -Recurse
   Copy-Item .\Public\BG3SampleMod "$stage\Public" -Recurse
   & $divine -g bg3 -a create-package -s $stage -d "$PWD\BG3SampleMod.pak"
   ```

   The package should contain `Mods/` and `Public/` at its root, not the repo, staging folder, or tests. You can inspect it with `& $divine -g bg3 -a list-package -s "$PWD\BG3SampleMod.pak"`.
4. Copy `BG3SampleMod.pak` into `%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Mods`. In [BG3 Mod Manager][manager], refresh, move **BG3 Sample Mod** to **Active Mods**, and choose **File → Export Order to Game**.
5. Launch BG3 and load a disposable single-player save. Look for `[BG3 Sample]` startup messages from the client and server in the Script Extender console. Watch for level and combat messages as you enter a level or initiate combat. In the console, press Enter to switch to input, type `server`, and try `!bg3sample status`, `!bg3sample off`, and `!bg3sample on`. Type `exit` to return to log mode before testing another event.
6. To verify the Stats entry separately, run the following in the server console. It should print `9` (the range in metres):

   ```lua
   Ext.Utils.Print(Ext.Stats.Get("Target_BG3SampleMod_Guidance").TargetRadius)
   ```

   To cast it, run `Osi.AddSpell(Osi.GetHostCharacter(), "Target_BG3SampleMod_Guidance")` in that disposable save, then look for **Guidance** in the host character’s spellbook. The name is inherited, so use a character without the original Guidance to avoid confusing them. Check whether you can target an ally more than 1.5 metres away. Remove the spell with `Osi.RemoveSpell(Osi.GetHostCharacter(), "Target_BG3SampleMod_Guidance")` or discard the test save.

## BG3 Best in Slot add-on

This standalone add-on picks one strong vanilla item per combat slot and one cosmetic item per non-combat slot. “Best” depends on your build: this list favors a versatile melee weapon and shield, two hand crossbows, and broadly useful defenses. The add-on puts items in your inventory; it doesn't equip them, grant proficiency, remove original world items, or advance quests. It skips copies of the exact item template that the recipient already has in their inventory or equipped. Other characters' inventories and the camp chest don't count.

### Package and install

Install Script Extender as above. With `$divine` set to your LSLib executable, run this from the repo root in PowerShell. The English source XML is compiled to a game-readable `.loca`; only the compiled file goes into the package.

```powershell
$stage = Join-Path $env:TEMP ("bg3-bis-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path "$stage\Mods", "$stage\Public", "$stage\Localization\English" | Out-Null
Copy-Item .\Mods\BG3BestInSlot "$stage\Mods" -Recurse
Copy-Item .\Public\BG3BestInSlot "$stage\Public" -Recurse
& $divine -g bg3 -a convert-loca -s "$PWD\Localization\English\BG3BestInSlot.xml" -d "$stage\Localization\English\BG3BestInSlot.loca"
if ($LASTEXITCODE -ne 0) { throw 'Localization conversion failed' }
& $divine -g bg3 -a create-package -s $stage -d "$PWD\BG3BestInSlot.pak"
if ($LASTEXITCODE -ne 0) { throw 'Package creation failed' }
```

Copy `BG3BestInSlot.pak` to the game's Mods directory as above. Move **BG3 Best in Slot** to **Active Mods** in BG3 Mod Manager and export the order. **BG3 Sample Mod** is not required.

### Summon gear

- **In game:** Load a disposable save. The host avatar should learn **Summon Best-in-Slot Gear** when the level is ready. Find it in the spellbook or hotbar, then activate it to add all missing items. If it doesn't appear after loading, run `!bis learn` in the server console. Try it again after equipping one of the items; no duplicate of that item should appear.
- **Script Extender server console:** Use `!bis list` for the slot names, `!bis summon helmet` for one slot, or `!bis summon all` for everything. Console summons go to the host avatar, not whichever party member is selected.

| Slot argument | Item |
| --- | --- |
| `helmet` | Helm of Balduran |
| `cloak` | Cloak of Protection |
| `breast` | Helldusk Armour |
| `gloves` | Helldusk Gloves |
| `boots` | Helldusk Boots |
| `amulet` | Amulet of Greater Health |
| `ring1` | Ring of Protection |
| `ring2` | Risky Ring |
| `melee-main` | Nyrulna |
| `melee-offhand` | Viconia's Walking Fortress |
| `ranged-main` | Hellfire Hand Crossbow |
| `ranged-offhand` | Ne'er Misser |
| `instrument` | Lute |
| `camp-clothes` | Elegant Robe |
| `camp-shoes` | Tasteful Boots |
| `underwear` | Human Underwear |

To change a pick, edit `Mods/BG3BestInSlot/ScriptExtender/Lua/Server/Gear.lua`. Each entry cites its vanilla root template UUID; replace the UUID key and display name, leaving the slot fields as they are. `Server/Summon.lua` uses `TemplateAddTo` for both triggers. The Shout definition in `Public/BG3BestInSlot/Stats/Generated/Data/Spell_Shout.txt` gives players a button, and the Lua `CastedSpell` listener adds the gear only after the cast completes.

## Run the checks without BG3

On Ubuntu (or WSL), install `lua5.4`, `libxml2-utils`, and `python3`, then run `bash scripts/check.sh`. GitHub Actions runs the same command. It checks Lua, XML, and JSON syntax and runs mocked Script Extender tests for the logging toggle, summon triggers, and duplicate handling. It does not build a `.pak`, validate Stats against the game, or run BG3. Packaging and in-game behavior have not been verified on this Linux environment.

## References

- [Norbyte’s Script Extender API docs][api] cover bootstraps, client/server states, console commands, and Osiris listeners.
- [Larian’s Osiris introduction][osiris], [`LevelGameplayStarted`][level], [`CombatStarted`][combat], and [`AddSpell`][spell] document the game’s scripting interface.
- [Lua 5.4 reference manual][lua] explains the language, including tables and functions.

[se]: https://github.com/Norbyte/bg3se
[se-releases]: https://github.com/Norbyte/bg3se/releases
[api]: https://github.com/Norbyte/bg3se/blob/main/Docs/API.md
[lslib]: https://github.com/Norbyte/lslib/releases
[manager]: https://github.com/LaughingLeader/BG3ModManager
[osiris]: https://docs.baldursgate3.game/index.php?title=Scripting:_Introduction_to_Osiris
[level]: https://docs.baldursgate3.game/index.php?title=LevelGameplayStarted
[combat]: https://docs.baldursgate3.game/index.php?title=CombatStarted
[spell]: https://docs.baldursgate3.game/index.php?title=AddSpell
[lua]: https://www.lua.org/manual/5.4/

## Documentation

- [Wiki](https://github.com/sumoward/bg3-sample-mod/wiki) — project notes and AI lessons learned. In-repo seed pages are under [`wiki/`](wiki/Home.md) until published to the GitHub wiki.
- [Contributing](CONTRIBUTING.md)
- [Security](SECURITY.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)
- Licence: MIT — see [`LICENSE`](LICENSE).
