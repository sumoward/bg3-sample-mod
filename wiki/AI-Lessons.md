# AI Lessons Learned — BG3 Sample Mod

This page captures what I learned while building, modernizing, and testing **bg3-sample-mod** with AI coding tools.

## Key Takeaways

- Using AI to scaffold minimal, well-commented Script Extender event hooks (`LevelGameplayStarted`, combat events, console toggles) made the mod structure easy to read end to end.
- Keeping the base learning mod separate from the gear summoning add-on prevented feature creep from obscuring the core mod anatomy.
- Verifying file layout and manifest metadata with automated shell checks caught packaging mistakes before loading the mod in-game.

## Workflow Notes

- I keep verification automated (unit tests, linters, or offline checks) so AI-assisted changes are validated objectively rather than by eye.
- I review security-sensitive paths—credentials, proxy headers, serialization, and file I/O—explicitly before publishing a repository.
